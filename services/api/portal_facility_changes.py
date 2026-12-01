"""YANA: Änderungsvorschläge für bereits veröffentlichte Hilfestellen.

Bestehende öffentliche Daten bleiben bis zur Admin-Freigabe unangetastet.
Die Standortaenderungen durchlaufen denselben Admin-Freigabeprozess.
"""

import re
from pathlib import Path

from fastapi import APIRouter, Form, HTTPException, Request
from fastapi.responses import HTMLResponse, RedirectResponse
from fastapi.templating import Jinja2Templates
from psycopg.rows import dict_row
from psycopg.types.json import Jsonb

from database import get_connection
from portal import check_csrf, csrf_token
from portal_access import require_account, require_admin
from portal_address_fields import (address_to_fields, resolve_edited_location,
    serializable_location)
from facility_fields import (
    get_categories, validated_facility_fields, type_and_category_allow_location,
)
from decimal import Decimal, InvalidOperation

BASE_DIR = Path(__file__).resolve().parent
templates = Jinja2Templates(directory=str(BASE_DIR / "templates"))
router = APIRouter(prefix="/portal", include_in_schema=False)

FIELDS = (
    "name", "facility_type", "category_id", "address", "latitude", "longitude",
    "phone", "email", "opening_hours", "website",
)


def current_data(row):
    data = {key: row[key] for key in (
        "name", "facility_type", "category_id", "phone", "email", "opening_hours", "website"
    )}
    data.update(serializable_location(row))
    return data


def proposal_with_location(proposal, baseline):
    # Alte laufende Antraege enthielten nur vier Felder. Sie bleiben kompatibel.
    return {**baseline, **proposal["proposed_data"]} if proposal else baseline


def baseline_still_matches(proposal, baseline):
    # Fuer alte Antraege ausschliesslich die damals bekannten Felder pruefen.
    return all(baseline.get(key) == value for key, value in proposal["base_data"].items())



def validated_data(name, facility_type, category_id, phone, email, opening_hours, website):
    return validated_facility_fields(
        name=name, facility_type=facility_type, category_id=category_id,
        phone=phone, email=email, opening_hours=opening_hours,
        website=website, categories=get_categories(),
    )


def accessible_facility(cur, account, facility_id, lock=False):
    # Wichtig: Partnerzuordnung Teil derselben SQL-Abfrage, nicht nur HTML-Filter.
    sql = """
        SELECT h.facility_id, h.name, h.phone, h.email,
               h.opening_hours, h.website, h.category_id,
               h.publication_status, h.facility_type,
               h.address, h.latitude, h.longitude
        FROM public.hilfestelle AS h
        WHERE h.facility_id = %s
          AND (%s = 'admin' OR EXISTS (
              SELECT 1 FROM public.portal_facility_assignment AS pfa
              WHERE pfa.facility_id = h.facility_id
                AND pfa.account_id = %s
          ))
    """
    if lock:
        sql += " FOR UPDATE OF h"
    cur.execute(sql, (facility_id, account["role"], account["account_id"]))
    item = cur.fetchone()
    if item is None:
        raise HTTPException(status_code=404, detail="Hilfestelle nicht gefunden")
    return item


def active_change(cur, facility_id, lock=False):
    sql = """
        SELECT change_id, facility_id, created_by_account_id, status,
               base_data, proposed_data, submitted_at
        FROM public.portal_facility_change
        WHERE facility_id = %s AND status IN ('draft', 'pending_review')
    """
    if lock:
        sql += " FOR UPDATE"
    cur.execute(sql, (facility_id,))
    return cur.fetchone()


def audit(cur, facility_id, account_id, event_type, before, after):
    cur.execute(
        """
        INSERT INTO public.portal_facility_audit
            (facility_id, account_id, event_type, before_data, after_data)
        VALUES (%s, %s, %s, %s, %s)
        """,
        (facility_id, account_id, event_type, Jsonb(before), Jsonb(after)),
    )


