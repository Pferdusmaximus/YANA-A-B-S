"""Adresseingaben fuer bestehende Hilfestellen; keine externe Anfrage in diesem Modul.

Die bisherige Datenbank speichert eine formatierte Anschrift im Feld ``address``.
Alte, anders formatierte Anschriften bleiben ohne explizite Bearbeitung erhalten.
"""

import re
from geocoding_service import normalize_address, verify_confirmation

ADDRESS_KEYS = ("street", "housenumber", "postcode", "city")
CANONICAL = re.compile(
    r"^(?P<street>.+)\s+(?P<housenumber>\d+[A-Za-z]?(?:[-/]\d+[A-Za-z]?)?), "
    r"(?P<postcode>\d{5}) (?P<city>.+), Deutschland$"
)


def address_to_fields(address):
    """Nur von YANA erzeugte deutsche Formatanschriften in Felder zerlegen."""
    match = CANONICAL.fullmatch(address or "")
    if match is None:
        return {key: "" for key in ADDRESS_KEYS}
    return match.groupdict()


def resolve_edited_location(
    *, street, housenumber, postcode, city, geocode_token,
    facility_type, account_id, facility_id, previous_address,
    previous_latitude, previous_longitude, type_allowed, category_id=None,
    clear_address=False,
):
    """Unveraenderte Position behalten; geaenderte ohne Bestaetigung ohne GPS.

    Ein signierter Beleg wird auf Benutzer, Einrichtung, Typ und Anschrift gebunden.
    Die externe Datenschutzfreigabe wird aus der DB geliefert, nie aus HTML.
    """
    fields = dict(street=street, housenumber=housenumber, postcode=postcode, city=city)
    provided = any(str(value).strip() for value in fields.values())
    token = (geocode_token or "").strip()
    if clear_address:
        # Explizite Löschentscheidung hat Vorrang vor ausgefüllten Eingabefeldern
        # und einem eventuell noch vorhandenen Geocoding-Token.
        return {"address": None, "latitude": None, "longitude": None}
    if token and not type_allowed:
        raise ValueError("Diese Einrichtungsart darf nicht extern geocodiert werden.")
    if not provided:
        if token:
            raise ValueError("Ohne Anschrift ist keine Standortbestaetigung gueltig.")
        return {
            "address": previous_address,
            "latitude": previous_latitude,
            "longitude": previous_longitude,
        }

    normalized = normalize_address(**fields)
    if token:
        lat, lon = verify_confirmation(
            token, normalized, facility_type or "", account_id,
            scope=f"edit:{facility_id}", category_id=category_id,
        )
    elif normalized["address"] == previous_address:
        lat, lon = previous_latitude, previous_longitude
    else:
        # Alte Koordinaten wuerden nach einer Anschriftaenderung auf den
        # falschen Standort zeigen; daher bewusst verwerfen.
        lat, lon = None, None
    return {"address": normalized["address"], "latitude": lat, "longitude": lon}


def serializable_location(location):
    """Decimal-Koordinaten fuer Jsonb und Aenderungsantraege serialisieren."""
    return {
        "address": location.get("address"),
        "latitude": str(location["latitude"]) if location.get("latitude") is not None else None,
        "longitude": str(location["longitude"]) if location.get("longitude") is not None else None,
    }
