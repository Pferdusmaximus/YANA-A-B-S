# HTTP-Schnittstellen: öffentliche API und Verwaltungsportal

**Stand: 1. Dezember 2026 · Echtdatenimport und verifizierte öffentliche Abfrage mit 223 Hilfestellen ergänzt.**

## Zugriffswege

| Umgebung | Adresse | Zweck |
|---|---|---|
| Interne FastAPI | `http://127.0.0.1:8000` | Dienst auf dem VPS |
| Interner Nginx-Test | `http://127.0.0.1:8080` | Lokaler Reverse Proxy |
| Öffentlicher HTTPS-Zugang | `https://SERVER_IP` | Website, API und Portal |

`SERVER_IP` bezeichnet die tatsächlich konfigurierte Serveradresse. Datenbankport 5432 und internen FastAPI-Port 8000 nicht offen ins Internet stellen.

## 1. Öffentliche Endpunkte

| Methode | Pfad | Antwort / Bedeutung |
|---|---|---|
| `GET` | `/` | HTML-Website |
| `GET` | `/health` | HTTP-Status und JSON-Health-Antwort |
| `GET` | `/hilfestellen` | Nur `published`-Hilfestellen, am 01.12.2026 **223 Datensätze** in vier Kategorien |
| `GET` | `/kategorien` | Liste verfügbarer Kategorien |
| `GET` | `/notfallnummern` | Liste der Notfallnummern; in bisherigen Tests leer |
| `GET` | `/static/css/style.css` | Website-/Portal-CSS |
| `GET` | `/docs` | FastAPI-Swagger-Ansicht der sichtbaren API-Routen |

Einträge in `draft` oder `pending_review` werden bei `GET /hilfestellen` **nicht** ausgegeben. `Frauenhaus` ist unabhängig von der Typ-/Einzelfreigabe zusätzlich explizit von der Ausgabe der drei Standortfelder ausgenommen. Bei `published` werden `address`, `latitude` und `longitude` **nur dann mit Werten** ausgegeben, wenn `is_location_public = TRUE` und die Einrichtungsart in `portal_public_location_type` freigegeben ist; andernfalls stehen diese Felder auf **`null`**. Andere Felder erfordern vor echtem Einsatz eine zusätzliche fachliche Datenschutzprüfung. Die Portal-Routen sind in Swagger ausgeblendet (`include_in_schema=False`); diese Ausblendung **ersetzt keine Authentifizierung**. Siehe [Standortschutz](standort-datenschutz.md).

## 2. Anmeldung und Portal

| Methode | Pfad | Aktion |
|---|---|---|
| `GET` / `POST` | `/portal/login` | Loginformular / Anmeldung |
| `GET` | `/portal/dashboard` | Gemeinsames Dashboard (Admin/Partner) |
| `POST` | `/portal/logout` | Session beenden, CSRF |
| `GET` | `/portal/hilfestellen` | Rollenabhängige Hilfestellenübersicht |
| `GET` / `POST` | `/portal/passwort-aendern` | Eigenes Passwort ändern; bei Startpasswort zwingend |

Partner sehen im selben Portal nur zugewiesene Einrichtungen. Fremde IDs sind auch über direkte URLs nicht zugänglich. Für POST-Aktionen werden Login, Rolle, Zuordnung, CSRF und Eingaben geprüft.

## 3. Neue Einträge und Statusfreigabe

| Methode | Pfad | Erlaubter Nutzer / Funktion |
|---|---|---|
| `GET` / `POST` | `/portal/hilfestellen/neu` | Nur Admin; fiktiven Entwurf anlegen. Neue Geoapify-Formularversion in Testumgebung geprüft, Produktivübernahme noch offen |
| `POST` | `/portal/hilfestellen/neu/standort-pruefen` | Nur Admin, CSRF; prüft öffentliche Adresse extern mit Geoapify (in Testumgebung erfolgreich geprüft) |
| `GET` / `POST` | `/portal/hilfestellen/{id}/edit` | Admin / zugeordneter Partner; nur bei `draft` |
| `POST` | `/portal/hilfestellen/{id}/status/submit` | Admin / zugeordneter Partner; Entwurf einreichen |
| `POST` | `/portal/hilfestellen/{id}/status/approve` | Nur Admin; `pending_review → published` |
| `POST` | `/portal/hilfestellen/{id}/status/reject` | Nur Admin; `pending_review → draft` |
| `POST` | `/portal/hilfestellen/{id}/status/unpublish` | Nur Admin; `published → draft` |

