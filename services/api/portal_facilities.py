import re
from pathlib import Path

from fastapi import (
    APIRouter,
    Form,
    HTTPException,
    Request,
)
from fastapi.responses import (
    HTMLResponse,
    JSONResponse,
    RedirectResponse,
)
from fastapi.templating import Jinja2Templates

from psycopg.rows import dict_row
from psycopg.types.json import Jsonb

from geocoding_service import (GeocodingError, geocode_public_address,
    issue_confirmation, normalize_address)
from portal_address_fields import (address_to_fields,
    resolve_edited_location, serializable_location)
from portal_facilities_create import type_allows_external_geocoding

from database import get_connection
from portal import (
    session_account,
    check_csrf,
    csrf_token,
)


BASE_DIR = Path(__file__).resolve().parent

templates = Jinja2Templates(
    directory=str(BASE_DIR / "templates")
)

router = APIRouter(
    prefix="/portal",
    include_in_schema=False,
)


# Bestehender Name aus Kompatibilitaetsgruenden beibehalten.
# Admins und Partner duerfen das Portal benutzen; einzelne
# Einrichtungen werden zusaetzlich per SQL gefiltert.
def get_staff_account(request: Request):
    account = session_account(request)
    if account is not None and account["role"] not in ("admin", "partner"):
        raise HTTPException(status_code=403, detail="Keine Berechtigung")
    return account


# Bearbeitungsformular darstellen
def edit_template(
    request,
    facility,
    error=None,
    saved=False,
    status_code=200,
    account=None,
    address_inputs=None,
):
    return templates.TemplateResponse(
        request=request,
        name="portal/hilfestellen_bearbeiten.html",
        context={
            "facility": facility,
            "csrf_token": csrf_token(request),
            "error": error,
            "saved": saved,
            "account": account,
            "address_inputs": address_inputs if address_inputs is not None else address_to_fields(facility.get("address")),
        },
        status_code=status_code,
        headers={"Cache-Control": "no-store"},
    )


# ---------------------------------------
# Hilfestellenübersicht
# ---------------------------------------

@router.get(
    "/hilfestellen",
    response_class=HTMLResponse,
)
def list_facilities(request: Request):

    account = get_staff_account(request)

    if account is None:
        return RedirectResponse(
            "/portal/login",
            status_code=303,
        )

    with get_connection() as conn:
        with conn.cursor(row_factory=dict_row) as cur:
            cur.execute(
                """
                SELECT
                    h.facility_id,
                    h.name,
                    h.facility_type,
                    h.publication_status,
                    h.address,
                    h.phone,
                    h.email,
                    h.opening_hours,
                    h.capacity,
                    k.name AS category_name
                FROM public.hilfestelle AS h
                LEFT JOIN public.kategorie AS k
                    ON h.category_id = k.category_id
                WHERE (
                    %s = 'admin'
                    OR EXISTS (
                        SELECT 1
                        FROM public.portal_facility_assignment AS pfa
                        WHERE pfa.account_id = %s
                          AND pfa.facility_id = h.facility_id
                    )
                )
                ORDER BY h.name ASC
                LIMIT 100
                """,
                (account["role"], account["account_id"]),
            )

            facilities = cur.fetchall()

    return templates.TemplateResponse(
        request=request,
        name="portal/hilfestellen.html",
        context={
            "account": account,
            "facilities": facilities,
            "csrf_token": csrf_token(request),
        },
        headers={"Cache-Control": "no-store"},
    )


# ---------------------------------------
# Einzelne Hilfestelle bearbeiten
# ---------------------------------------

# ---------------------------------------
# Einzelne Hilfestelle bearbeiten (nur Entwurf)
# ---------------------------------------


def editable_facility(cur, account, facility_id, *, lock=False):
    sql = """
        SELECT h.facility_id, h.name, h.facility_type, h.address,
               h.latitude, h.longitude, h.is_location_public,
               h.phone, h.email, h.opening_hours, h.publication_status
        FROM public.hilfestelle AS h
        WHERE h.facility_id = %s
          AND (
              %s = 'admin'
              OR EXISTS (
                  SELECT 1 FROM public.portal_facility_assignment AS pfa
                  WHERE pfa.account_id = %s
                    AND pfa.facility_id = h.facility_id
              )
          )
    """
    if lock:
        sql += " FOR UPDATE OF h"
    cur.execute(sql, (facility_id, account["role"], account["account_id"]))
    facility = cur.fetchone()
    if facility is None:
        raise HTTPException(status_code=404, detail="Hilfestelle nicht gefunden")
    return facility


@router.get("/hilfestellen/{facility_id}/edit", response_class=HTMLResponse)
def edit_facility_page(request: Request, facility_id: int, saved: str | None = None):
    account = get_staff_account(request)
    if account is None:
        return RedirectResponse("/portal/login", status_code=303)
    with get_connection() as conn:
        with conn.cursor(row_factory=dict_row) as cur:
            facility = editable_facility(cur, account, facility_id)
    if facility["publication_status"] != "draft":
        raise HTTPException(
            status_code=409,
            detail="Nur Entwürfe dürfen direkt bearbeitet werden. "
                   "Für veröffentlichte Einträge bitte einen Änderungsvorschlag einreichen.",
        )
    return edit_template(request, facility, saved=(saved == "1"), account=account)


