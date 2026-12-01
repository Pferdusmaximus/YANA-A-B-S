"""Einheitliche Formularvalidierung und Kategorie-Regeln fuer YANA-Hilfestellen."""

import re
from urllib.parse import urlsplit
from psycopg.rows import dict_row
from database import get_connection

CATEGORY_NAMES = (
    "Rechtliche Hilfe",
    "Hilfetelefon",
    "Frauenhaus",
    "Psychische Hilfe",
)
PROTECTED_CATEGORY = "Frauenhaus"


def get_categories():
    """Nur die vier fuer Hilfestellen erlaubten Kategorien, feste Reihenfolge."""
    with get_connection() as conn:
        with conn.cursor(row_factory=dict_row) as cur:
            cur.execute(
                """SELECT category_id, name FROM public.kategorie
                   WHERE name = ANY(%s)
                   ORDER BY array_position(%s::text[], name), category_id""",
                (list(CATEGORY_NAMES), list(CATEGORY_NAMES)),
            )
            return cur.fetchall()


def validate_category(value, categories):
    try:
        category_id = int(str(value).strip())
    except (ValueError, TypeError) as exc:
        raise ValueError("Bitte eine der vier Kategorien auswählen.") from exc
    matching = [item for item in categories if item["category_id"] == category_id]
    if len(matching) != 1 or matching[0]["name"] not in CATEGORY_NAMES:
        raise ValueError("Bitte eine gültige Kategorie auswählen.")
    return category_id


def type_and_category_allow_location(facility_type, category_id):
    """Fail-closed: Schutzkategorie und nicht freigegebene Typen nie extern senden.

    Bei leerem Einrichtungstyp ist die Hilfestelle speicherbar, aber eine
    Geocoding-Anfrage bzw. Standortfreigabe nicht erlaubt.
    """
    facility_type = (facility_type or "").strip()
    if not facility_type:
        return False
    try:
        category_id = int(category_id)
    except (ValueError, TypeError):
        return False
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """SELECT EXISTS (
                     SELECT 1 FROM public.kategorie AS k
                     JOIN public.portal_public_location_type AS t
                       ON t.facility_type = %s
                     WHERE k.category_id = %s
                       AND k.name = ANY(%s)
                       AND k.name <> %s
                   )""",
                (facility_type, category_id, list(CATEGORY_NAMES), PROTECTED_CATEGORY),
            )
            return bool(cur.fetchone()[0])


def normalize_facility_type(value):
    value = (value or "").strip()
    if len(value) > 50:
        raise ValueError("Art der Einrichtung: maximal 50 Zeichen.")
    return value or None


def normalize_website(value):
    value = (value or "").strip()
    if not value:
        return None
    if len(value) > 255 or any(ord(char) < 33 for char in value):
        raise ValueError("Website: höchstens 255 Zeichen und keine Leerzeichen.")
    try:
        url = urlsplit(value)
        port = url.port  # Zugang bei fehlerhafter Portangabe erzwingt ValueError
    except ValueError as exc:
        raise ValueError("Bitte eine gültige Website-Adresse eingeben.") from exc
    if (url.scheme not in ("http", "https") or not url.netloc or not url.hostname
            or "@" in url.netloc or url.hostname.endswith(".") or port == 0):
        raise ValueError("Website muss mit https:// oder http:// beginnen.")
    return value


def validated_facility_fields(*, name, facility_type, category_id, phone, email,
                              opening_hours, website, categories, test_only=True):
    name = (name or "").strip()
    if not name or len(name) > 100:
        raise ValueError("Name ist erforderlich (maximal 100 Zeichen).")
    if test_only and not name.casefold().startswith("yana test"):
        raise ValueError("Aktuell nur fiktive YANA-Testeinträge anlegen oder bearbeiten.")
    type_value = normalize_facility_type(facility_type)
    cat_value = validate_category(category_id, categories)
    phone = (phone or "").strip() or None
    email = (email or "").strip() or None
    opening_hours = (opening_hours or "").strip() or None
    website = normalize_website(website)
    if phone and len(phone) > 30:
        raise ValueError("Telefonnummer ist zu lang (maximal 30 Zeichen).")
    if email and (len(email) > 150 or not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", email)):
        raise ValueError("Bitte eine gültige E-Mail-Adresse eingeben.")
    if opening_hours and len(opening_hours) > 200:
        raise ValueError("Öffnungszeiten sind zu lang (maximal 200 Zeichen).")
    return {
        "name": name,
        "facility_type": type_value,
        "category_id": cat_value,
        "phone": phone,
        "email": email,
        "opening_hours": opening_hours,
        "website": website,
    }