def form_page(request, account, facility, proposal=None,
              error=None, status_code=200, values=None, last_result=None,
              address_inputs=None):
    editable = proposal is None or proposal["status"] == "draft"
    owner = proposal is None or (
        proposal["created_by_account_id"] == account["account_id"]
        or account["role"] == "admin"
    )
    if not owner:
        editable = False
    baseline = current_data(facility)
    displayed = values if values is not None else (
        proposal_with_location(proposal, baseline) if owner else baseline
    )
    return templates.TemplateResponse(
        request=request,
        name="portal/aenderung_bearbeiten.html",
        context={
            "account": account,
            "facility": facility,
            "proposal": proposal if owner else None,
            "another_editor": not owner,
            "values": displayed,
            "address_inputs": address_inputs if address_inputs is not None else address_to_fields(displayed.get("address")),
            "editable": editable,
            "last_result": last_result,
            "error": error,
            "csrf_token": csrf_token(request),
            "categories": get_categories(),
        },
        status_code=status_code,
        headers={"Cache-Control": "no-store"},
    )


@router.get("/hilfestellen/{facility_id}/aenderung", response_class=HTMLResponse)
def change_form(request: Request, facility_id: int):
    account = require_account(request)
    with get_connection() as conn:
        with conn.cursor(row_factory=dict_row) as cur:
            facility = accessible_facility(cur, account, facility_id)
            if facility["publication_status"] != "published":
                raise HTTPException(
                    status_code=409,
                    detail="Änderungsvorschläge sind nur für veröffentlichte Einträge möglich.",
                )
            proposal = active_change(cur, facility_id)
            cur.execute(
                """
                SELECT status, review_note, reviewed_at
                FROM public.portal_facility_change
                WHERE facility_id = %s AND created_by_account_id = %s
                  AND status IN ('approved', 'rejected')
                ORDER BY change_id DESC
                LIMIT 1
                """,
                (facility_id, account["account_id"]),
            )
            last_result = cur.fetchone()
    return form_page(request, account, facility, proposal, last_result=last_result)