# Die Geoapify-Abfrage ist fuer Entwuerfe und veroeffentlichte Eintraege
# ueber denselben nach Einrichtung gebundenen Endpunkt moeglich.
@router.post("/hilfestellen/{facility_id}/standort-pruefen")
def preview_edited_location(
    request: Request,
    facility_id: int,
    street: str = Form(""),
    housenumber: str = Form(""),
    postcode: str = Form(""),
    city: str = Form(""),
    non_confidential: str = Form(""),
    submitted_csrf: str = Form(..., alias="csrf_token"),
):
    account = get_staff_account(request)
    if account is None:
        raise HTTPException(status_code=401, detail="Anmeldung erforderlich")
    check_csrf(request, submitted_csrf)
    with get_connection() as conn:
        with conn.cursor(row_factory=dict_row) as cur:
            facility = editable_facility(cur, account, facility_id)
    if facility["publication_status"] not in ("draft", "published"):
        raise HTTPException(status_code=409, detail="Standortbearbeitung derzeit nicht moeglich")
    if not type_allows_external_geocoding(facility["facility_type"]):
        raise HTTPException(status_code=403, detail="Diese Einrichtungsart ist fuer externes Geocoding gesperrt.")
    if non_confidential != "yes":
        raise HTTPException(status_code=422, detail="Bitte die Unbedenklichkeit der Anschrift bestaetigen.")
    try:
        fields = normalize_address(street, housenumber, postcode, city)
        result = geocode_public_address(fields)
    except ValueError as exc:
        raise HTTPException(status_code=422, detail=str(exc)) from exc
    except GeocodingError as exc:
        raise HTTPException(status_code=503, detail=str(exc)) from exc
    token = issue_confirmation(
        fields, facility["facility_type"], account["account_id"],
        result["latitude"], result["longitude"], scope=f"edit:{facility_id}",
    )
    return JSONResponse(
        {
            "formatted": result["formatted"],
            "latitude": float(result["latitude"]),
            "longitude": float(result["longitude"]),
            "confidence": result["confidence"],
            "confirmation_token": token,
        },
        headers={"Cache-Control": "no-store"},
    )


@router.post("/hilfestellen/{facility_id}/edit")
def save_facility(
    request: Request,
    facility_id: int,
    name: str = Form(...),
    phone: str = Form(""),
    email: str = Form(""),
    opening_hours: str = Form(""),
    street: str = Form(""),
    housenumber: str = Form(""),
    postcode: str = Form(""),
    city: str = Form(""),
    geocode_token: str = Form(""),
    submitted_csrf: str = Form(..., alias="csrf_token"),
):
    account = get_staff_account(request)
    if account is None:
        raise HTTPException(status_code=401, detail="Anmeldung erforderlich")
    check_csrf(request, submitted_csrf)

    new_data = {
        "name": name.strip(),
        "phone": phone.strip() or None,
        "email": email.strip() or None,
        "opening_hours": opening_hours.strip() or None,
    }
    address_inputs = dict(street=street, housenumber=housenumber, postcode=postcode, city=city)
    error = None
    if not new_data["name"]:
        error = "Bitte einen Namen eingeben."
    elif len(new_data["name"]) > 100:
        error = "Der Name ist zu lang."
    elif len(new_data["phone"] or "") > 30:
        error = "Die Telefonnummer ist zu lang."
    elif len(new_data["email"] or "") > 150:
        error = "Die E-Mail-Adresse ist zu lang."
    elif new_data["email"] and not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", new_data["email"]):
        error = "Bitte eine gueltige E-Mail-Adresse eingeben."
    elif len(new_data["opening_hours"] or "") > 200:
        error = "Die Oeffnungszeiten sind zu lang."

    with get_connection() as conn:
        with conn.cursor(row_factory=dict_row) as cur:
            facility = editable_facility(cur, account, facility_id, lock=True)
            if facility["publication_status"] != "draft":
                raise HTTPException(status_code=409, detail="Nur Entwuerfe direkt bearbeiten.")
            if not error:
                try:
                    location = resolve_edited_location(
                        **address_inputs, geocode_token=geocode_token,
                        facility_type=facility["facility_type"],
                        account_id=account["account_id"], facility_id=facility_id,
                        previous_address=facility["address"],
                        previous_latitude=facility["latitude"],
                        previous_longitude=facility["longitude"],
                        type_allowed=type_allows_external_geocoding(facility["facility_type"]),
                    )
                    new_data.update(serializable_location(location))
                except ValueError as exc:
                    error = str(exc)

            if error:
                return edit_template(
                    request=request,
                    facility={**facility, **new_data}, error=error,
                    status_code=422, account=account,
                    address_inputs=address_inputs,
                )

            before = {
                k: facility[k] for k in ("name", "phone", "email", "opening_hours")
            }
            before.update(serializable_location(facility))
            location_changed = any(before[k] != new_data[k] for k in ("address", "latitude", "longitude"))
            if before != new_data:
                cur.execute(
                    """
                    UPDATE public.hilfestelle
                    SET name = %s, phone = %s, email = %s, opening_hours = %s,
                        address = %s, latitude = %s, longitude = %s,
                        is_location_public = CASE WHEN %s THEN FALSE ELSE is_location_public END
                    WHERE facility_id = %s
                    """,
                    (new_data["name"], new_data["phone"], new_data["email"],
                     new_data["opening_hours"], new_data["address"],
                     new_data["latitude"], new_data["longitude"],
                     location_changed, facility_id),
                )
                cur.execute(
                    """
                    INSERT INTO public.portal_facility_audit
                        (facility_id, account_id, before_data, after_data)
                    VALUES (%s, %s, %s, %s)
                    """,
                    (facility_id, account["account_id"], Jsonb(before), Jsonb(new_data)),
                )
    return RedirectResponse(
        f"/portal/hilfestellen/{facility_id}/edit?saved=1", status_code=303
    )
