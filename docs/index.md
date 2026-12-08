# YANA – You Are Not Alone

**Hilfe finden. Informationen erhalten. In schwierigen Situationen schneller handeln.**

YANA ist ein Schul- und Entwicklungsprojekt für eine mobile Anwendung, die betroffenen Frauen den Zugang zu Notfallkontakten, Hilfestellen und Informationen zur Gewaltprävention erleichtern soll. Neben der Flutter-App gibt es eine öffentliche Informationswebsite und ein gemeinsames, geschütztes Verwaltungsportal für das YANA-Team und externe Partnerorganisationen. Technische Grundlage sind Flutter/Dart, FastAPI, PostgreSQL und Nginx auf einem IONOS-VPS.

**Dokumentationsstand: 1. Dezember 2026.** Neu gegenüber dem vorherigen Stand vom 24. November: Die bisherigen fiktiven Hilfestellen wurden bereinigt, **223 echte Hilfsangebote** aus vier Excel-Kategorien importiert, geprüft und technisch veröffentlicht. Die öffentliche FastAPI-Schnittstelle `GET /hilfestellen` liefert nach bestätigter Abschlussprüfung alle 223 Einträge. Von diesen sind **153 Frauenhäuser**; ihre `address`-, `latitude`- und `longitude`-Felder bleiben im kontrollierten API-Endpunkt geschützt. [Import- und Veröffentlichungsprotokoll](technik/echtdaten-import-veroeffentlichung.md).

> **Entwicklungs- und Sicherheitshinweis:** YANA bleibt ein Schulprototyp, kein regulärer Notfall- oder Beratungsdienst. **Die tatsächliche Veröffentlichung echter Hilfsangebote ist jetzt erfolgt**, aber sie ist nicht mit einer unabhängigen Freigabe sämtlicher Angaben für einen Realbetrieb gleichzusetzen. Der öffentliche Endpunkt schützt nur bestimmte Standortfelder; auch Namen und Kontaktdaten können schutzwürdig sein. Eine umfassende Fach-/Datenschutzprüfung sämtlicher Endpunkte, betroffener Organisationen und Kontakte ist noch offen. Im Notfall offizielle Notrufstellen kontaktieren.

## Aktueller Datenbestand (01.12.2026)

| Kategorie | `published` |
|---|---:|
| Frauenhaus | 153 |
| Psychische Hilfe | 37 |
| Hilfetelefon | 21 |
| Rechtliche Hilfe | 12 |
| **Gesamt** | **223** |

Die Bereinigung, der Import und die Freigabe wurden über pgAdmin, Portalansicht und öffentliche JSON-Antwort überprüft. Das Portal hatte zwischenzeitlich eine Anzeigegrenze von 100 Einträgen; dies betraf **nicht** die Anzahl der gespeicherten Einrichtungen und wurde im Projektverlauf behoben.

## Portal und zentrale Neuerungen

