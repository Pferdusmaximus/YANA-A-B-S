# Entwicklungsstand und Projektmeilensteine

**Dokumentationsstand: 1. Dezember 2026 · Aktueller Pause-Punkt nach abgeschlossenem Echtdatenimport und Veröffentlichung aller 223 Hilfestellen. Die produktive Übernahme der neuen Geoapify-Erfassungsmaske bleibt getrennt davon unbestätigt.**

## 1. Zeitlicher Verlauf

| Zeitraum | Umsetzung | Ergebnis |
|---|---|---|
| Oktober 2026 | Ubuntu-VPS, PostgreSQL, pgAdmin, FastAPI, Nginx/HTTPS | Server und GET-API erreichbar |
| Oktober/November 2026 | Flutter-Entwicklungsumgebung; API-Models, Repositories, Controller und Tests | Technische Grundlagen für App und API-Anbindung |
| November 2026 | Öffentliche Website, GitHub-Workflow und CORS | Website auf IONOS erreichbar, lokaler Flutter-Web-Zugriff möglich |
| November 2026 | Login, Session-Hash, Argon2, CSRF, Nginx-Loginbegrenzung | Geschütztes Verwaltungsportal |
| **17.11.2026** | Hilfestellen anzeigen und vorhandene Kontaktfelder bearbeiten | Test und produktive Browserprüfung mit Audit bestanden |
| **18.11.2026** | Neue Hilfestellen erfassen, ID automatisch generieren, Audit | Funktionstests und fiktiver Speichertest erfolgreich; produktiv |
| **18.11.2026** | Veröffentlichungsstatus und öffentliche API-Filterung | `draft` / `pending_review` / `published`; API liefert nur `published` |
| **18.11.2026** | Freigabeaktionen für Neuaufnahmen | Einreichen, Freigeben, Zurückweisen und Zurücknehmen getestet; produktiv |
| **18.11.2026** | Partnerrolle und Einrichtungszuordnung | `admin`/`partner`, `portal_facility_assignment`; Testpartner kann eigene Einrichtung sehen |
| **18.11.2026** | Änderungen an veröffentlichten Einträgen | Getrennter Entwurf, Admin-Freigabe, öffentliche API erst danach aktualisiert; E2E-Test und Produktivprüfung bestanden |
| **23.11.2026** | Partnerverwaltung im Portal | Account-Erstellung mit Startpasswort, Zuweisen/Entfernen, eigener Pflicht-Passwortwechsel |
| **23.11.2026** | Account-Lebenszyklus | Deaktivieren, Reaktivieren und Admin-Reset; 12 Integrationstests nach Nutzerangabe bestanden, produktiv bereitgestellt |
| **24.11.2026** | Öffentlicher Datenschutzfilter für Standorte | Einzel- und Typfreigabe für Adresse/Koordinaten, DB-Trigger, Administratorverwaltung; Test und Produktivprüfung bestanden |
| **24.11.2026** | Website-Design | Einheitliche weiß-lila Farbpalette, Navigation/Logout, kompakte Partner- und Standorttabellen; produktiv bestätigt |
| **24.11.2026** | Geoapify-Geocoding | Adresseingabe, echte externe Suche, Bestätigungscode und Speicherung mit/ohne Koordinaten in Testumgebung erfolgreich geprüft; Produktivdeployment noch nicht bestätigt |
| **01.12.2026** | Echtdatenimport und Bereinigung | Vier Excel-Kategorien, 223 Hilfsangebote; URL-Hyperlinks berücksichtigt, frühere Testeinträge bereinigt, neun Echtdatenprüfungen bestanden |
| **01.12.2026** | Portal-Datenbestand | Alle 223 Hilfestellen sichtbar; vorherige 100er-Ansichtsbegrenzung behoben |
| **01.12.2026** | Veröffentlichung und API-Kontrolle | 70 Nicht-Schutzangebote, 1 Frauenhaus als Einzeltest, 152 restliche Frauenhäuser; insgesamt 223 `published`, GET `/hilfestellen` erfolgreich |
| **01.12.2026** | Schutz der Frauenhäuser | Für 153 Frauenhäuser `is_location_public = FALSE`; API-Test ID 44 zeigt keine Adresse oder Koordinaten |

## 2. Aktueller Funktionsstatus

| Funktion | Status |
|---|---|
| Öffentliche YANA-Website | **Implementiert** |
| Öffentliche GET-API | **Implementiert**, 223 veröffentlichte echte Hilfsangebote (Stand 01.12.2026), zusätzliche Standortfilter aktiv |
| Admin- und Partner-Login / Sessions / Logout / CSRF | **Implementiert und geprüft** |
| Hilfestellen anlegen | **Portal-Neuanlage implementiert**; ältere `YANA Test`-Beschränkung in Formularen separat vom abgeschlossenen SQL-Echtdatenimport betrachten |
| Entwürfe bearbeiten und einreichen | **Implementiert** |
| Neuaufnahmen freigeben / zurückweisen / zurücknehmen | **Implementiert** (Adminentscheidung) |
| Partner sehen nur zugewiesene Einrichtungen | **Implementiert und im Browser geprüft** |
| Änderungsvorschläge veröffentlichter Einträge | **Implementiert**, Name/Telefon/E-Mail/Öffnungszeiten |
| Administrator prüft Änderungsvorschläge | **Implementiert**, alt/neu, Freigabe/Zurückweisung |
| Audit-Protokollierung | **Implementiert**; noch keine allgemeine Audit-Webansicht |
| Partnerkonten über Website erstellen / zuordnen | **Implementiert**; Accountverwaltung unter `/portal/partner` |
| Startpasswort, Pflichtwechsel und eigenes Passwort ändern | **Implementiert und mit Testpartner geprüft** |
| Account deaktivieren, reaktivieren, Passwort-Reset | **Implementiert und E2E-getestet** |
| Standortdaten öffentlich schützen | **Implementiert und produktiv** für `address`, `latitude`, `longitude` mit separater Standortfreigabe; weitere sensible Daten offen |
| Administratorseite Standortfreigaben | **Implementiert und produktiv**, Tabelle/Suche/Filter/Detailaktionen |
| Automatische Adresseingabe bei Neuanlage | **Testumgebung erfolgreich**, Geoapify-Speichertest bestanden; Deployment noch offen |
| Fachliche/umfassende Datenschutzfreigabe echter Einrichtungen | **Noch offen**, obwohl 223 Datensätze bereits technisch öffentlich erreichbar sind |
| Hilfestellen komplett löschen | **Offen** |
| App-Download und vollständige mobile UI | **Noch nicht veröffentlicht / nicht vollständig nachgewiesen** |
| Reale anonyme Beratung und verifizierte Notfallhilfe | **Nicht als produktiver Dienst verfügbar** |