@router.post("/hilfestellen/{facility_id}/aenderung")
def save_change(
    request: Request,
    facility_id: int,
    name: str = Form(...),
    facility_type: str = Form(""),
    category_id: str = Form(""),
    website: str = Form(""),
    phone: str = Form(""),
    email: str = Form(""),
    opening_hours: str = Form(""),
    street: str = Form(""),
    housenumber: str = Form(""),
    postcode: str = Form(""),
    city: str = Form(""),
    geocode_token: str = Form(""),
    clear_address: str = Form(""),
    mode: str = Form(...),
    submitted_csrf: str = Form(..., alias="csrf_token"),
):
    account = require_account(request)
    check_csrf(request, submitted_csrf)
    if mode not in ("save", "submit"):
        raise HTTPException(status_code=422, detail="Unbekannte Formularaktion")
    inputs = dict(street=street, housenumber=housenumber, postcode=postcode, city=city)

    with get_connection() as conn:
        with conn.cursor(row_factory=dict_row) as cur:
            facility = accessible_facility(cur, account, facility_id, lock=True)
            if facility["publication_status"] != "published":
                raise HTTPException(status_code=409, detail="Nicht mehr veroeffentlicht")
            proposal = active_change(cur, facility_id, lock=True)
            baseline = current_data(facility)
            if proposal is not None:
                if proposal["status"] != "draft":
                    raise HTTPException(status_code=409, detail="Aenderung ist bereits in Pruefung")
                if proposal["created_by_account_id"] != account["account_id"] and account["role"] != "admin":
                    raise HTTPException(status_code=409, detail="Entwurf eines anderen Bearbeiters")
                if not baseline_still_matches(proposal, baseline):
                    raise HTTPException(status_code=409, detail="Veroeffentlichte Daten wurden geaendert. Entwurf verwerfen und neu beginnen.")

            previous = proposal_with_location(proposal, baseline)
            raw_values = dict(
                name=name, facility_type=facility_type, category_id=category_id,
                phone=phone, email=email, opening_hours=opening_hours, website=website,
            )
            try:
                proposed = validated_data(
                    name, facility_type, category_id, phone, email, opening_hours, website,
                )
                loc = resolve_edited_location(
                    **inputs, geocode_token=geocode_token,
                    clear_address=(clear_address == "yes"),
                    facility_type=proposed["facility_type"] or "",
                    category_id=proposed["category_id"],
                    account_id=account["account_id"], facility_id=facility_id,
                    previous_address=previous.get("address"),
                    previous_latitude=previous.get("latitude"),
                    previous_longitude=previous.get("longitude"),
                    type_allowed=(
                        type_and_category_allow_location(proposed["facility_type"], proposed["category_id"])
                        and type_and_category_allow_location(facility["facility_type"], facility["category_id"])
                    ),
                )
                if (not type_and_category_allow_location(proposed["facility_type"], proposed["category_id"])
                        or not type_and_category_allow_location(facility["facility_type"], facility["category_id"])):
                    loc["latitude"] = None
                    loc["longitude"] = None
                proposed.update(serializable_location(loc))
            except ValueError as exc:
                return form_page(
                    request, account, facility, proposal, str(exc), 422,
                    values={**previous, **raw_values}, address_inputs=inputs,
                )

            if proposed == baseline and mode == "submit":
                return form_page(
                    request, account, facility, proposal,
                    "Keine Aenderungen gegenueber den veroeffentlichten Daten.", 422,
                    values=proposed, address_inputs=inputs,
                )
            status = "pending_review" if mode == "submit" else "draft"
            if proposal is None:
                cur.execute(
                    """
                    INSERT INTO public.portal_facility_change
                       (facility_id, created_by_account_id, status,
                        base_data, proposed_data, submitted_at)
                    VALUES (%s, %s, %s, %s, %s,
                            CASE WHEN %s = 'pending_review' THEN NOW() ELSE NULL END)
                    RETURNING change_id
                    """,
                    (facility_id, account["account_id"], status,
                     Jsonb(baseline), Jsonb(proposed), status),
                )
                change_id = cur.fetchone()["change_id"]
            else:
                change_id = proposal["change_id"]
                cur.execute(
                    """
                    UPDATE public.portal_facility_change
                    SET proposed_data = %s, status = %s, updated_at = NOW(),
                        submitted_at = CASE WHEN %s = 'pending_review'
                                            THEN NOW() ELSE submitted_at END
                    WHERE change_id = %s
                    """,
                    (Jsonb(proposed), status, status, change_id),
                )
            if mode == "submit":
                audit(cur, facility_id, account["account_id"],
                      "change_submitted",
                      {"change_id": change_id, "status": "draft", "data": baseline},
                      {"change_id": change_id, "status": status, "data": proposed})

    suffix = "submitted" if mode == "submit" else "saved"
    return RedirectResponse(
        f"/portal/hilfestellen/{facility_id}/aenderung?{suffix}=1",
        status_code=303,
    )


@router.post("/hilfestellen/{facility_id}/aenderung/discard")
def discard_change(
    request: Request,
    facility_id: int,
    submitted_csrf: str = Form(..., alias="csrf_token"),
):
    account = require_account(request)
    check_csrf(request, submitted_csrf)
    with get_connection() as conn:
        with conn.cursor(row_factory=dict_row) as cur:
            facility = accessible_facility(cur, account, facility_id, lock=True)
            proposal = active_change(cur, facility_id, lock=True)
            if proposal is None or proposal["status"] != "draft":
                raise HTTPException(status_code=409, detail="Kein offener Entwurf")
            if proposal["created_by_account_id"] != account["account_id"] and account["role"] != "admin":
                raise HTTPException(status_code=404, detail="Entwurf nicht gefunden")
            cur.execute(
                """
                UPDATE public.portal_facility_change
                SET status = 'cancelled', updated_at = NOW()
                WHERE change_id = %s
                """,
                (proposal["change_id"],),
            )
            audit(cur, facility_id, account["account_id"], "change_cancelled",
                  {"change_id": proposal["change_id"], "status": "draft"},
                  {"change_id": proposal["change_id"], "status": "cancelled"})
    return RedirectResponse("/portal/hilfestellen", status_code=303)