- [Verwaltungsportal benutzen](nutzung/teamportal.md) – gemeinsamer Login und unterschiedliche Funktionen für `admin` und `partner`.
- [Echtdatenimport und Freigabe 01.12.2026](technik/echtdaten-import-veroeffentlichung.md) – Datenbereinigung, Prüfungen, Kategorien, Einzeltest und Sammelveröffentlichung.
- [Portalarchitektur und Rollenmodell](technik/teamportal-architektur.md) – ein Portal, Berechtigung pro Einrichtung, Module und Datenfluss.
- [Partner- und Benutzerverwaltung](technik/teamportal-benutzerverwaltung.md) – Partner erstellen, Hilfestellen zuweisen, Accounts deaktivieren/reaktivieren und Startpasswort zurücksetzen.
- [Bedienung der Partnerverwaltung](nutzung/partnerverwaltung.md) – Anleitung für Administratoren und Partner.
- [Hilfestellenverwaltung](technik/teamportal-hilfestellen.md) – erfassen, Entwürfe bearbeiten, einreichen und veröffentlichen.
- [Standortdatenschutz](technik/standort-datenschutz.md) und [Standortfreigaben bedienen](nutzung/standortfreigaben.md) – zweistufige Freigabe von Adresse und Koordinaten; ausdrücklicher Schutz für Frauenhäuser.
- [Adresseingabe mit Geoapify](technik/geocoding.md) – am 24.11.2026 in der Testumgebung erfolgreich; **Produktivdeployment der neuen Eingabemaske weiterhin nicht belegt**.
- [YANA-Designsystem](technik/designsystem.md) – einheitliches Weiß-Lila-Design für bestehende und neue Portalseiten.
- [Änderungsvorschläge und Freigaben](technik/teamportal-aenderungsfreigabe.md) – veröffentlichte Daten bleiben bis zur Adminentscheidung bestehen.
- [Datenbank des Portals](technik/teamportal-datenbank.md) – Accounts, Sessions, Zuordnungen, Audit und Änderungsvorschläge.
- [Login und Sicherheit](technik/teamportal-login.md) – Argon2, Sitzungen, Rollen und CSRF.

## Gesamtdokumentation

- [Installation und Quick Start](installation/index.md) – Server, Backend, Datenbank, Website und Flutter.
- [Technische Dokumentation](technik/index.md) – Architektur, Schnittstellen, Tests, Sicherheit und Betrieb.
- [REST-API-Referenz](technik/api-referenz.md) – öffentliche Endpunkte und geschützte Browser-Routen.
- [Flutter-API-Anbindung](technik/flutter-api-anbindung.md) und [Flutter-Tests](technik/flutter-tests.md).
- [GitHub und Deployment](technik/git-deployment.md) – Entwicklung unter Windows, Testkopie und produktiver Dienst.
- [Entwicklungsstand](technik/entwicklungsstand.md) und [Weiterarbeit](technik/weiterarbeit.md).

## Nachgewiesener Stand

| Bereich | Ergebnis (Stand 01.12.2026) |
|---|---|
| PostgreSQL / FastAPI / HTTPS | Auf dem IONOS-VPS eingerichtet; öffentliche JSON-Endpunkte erreichbar |
| Öffentliche Website | Im weiß-lila Design produktiv; App-Download weiterhin ausstehend |
| Portal-Authentifizierung | Administrator-/Partnerlogin, Session, Logout, CSRF, Passwortwechsel getestet |
| Partner- und Accountverwaltung | Erstellung, Zuordnung, Deaktivierung/Reaktivierung und Passwort-Reset getestet |
| Hilfestellen | **223 echte Datensätze importiert, `published` und über `/hilfestellen` abrufbar** |
| Zugriffsrechte | Admin sieht alle; Partner nur ausdrücklich zugewiesene Einträge |
| Änderungsfreigabe | Veröffentlichung bleibt bei Entwurf/Einreichung eines Kontakt-Änderungsantrags unverändert |
| Standortdatenschutz | Serverfilter für `address`/`latitude`/`longitude`; Frauenhäuser von Standortfreigabe ausgeschlossen, Test-ID 44 bestätigt |
| Geoapify-Adresseingabe | In Testumgebung geprüft (24.11.); produktiver Release der neuen Erfassungsmaske nicht belegt |
| Audit | Portalaktionen protokolliert; **direkte SQL-Sammelupdates nicht automatisch im Portalaudit** |
| Flutter | Modelle, Repositories, Controller und Entwicklungstests vorhanden; UI/Karte noch offen |
| Fachliche Freigabe echter Angebote | **Noch nicht vollständig und unabhängig nachgewiesen** |

Das ursprüngliche ER-Diagramm bildet acht Fach-/Chat-Tabellen ab. Daneben existieren fünf Portal-Tabellen und `portal_public_location_type`. Die [Schemaübersicht](technik/datenmodell.md) beschreibt diese Erweiterungen. Der nächste Arbeitsschritt steht unter [Wiedereinstieg](technik/weiterarbeit.md).