## 3. Relevante Korrekturen

- `hilfestellen_bearbeiten.html` muss im Template-Renderaufruf im **Plural** referenziert werden.
- Die Erstellungsmaske benötigte ein gespeichertes und übertragenes HTML-Template mit `<input name="csrf_token">`; erst danach bestanden alle zehn Funktionstests.
- Beim Partnerlogin zeigte das Dashboard zunächst **„Keine Berechtigung“**, obwohl Python-Rollenprüfungen und DB-Zuordnung korrekt waren. Ursache war der alte `admin`/`team`-Zweig im Dashboard-Template; nach Umstellung auf `admin`/`partner` konnte der Partner seine Hilfestelle öffnen.
- FastAPI-Route-Introspektion über `app.routes` zeigte bei verschachtelten Routern nicht alle Pfade; ein realer `TestClient`-Aufruf bestätigte die Endpunkte.
- Testkopie und Produktivcode nutzen dieselbe PostgreSQL-Datenbank; frühere E2E-Schreibtests wurden mit fiktiven Daten durchgeführt. Am 01.12.2026 kamen die gesondert dokumentierten realen Import- und Freigabeänderungen hinzu.

## 4. Nachweise und Entwicklungsprozess

Entwickelt wird unter Windows/VS Code, versioniert über GitHub, geprüft in `~/yana-portal-test` und nach bestandenen Tests mit Sicherung in `~/yana-backend` bereitgestellt. Der produktive Systemdienst heißt `yana-api`. Automatische Integrationshilfen/ZIP-Pakete waren nur temporäre Entwicklungswerkzeuge; die dauerhaft benötigten Python-Module, Templates, CSS-Änderungen, Migration und sinnvolle Tests bleiben im Projekt nachvollziehbar dokumentiert.

## 5. Nächste Meilensteine

Die Administrator-Benutzerverwaltung, der zweistufige Standortschutz und das weiß-lila Webdesign sind umgesetzt. **Als nächstes die noch nicht ausgeführte, schreibfreie Standortbestandsanalyse in pgAdmin** durchführen (Adressen, Koordinaten, Einrichtungstypen und freigegebene Typen); danach freigabefähige Nicht-Schutzstandorte und Flutter-Umkreissuche planen. Der **Geoapify-Produktivrelease bleibt ein eigenständiger offener Punkt**. Zusätzlich: isolierte Testdatenbank, Regressionstests, Fachprüfung echter Kontakte und Audit der direkten SQL-Freigaben. Siehe [Wiedereinstieg](weiterarbeit.md).

## 6. Nachtrag 23.11.2026: Partner- und Passwortverwaltung

Hinzugekommen sind `portal_partners.py`, `portal_password.py`, die Vorlagen `partner.html`, `partner_erstellt.html` und `passwort_aendern.html` sowie die Datenbankspalte `must_change_password`. Die Endpunkte unterstützen Account-Erstellung, Partner-/Einrichtungszuordnung, verpflichtenden Startpasswortwechsel, Deaktivierung, Reaktivierung und Passwort-Reset. Die schreibfreien Prüfungen und der vollständige Lifecycle-Test (12 Prüfschritte) wurden erfolgreich abgeschlossen; die anschließende produktive Bereitstellung wurde im Gespräch als erfolgreich bestätigt. Näheres unter [Benutzerverwaltung](teamportal-benutzerverwaltung.md).

## 7. Nachtrag 01.12.2026: 223 echte Hilfsangebote

**Ergebnis:** 153 Frauenhäuser, 37 psychische Hilfe, 21 Hilfetelefone, 12 rechtliche Hilfen, zusammen **223 veröffentlichte Hilfestellen**. Alle wurden aus vier Excel-Kategorien übernommen; Testdaten bereinigt und URL-Hyperlinks korrekt behandelt. Der erfolgreiche `test_echtdaten.py` meldete neun bestandene Prüfungen. Nach fünf weiteren Freigabeprüfungen wurden die Statuswerte in Etappen gesetzt; der API-Test der Frauenhaus-ID 44 bestätigte den Standortschutz. Die abschließende Abfrage gab laut Projektverlauf alle 223 Datensätze zurück.

**Bekannte Einschränkung:** Bei den ersten 70 Nicht-Schutzangeboten war `facility_type` in der API durchgehend `null`, ebenso die ausgegebenen Standortfelder. **Noch nicht geklärt**, ob beziehungsweise wie viele Adressen oder Koordinaten intern gespeichert sind. Unabhängige fachliche Daten-/Datenschutzprüfung und zusätzliche Endpunkt-Audits stehen noch aus. Details unter [Echtdatenimport und Veröffentlichung](echtdaten-import-veroeffentlichung.md).