Die Statusaktionen validieren Übergänge und protokollieren Entscheidungen. Neue Einträge beginnen als `draft` und erscheinen erst nach Freigabe öffentlich.

## 4. Änderungsvorschläge für veröffentlichte Einträge

| Methode | Pfad | Beschreibung |
|---|---|---|
| `GET` | `/portal/hilfestellen/{id}/aenderung` | Formular für zugeordnete veröffentlichte Einrichtung |
| `POST` | `/portal/hilfestellen/{id}/aenderung` | `mode=save` oder `mode=submit`; getrennt speichern |
| `POST` | `/portal/hilfestellen/{id}/aenderung/discard` | Eigenen aktiven Entwurf verwerfen |
| `GET` | `/portal/aenderungen` | Admin-Warteschlange offener Anträge |
| `POST` | `/portal/aenderungen/{change_id}/approve` | Admin übernimmt gültige Änderung und protokolliert sie |
| `POST` | `/portal/aenderungen/{change_id}/reject` | Admin lehnt Antrag ab; veröffentlichten Datensatz nicht verändern |

Nur die vier Kontaktfelder `name`, `phone`, `email`, `opening_hours` gehören zum Änderungsantrag. Die Transaktion prüft, dass die ursprünglich veröffentlichten Werte zwischenzeitlich nicht verändert wurden.

## 5. Partner- und Accountverwaltung (23.11.2026)

| Methode | Pfad | Zugriff / Aktion |
|---|---|---|
| `GET` | `/portal/partner` | Admin: Partnerliste, Zuordnung und Accountverwaltung |
| `POST` | `/portal/partner/create` | Admin: Partner anlegen, zufälliges Startpasswort einmalig anzeigen |
| `POST` | `/portal/partner/{account_id}/assign` | Admin: Hilfestelle zuweisen |
| `POST` | `/portal/partner/{account_id}/unassign` | Admin: Zuordnung entfernen |
| `POST` | `/portal/partner/{account_id}/deactivate` | Admin: Account deaktivieren, Sessions beenden |
| `POST` | `/portal/partner/{account_id}/reactivate` | Admin: reaktivieren und neues Startpasswort ausgeben |
| `POST` | `/portal/partner/{account_id}/reset-password` | Admin: Passwort-Reset und Pflichtwechsel erzwingen |

Alle zustandsändernden Formulare prüfen CSRF. Ein Partner erhält für Administratoraktionen HTTP `403`. Die Startpasswortseite wird unmittelbar durch den POST gerendert und nicht als dauerhaft abrufbare GET-Ressource angelegt. Ein Passwortwechsel des betroffenen Accounts endet mit `303` zum Login.

Siehe [technische Benutzerverwaltung](teamportal-benutzerverwaltung.md).

## 5a. Standortfreigaben (produktiv)

| Methode | Pfad | Zugriff / Aktion |
|---|---|---|
| `GET` | `/portal/standorte` | Admin: filterbare Tabelle aller Standortfreigaben |
| `POST` | `/portal/standorte/{facility_id}/freigeben` | Admin + CSRF: Typ, Veröffentlichungsstatus und Standort prüfen; Freigabe speichern |
| `POST` | `/portal/standorte/{facility_id}/sperren` | Admin + CSRF: Freigabe zurücknehmen |

Die Standortfreigabe ist unabhängig vom Veröffentlichungstatus. Der DB-Trigger setzt die Freigabe bei geändertem Typ, Adresse oder Koordinaten zurück. Details: [Standortdatenschutz](standort-datenschutz.md) und [Geoapify-Anbindung](geocoding.md).

