"""Neue Hilfestellen anlegen; nur nicht-vertrauliche Anschriften geocodieren."""

from pathlib import Path
from fastapi import APIRouter, Form, HTTPException, Request
from fastapi.responses import HTMLResponse, JSONResponse, RedirectResponse
from fastapi.templating import Jinja2Templates
from psycopg.types.json import Jsonb

from database import get_connection
from facility_fields import (
    get_categories, type_and_category_allow_location, validated_facility_fields,
)
from geocoding_service import (
    GeocodingError, geocode_public_address, issue_confirmation,
    normalize_address, verify_confirmation,
)
from portal import check_csrf, csrf_token, session_account
from portal_access import require_admin

BASE_DIR = Path(__file__).resolve().parent
templates = Jinja2Templates(directory=str(BASE_DIR / "templates"))
router = APIRouter(prefix="/portal", include_in_schema=False)


def render_form(request, values=None, error=None, status_code=200, account=None):
    return templates.TemplateResponse(
        request=request,
        name="portal/hilfestellen_neu.html",
        context={
            "values": values or {}, "categories": get_categories(),
            "csrf_token": csrf_token(request), "error": error, "account": account,
        },
        status_code=status_code,
        headers={"Cache-Control": "no-store"},
    )


def validate(values, categories, account_id):
    cleaned = validated_facility_fields(
        name=values["name"], facility_type=values["facility_type"],
        category_id=values["category_id"], phone=values["phone"],
        email=values["email"], opening_hours=values["opening_hours"],
        website=values["website"], categories=categories,
    )
    address_values = (
        values["street"], values["housenumber"],
        values["postcode"], values["city"],
    )
    has_address = any(str(value or "").strip() for value in address_values)
    token = (values["geocode_token"] or "").strip()
    if not has_address:
        if token:
            raise ValueError("Ohne Anschrift ist keine Standortbestätigung zulässig.")
        return {**cleaned, "address": None, "latitude": None, "longitude": None}

    # Sobald eines der vier Felder ausgefüllt ist, ist eine vollständige
    # Hausanschrift notwendig. Geoapify darf unvollständige Angaben nicht erhalten.
    fields = normalize_address(*address_values)
    allowed = type_and_category_allow_location(cleaned["facility_type"], cleaned["category_id"])
    if token and not allowed:
        raise ValueError("Für diese Kategorie oder Einrichtungsart darf kein externer Standort übernommen werden.")
    lat, lon = verify_confirmation(
        token, fields, cleaned["facility_type"] or "", account_id,
        category_id=cleaned["category_id"],
    )
    return {**cleaned, "address": fields["address"], "latitude": lat, "longitude": lon}


@router.get("/hilfestellen/neu", response_class=HTMLResponse)
def new_facility_page(request: Request):
    if session_account(request) is None:
        return RedirectResponse("/portal/login", status_code=303)
    account = require_admin(request)
    return render_form(request, account=account)


@router.post("/hilfestellen/neu/standort-pruefen", response_class=JSONResponse)
def preview_location(
    request: Request,
    facility_type: str = Form(""),
    category_id: str = Form(""),
    street: str = Form(""), housenumber: str = Form(""),
    postcode: str = Form(""), city: str = Form(""),
    non_confidential: str = Form(""),
    submitted_csrf: str = Form(..., alias="csrf_token"),
):
    account = require_admin(request)
    check_csrf(request, submitted_csrf)
    categories = get_categories()
    from facility_fields import validate_category, normalize_facility_type
    try:
        category = validate_category(category_id, categories)
        facility_type = normalize_facility_type(facility_type)
    except ValueError as exc:
        raise HTTPException(422, str(exc)) from exc
    if not type_and_category_allow_location(facility_type, category):
        raise HTTPException(403, "Für diese Kategorie oder Einrichtungsart ist Geocoding gesperrt.")
    if non_confidential != "yes":
        raise HTTPException(422, "Bitte die öffentliche Unbedenklichkeit der Adresse bestätigen.")
    try:
        fields = normalize_address(street, housenumber, postcode, city)
        result = geocode_public_address(fields)
    except ValueError as exc:
        raise HTTPException(422, str(exc)) from exc
    except GeocodingError as exc:
        raise HTTPException(503, str(exc)) from exc
    token = issue_confirmation(
        fields, facility_type or "", account["account_id"],
        result["latitude"], result["longitude"], category_id=category,
    )
    return JSONResponse(
        {
            "formatted": result["formatted"],
            "latitude": float(result["latitude"]),
            "longitude": float(result["longitude"]),
            "confidence": result["confidence"],
            "confirmation_token": token,
        }, headers={"Cache-Control": "no-store"},
    )


@router.post("/hilfestellen/neu")
def create_facility(
    request: Request,
    name: str = Form(...), facility_type: str = Form(""),
    category_id: str = Form(""),
    street: str = Form(""), housenumber: str = Form(""),
    postcode: str = Form(""), city: str = Form(""),
    phone: str = Form(""), email: str = Form(""),
    opening_hours: str = Form(""), website: str = Form(""),
    geocode_token: str = Form(""),
    submitted_csrf: str = Form(..., alias="csrf_token"),
):
    account = require_admin(request)
    check_csrf(request, submitted_csrf)
    values = {
        "name": name, "facility_type": facility_type, "category_id": category_id,
        "street": street, "housenumber": housenumber,
        "postcode": postcode, "city": city,
        "phone": phone, "email": email,
        "opening_hours": opening_hours, "website": website,
        "geocode_token": geocode_token,
    }
    try:
        cleaned = validate(values, get_categories(), account["account_id"])
    except ValueError as exc:
        return render_form(request, values=values, error=str(exc), status_code=422, account=account)
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                INSERT INTO public.hilfestelle (
                    name, facility_type, category_id, address, latitude, longitude,
                    phone, email, opening_hours, website
                ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                RETURNING facility_id
                """,
                (
                    cleaned["name"], cleaned["facility_type"], cleaned["category_id"],
                    cleaned["address"], cleaned["latitude"], cleaned["longitude"],
                    cleaned["phone"], cleaned["email"], cleaned["opening_hours"],
                    cleaned["website"],
                ),
            )
            facility_id = cur.fetchone()[0]
            audit_data = {
                **cleaned,
                "latitude": str(cleaned["latitude"]) if cleaned["latitude"] is not None else None,
                "longitude": str(cleaned["longitude"]) if cleaned["longitude"] is not None else None,
            }
            cur.execute(
                """INSERT INTO public.portal_facility_audit
                    (facility_id, account_id, before_data, after_data, event_type)
                    VALUES (%s, %s, %s, %s, 'created')""",
                (facility_id, account["account_id"], Jsonb({}), Jsonb(audit_data)),
            )
    return RedirectResponse(f"/portal/hilfestellen/{facility_id}/edit?saved=1", status_code=303)
