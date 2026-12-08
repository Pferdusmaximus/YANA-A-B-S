# Wiedereinstieg: aktueller Stand und nächste Aufgaben

**Projekt-Checkpoint: Dienstag, 1. Dezember 2026 · Pause nach erfolgreichem Import und Veröffentlichung aller 223 Hilfestellen.**

!!! success "Wo wir weitermachen"
    **Die 223 Hilfestellen sind vollständig importiert und technisch veröffentlicht.** `GET /hilfestellen` liefert laut abschließender Kontrolle 223 Einträge. Die 153 Frauenhäuser besitzen keine öffentliche Standortfreigabe, und ein Test an `facility_id = 44` bestätigte `null` für Adresse und Koordinaten. **Als Nächstes beginnen wir mit der bereits vorbereiteten, aber noch nicht ausgeführten schreibfreien Bestandsanalyse der Standortdaten und Einrichtungstypen.** Danach planen wir gezielte Standortfreigaben für geeignete Nicht-Schutzangebote und die Flutter-Listen-/Kartenoberfläche.

## 1. Was ist bereits abgeschlossen?

| Bereich | Verifizierter Stand |
|---|---|
| Server, Website, API | IONOS-VPS, FastAPI, PostgreSQL, Nginx/HTTPS; erreichbar |
| Website-Design | Weiß-lila YANA-Design, Navigation/Logout im Browser produktiv bestätigt |
| Verwaltungsportal | Gemeinsames Login für `admin` und `partner`, CSRF, Argon2, Sessions |
| Partnerverwaltung | Account-Erstellung, Zuordnung, Passwortwechsel, Deaktivierung/Reaktivierung und Reset |
| Hilfestellenimport | Testdaten bereinigt, vier Excel-Kategorien übernommen, 223 echte Hilfsangebote in DB/Portal vorhanden |
| Importprüfungen | Neun Echtdaten-Tests erfolgreich, fünf schreibfreie Freigabeprüfungen durchlaufen |
| Statusfreigabe | 70 Nicht-Schutzangebote, 1 Frauenhaus als Einzeltest, danach 152 Frauenhäuser: **223 `published`** |
| API-Abfrage | Öffentliche `/hilfestellen`-Antwort nach Abschluss mit 223 Einträgen bestätigt |
| Frauenhaus-Standortschutz | `is_location_public = FALSE` bei 153 Frauenhäusern; Live-API-Test für ID 44 mit drei `null`-Standortfeldern |
| Geoapify-Neuanlage | Erfolgreiche Tests am 24.11.2026 in `~/yana-portal-test` – **Produktivübernahme weiter nicht belegt** |
| Flutter | Models, Repositories, Controller und Basistests vorhanden; vollständige UI/Kartenintegration offen |

Vollständiges Ablaufprotokoll: [Import und Veröffentlichung](echtdaten-import-veroeffentlichung.md).

## 2. Nächster konkreter Schritt: Datenbestand untersuchen

Die spätere Umkreissuche benötigt Koordinaten, die **fachlich öffentlich freigegeben** werden dürfen. Im ersten API-Test mit 70 veröffentlichten Nicht-Schutzangeboten waren **alle** `facility_type`-Werte `null`; dadurch waren auch sämtliche Adressen und Koordinaten in der API `null`. Unklar ist bisher, wie viele Standortangaben tatsächlich in PostgreSQL vorhanden sind.

1. In **pgAdmin 4** die beiden **nur lesenden SQL-Abfragen** aus [Abschnitt 6 des Importprotokolls](echtdaten-import-veroeffentlichung.md) ausführen: *Bestandsanalyse nach Kategorie* und *Positivliste der Standorttypen*.
2. Ergebnisse pro Kategorie dokumentieren: Gesamtzahl, `address` vorhanden, Koordinatenpaar vorhanden, `facility_type` vorhanden, `is_location_public = TRUE`.
3. Prüfen, welche Nicht-Schutzangebote überhaupt eindeutig lokalisierbar sind und ob eine Veröffentlichung ihrer Standorte fachlich erwünscht ist.
4. **Keine** pauschale Standortfreigabe und **keine** automatische Standortermittlung geschützter Frauenhäuser durchführen.
5. Erst danach Datentypen/Freigaben kontrolliert und nachvollziehbar pflegen; öffentlichen Endpunkt und Flutter-Umgang mit `null` testen.

## 3. Danach: Flutter und Qualitätssicherung

- Alle **223** veröffentlichten Datensätze in Flutter laden und nach `category_name` filtern; Ladezustand, Fehleranzeige und fehlende Kontaktangaben korrekt behandeln.
- Karte/Umkreissuche nur für Datensätze mit **freigegebenem Koordinatenpaar** vorsehen; Datensätze ohne Koordinaten weiterhin in Listen anbieten.
- Vertrauliche Frauenhäuser über geeignete öffentliche Kontaktwege auffindbar halten, ohne Standortmarker, Adresslinks oder Navigation zum Schutzstandort.
- Weitere `main.py`-Router, Portaltemplates, JavaScript und Logs auf versehentliche Offenlegung prüfen. `portal_locations.py` und `website.py` wurden eingesehen; **kein vollständiges Sicherheits-Audit** ist erfolgt.
- Fachliche Anbieterprüfung, redaktionellen Freigabeprozess, Datenaktualisierung und Nachvollziehbarkeit der SQL-Sammelupdates ergänzen.
- Testdatenbank von der produktiven `app_db` trennen, Backup-Restore testen und automatisierte Regressionstests/CI einrichten.

## 4. Separat offen: produktiver Geoapify-Release

Am **24.11.2026** wurden Geoapify-Abfrage, signierte Bestätigung und das Speichern von Entwürfen mit und ohne Koordinaten erfolgreich unter `~/yana-portal-test` getestet. Eine Übernahme der neuen Adresseingabe in den **produktiven** Code ist im übergebenen Dokumentationsstand nicht belegt; der Echtdatenimport am 01.12.2026 beweist dies ebenfalls nicht.

Vor einem Release: aktuelles Produktivverzeichnis/Codeversion kontrollieren, Sicherung der Dateien und DB-Backup vornehmen, `GEOAPIFY_API_KEY` nur in geschützter `.env` halten, getestete Dateien gezielt übernehmen, Import-/HTTP-Tests durchführen und Browserfunktion nach dem Restart verifizieren. Vollständige Datei- und Deploymentliste: [Geoapify](geocoding.md) und [Portal-Deployment](teamportal-deployment.md).

## 5. Entwicklungsorte und Arbeitsregeln

| Zweck | Ort |
|---|---|
| Windows-/VS-Code-Quellordner | `YANA-A-B-S/services/api/` |
| GitHub-Kopie auf VPS | `~/yana-deploy-source/` |
| Getestete Backend-Dateien | `~/yana-portal-test/` |
| Produktiver FastAPI-Code | `~/yana-backend/` |
| Produktive Konfiguration | `~/yana-backend/.env` |
| Produktiver Dienst | `yana-api` |
| Datenbank | PostgreSQL `app_db`, bislang auch von Testkopie verwendet |

GitHub-Push allein führt **kein** produktives Deployment durch. SQL- und Codeänderungen vorab sichern, diffen und nach dem Test dokumentieren; keine Geheimnisse oder vertraulichen Schutzadressen nach GitHub oder MkDocs übernehmen. Für das bereits abgeschlossene Import-/Freigabepaket **keine alten INSERT- oder UPDATE-Skripte unkontrolliert erneut ausführen**.