## 6. HTTP-Verhalten

| Status | Typischer Fall |
|---|---|
| `200` | Webseite oder erlaubter GET-Endpunkt |
| `303` | Weiterleitung nach Formularaktion oder zum Login |
| `401` | Fehlende Anmeldung auf geschützter API-/POST-Route |
| `403` | Ungültiger CSRF-Token oder unzulässige Rolle |
| `404` | Nicht vorhandene bzw. für Partner nicht zugängliche Einrichtung |
| `409` | Konflikt mit aktuellem Veröffentlichungs- oder Antragsstatus |
| `422` | Ungültige Formulardaten oder Testdateneinschränkung |

Die konkreten Codes hängen von der Route und der Art des Aufrufs ab. Die Browseransicht nutzt Formulare, Cookies und Redirects, die Flutter-API ist davon getrennt.

## 7. Flutter Web und CORS

`main.py` erlaubt für die lokale Flutter-Web-Entwicklung GET-Anfragen von `http://localhost` bzw. `http://127.0.0.1` mit wechselnden Ports. Die CORS-Regel ist **keine** Authentifizierung und erlaubt keinen Portalzugang.

## 8. Smoke-Tests

```bash
curl -i https://SERVER_IP/
curl -i https://SERVER_IP/health
curl -i https://SERVER_IP/hilfestellen
curl -i https://SERVER_IP/kategorien
curl -i https://SERVER_IP/notfallnummern
```

Authentifizierte Portalabläufe testet man über Browser oder FastAPI `TestClient` mit HTTPS-Basisadresse und gültiger Session. Informationen zum verifizierten Teststand: [Portal-Tests](teamportal-tests.md).

## 9. Noch nicht umgesetzt

Die Verwaltungsseite für Accounts/Zuweisungen und der **Administrator-Passwort-Reset sind implementiert**. Ein **serverseitiger Filter für öffentliche Adress- und Koordinatenfelder** ist ebenfalls produktiv umgesetzt; die Prüfung weiterer sensibler Felder und eine Freigabe für reale Schutzstandorte stehen dagegen noch aus. Es gibt weiterhin **keine öffentliche Selbstregistrierung**, keinen selbstständigen Passwort-vergessen-Prozess und keine MFA. Chat-/Beratungs-API, Standortsuche, Push sowie die veröffentlichte App-Version gehören ebenfalls nicht zu diesem Stand.

## 10. Live-API-Nachweis vom 01.12.2026

Nach Import und Freigabe bestätigt: **223 veröffentlichte Hilfestellen** mit den Kategorien `Frauenhaus` (153), `Psychische Hilfe` (37), `Hilfetelefon` (21), `Rechtliche Hilfe` (12). Die öffentliche Auswahl in `main.py` ist an `CATEGORY_NAMES` aus `facility_fields.py` gebunden; alle vier Kategorien sind dort eingetragen.

Für die zuvor veröffentlichten 70 Nicht-Schutzangebote enthielt das JSON **70-mal `facility_type = null`** und 70-mal `address`, `latitude` und `longitude = null`. Bei Frauenhaus-ID **44** wurde nach Einzelveröffentlichung ebenfalls `address = latitude = longitude = null` festgestellt. Nach dem Sammelupdate wurde die vollständige Ausgabe mit 223 Datensätzen bestätigt. Die im JSON sichtbaren `null`-Standorte sind **kein Nachweis fehlender DB-Adressen**.

Die Flutter-Datei `help_repository.dart` ruft `/hilfestellen` ab und bildet JSON auf `HelpFacility` ab; die Zugriffs- und Datenschutzfilter laufen **im Python-Backend**, nicht im Dart-Repository.

**Noch kein vollständiger Endpunkt-Audit:** `portal_locations.py` prüft Adminrechte und CSRF für Standortaktionen; `website.py` rendert die Homepage. Andere Router, Templates und Datenexports müssen gesondert untersucht werden. [Prüfprotokoll](echtdaten-import-veroeffentlichung.md).