@router.get("/aenderungen", response_class=HTMLResponse)
def review_list(request: Request):
    account = require_admin(request)
    with get_connection() as conn:
        with conn.cursor(row_factory=dict_row) as cur:
            cur.execute(
                """
                SELECT c.change_id, c.facility_id, c.status,
                       c.base_data, c.proposed_data, c.submitted_at,
                       h.name AS facility_name, a.email AS author_email
                FROM public.portal_facility_change AS c
                JOIN public.hilfestelle AS h ON h.facility_id = c.facility_id
                JOIN public.portal_account AS a
                    ON a.account_id = c.created_by_account_id
                WHERE c.status = 'pending_review'
                ORDER BY c.submitted_at ASC, c.change_id ASC
                LIMIT 100
                """
            )
            changes = cur.fetchall()
    return templates.TemplateResponse(
        request=request,
        name="portal/aenderungen_pruefen.html",
        context={"account": account, "changes": changes,
                 "fields": FIELDS, "csrf_token": csrf_token(request),
                 "category_names": {row["category_id"]: row["name"] for row in get_categories()}},
        headers={"Cache-Control": "no-store"},
    )


@router.post("/aenderungen/{change_id}/{decision}")
def review_change(
    request: Request,
    change_id: int,
    decision: str,
    submitted_csrf: str = Form(..., alias="csrf_token"),
    review_note: str = Form(""),
):
    account = require_admin(request)
    check_csrf(request, submitted_csrf)
    if decision not in ("approve", "reject"):
        raise HTTPException(status_code=404, detail="Unbekannte Aktion")
    review_note = review_note.strip()
    if len(review_note) > 500:
        raise HTTPException(status_code=422, detail="Begründung zu lang")

    with get_connection() as conn:
        with conn.cursor(row_factory=dict_row) as cur:
            # Einheitliche Sperrreihenfolge in Statusänderung und Freigabe:
            # erst Hilfestelle, dann Änderungsvorschlag (verhindert Deadlocks).
            cur.execute(
                "SELECT facility_id FROM public.portal_facility_change WHERE change_id = %s",
                (change_id,),
            )
            result = cur.fetchone()
            if result is None:
                raise HTTPException(status_code=404, detail="Antrag nicht gefunden")
            facility_id = result["facility_id"]
            cur.execute(
                """
                SELECT facility_id, name, phone, email, opening_hours,
                       website, category_id, publication_status, facility_type,
                       address, latitude, longitude
                FROM public.hilfestelle
                WHERE facility_id = %s
                FOR UPDATE
                """,
                (facility_id,),
            )
            facility = cur.fetchone()
            if facility is None:
                raise HTTPException(status_code=404, detail="Hilfestelle nicht gefunden")
            cur.execute(
                """
                SELECT change_id, facility_id, status, base_data, proposed_data
                FROM public.portal_facility_change
                WHERE change_id = %s
                FOR UPDATE
                """,
                (change_id,),
            )
            proposal = cur.fetchone()
            if proposal is None or proposal["status"] != "pending_review":
                raise HTTPException(status_code=409, detail="Antrag wurde bereits bearbeitet")
            if proposal["facility_id"] != facility_id:
                raise HTTPException(status_code=409, detail="Antrag wurde verändert")

            if decision == "approve":
                if facility["publication_status"] != "published":
                    raise HTTPException(status_code=409, detail="Hilfestelle nicht mehr veröffentlicht")
                baseline = current_data(facility)
                if not baseline_still_matches(proposal, baseline):
                    raise HTTPException(status_code=409, detail="Veröffentlichte Daten wurden zwischenzeitlich geändert")
                proposed = proposal_with_location(proposal, baseline)
                # Name und Kontaktdaten nochmals validieren.
                try:
                    checked = validated_data(
                        proposed["name"], proposed.get("facility_type") or "",
                        proposed.get("category_id"), proposed.get("phone") or "",
                        proposed.get("email") or "", proposed.get("opening_hours") or "",
                        proposed.get("website") or "",
                    )
                    new_address = proposed.get("address")
                    if new_address is not None and (not isinstance(new_address, str) or len(new_address) > 255):
                        raise ValueError("Anschrift ungueltig")
                    lat, lon = proposed.get("latitude"), proposed.get("longitude")
                    if (lat is None) != (lon is None):
                        raise ValueError("Unvollstaendige Koordinaten")
                    if lat is not None:
                        lat, lon = Decimal(str(lat)), Decimal(str(lon))
                        if not lat.is_finite() or not lon.is_finite() or not (-90 <= lat <= 90) or not (-180 <= lon <= 180):
                            raise ValueError("Koordinaten ungueltig")
                    checked.update(serializable_location(
                        {"address": new_address, "latitude": lat, "longitude": lon}
                    ))
                    if (not type_and_category_allow_location(checked["facility_type"], checked["category_id"])
                            or not type_and_category_allow_location(facility["facility_type"], facility["category_id"])):
                        lat = lon = None
                        checked.update(serializable_location(
                            {"address": new_address, "latitude": None, "longitude": None}
                        ))
                    location_changed = any(
                        checked[key] != baseline[key]
                        for key in ("facility_type", "category_id", "address", "latitude", "longitude")
                    )
                    # Die Zulassung kann sich seit dem Antrag geaendert haben.
                    if (location_changed and lat is not None
                            and (not type_and_category_allow_location(checked["facility_type"], checked["category_id"])
                                 or not type_and_category_allow_location(facility["facility_type"], facility["category_id"]))):
                        raise ValueError("Dieser Standort ist nicht für externes Geocoding freigegeben")
                except (ValueError, KeyError, TypeError, InvalidOperation) as exc:
                    raise HTTPException(status_code=422, detail="Ungueltige Antragsdaten") from exc
                cur.execute(
                    """
                    UPDATE public.hilfestelle
                    SET name = %s, facility_type = %s, category_id = %s,
                        phone = %s, email = %s, opening_hours = %s, website = %s,
                        address = %s, latitude = %s, longitude = %s,
                        is_location_public = CASE WHEN %s THEN FALSE ELSE is_location_public END
                    WHERE facility_id = %s AND publication_status = 'published'
                    """,
                    (checked["name"], checked["facility_type"], checked["category_id"],
                     checked["phone"], checked["email"], checked["opening_hours"],
                     checked["website"], checked["address"],
                     checked["latitude"], checked["longitude"], location_changed,
                     facility_id),
                )
                event = "change_approved"
                after = {"change_id": change_id, **checked}
                before = {"change_id": change_id, **baseline}
                status = "approved"
            else:
                event = "change_rejected"
                before = {"change_id": change_id, "status": "pending_review"}
                after = {"change_id": change_id, "status": "rejected", "review_note": review_note}
                status = "rejected"

            cur.execute(
                """
                UPDATE public.portal_facility_change
                SET status = %s, review_note = %s,
                    reviewed_by_account_id = %s, reviewed_at = NOW(),
                    updated_at = NOW()
                WHERE change_id = %s
                """,
                (status, review_note or None, account["account_id"], change_id),
            )
            audit(cur, facility_id, account["account_id"], event, before, after)

    return RedirectResponse("/portal/aenderungen", status_code=303)
