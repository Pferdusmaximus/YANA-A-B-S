# Technische Dokumentation

Diese Seiten dokumentieren den **Stand bis zum 1. Dezember 2026**. Die älteren Abschnitte halten frühere Entwicklungsmeilensteine fest; die neue Ergänzung dokumentiert die **223 importierten und veröffentlichten echten Hilfsangebote**. *Geplant* bedeutet ausdrücklich **nicht implementiert**.

## System, Server und Datenbank

- [Systemarchitektur](architektur.md) – öffentliche Website, Browserportal, Flutter, FastAPI, Nginx und PostgreSQL.
- [REST-API und Portal-Routen](api-referenz.md) – öffentliche JSON- und geschützte HTML-Endpunkte.
- [Relationales Datenmodell](datenmodell.md) – ursprüngliches ER-Modell mit acht Tabellen.
- [Zusätzliche Portal-Datenbanktabellen](teamportal-datenbank.md) – Accounts, Sessions, Audit, Partnerzuordnung und Änderungsanträge.
- [Betrieb, Backups und Sicherheit](betrieb-sicherheit.md) – Ist-Stand, Risiken und offene Schutzmaßnahmen.
- [Technische Entscheidungen](entscheidungen.md) – Begründung für die Architektur.

## Website, Teamportal und Datenpflege

- [Öffentliche Website](website.md) – Inhalte, Templates und bisherige Bereitstellung.
- [Teamportal-Architektur und Rollen](teamportal-architektur.md) – Struktur, URLs und Verantwortlichkeiten.
- [Login, Sessions und CSRF](teamportal-login.md) – PostgreSQL-Authentifizierung, Cookie-Sicherheit und Pflicht-Passwortwechsel.
- [Partner- und Benutzerverwaltung](teamportal-benutzerverwaltung.md) – Admin erstellt und verwaltet Partner inklusive Startpasswort, Zuordnungen und Account-Lebenszyklus.
- [Hilfestellenverwaltung](teamportal-hilfestellen.md) – Neuaufnahme, Entwürfe und Veröffentlichung.
- [Echtdatenimport und Freigabe am 01.12.2026](echtdaten-import-veroeffentlichung.md) – Excel-Import, Datenbereinigung, Tests, Freigaben und API-Ergebnisse.
- [Änderungsvorschläge und Freigabe](teamportal-aenderungsfreigabe.md) – Änderungen an bereits veröffentlichten Einträgen und Adminprüfung.
- [Portal-Tests](teamportal-tests.md) – tatsächliche HTTP-Statuscodes und Speichertest.
- [Portal-Fehlerbehebung](teamportal-troubleshooting.md) – beobachtete Probleme und Korrekturen.
- [GitHub und Deployment](git-deployment.md) – Entwicklung/Server-Dateikopien, Git-Konflikte und `.gitignore`.
- [Produktive Bereitstellung](teamportal-deployment.md) – Backup, Testumgebung, Neustart und Rollback.
- [Wiedereinstieg und nächste Aufgaben](weiterarbeit.md) – **Datenschutz, isolierte Testdatenbank und Qualitätsverbesserungen**.

## Flutter / Dart

- [Drei-Schichtenmodell](flutter-architektur.md) – Model, Repository, Controller und Präsentation.
- [Flutter: API-Anbindung](flutter-api-anbindung.md) – HTTP-Client, Models und Repositories.
- [Flutter: Controller](flutter-controller.md) – `ChangeNotifier` und UI-Zustände.
- [Flutter: Tests](flutter-tests.md) – Live- und Unit-Tests.
- [Flutter: Fehlerbehebung](flutter-troubleshooting.md) – Android SDK, OneDrive, Dart-Typen, HTTP 400 und CORS.
- [Flutter: Teamübergabe](flutter-teamworkflow.md) – Zusammenarbeit bei der UI.

## Verlauf und Grundlagen

- [Entwicklungsstand und Änderungsprotokoll](entwicklungsstand.md) – Meilensteine bis 01.12.2026.
- [Server-Fehlerbehebung](troubleshooting.md) – Infrastruktur- und Betriebsprobleme.
- [Quellen](quellen.md) – Offizielle technische Referenzen.

Für eine Reproduktion mit Testdaten siehe [Installation und Quick Start](../installation/index.md). Für die Portalbedienung siehe [Benutzung des Teamportals](../nutzung/teamportal.md).

## Aktualisierung 24.11.2026

- **Öffentliche Standortfelder:** [zweistufige Datenschutzfreigabe](standort-datenschutz.md) produktiv geprüft, inklusive Administratorseite `/portal/standorte` und automatischem Widerruf bei Standortänderung.
- **Website-Oberfläche:** [weiß-lila YANA-Designsystem](designsystem.md) für Landingpage und Teamportal, mit kompakter Partner- und Standorttabelle.
- **Geocoding:** [Geoapify-Adresseingabe](geocoding.md) mit echter externer Anfrage, signiertem Bestätigungscode und Tests für Entwürfe mit/ohne Koordinaten **in der Testumgebung erfolgreich**. Die produktive Bereitstellung der neuen Adressmaske ist noch nicht bestätigt.
- **Historischer Stand (24.11.):** Damals sollte die produktive Geoapify-Übernahme folgen; die Ausführung ist bis zum neuen Checkpoint weiterhin nicht belegt.

## Aktualisierung 01.12.2026

- **Echte Hilfsangebote:** 223 Datensätze in vier Kategorien übernommen, Testeinträge bereinigt, neun Echtdatenprüfungen erfolgreich; 223 `published` in Datenbank und API bestätigt. Siehe [Import- und Veröffentlichungsprotokoll](echtdaten-import-veroeffentlichung.md).
- **Frauenhäuser:** 153 Einträge mit gesperrtem Standort; Live-API-Test an ID 44 zeigt `address`, `latitude`, `longitude` als `null`.
- **Nächster Schritt:** [Bestandsanalyse der Standortdaten, Einrichtungstypen und Positivliste](weiterarbeit.md), danach Flutter-Listen-/Kartenfunktion; noch keine Ergebnisse der Analyse vorwegnehmen.
