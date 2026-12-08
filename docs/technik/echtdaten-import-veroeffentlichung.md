# Echtdatenimport, Datenbereinigung und Veröffentlichung der Hilfestellen

**Stand: 1. Dezember 2026 · Technischer Abschluss des Imports und der öffentlichen API-Veröffentlichung im Projektgespräch bestätigt.**

!!! info "Einordnung"
    Die Projektgruppe hat **223 echte Hilfsangebote** in die PostgreSQL-Datenbank übernommen und mit dem Status `published` in der öffentlichen YANA-API verfügbar gemacht. Dieser technische Status ist **keine unabhängige Bestätigung** der Aktualität aller Anbieterangaben, ihrer Zustimmung zur Veröffentlichung oder der vollständigen Datenschutzkonformität. YANA bleibt ein Schul- und Entwicklungsprojekt.

## 1. Ziel und Datenquelle

Die bisherige Erprobung mit eindeutig markierten `YANA Test`-Datensätzen wurde um echte Hilfsangebote ergänzt. Die Quelldatei war eine Excel-Arbeitsmappe mit **vier Tabellenblättern**, entsprechend den vier Kategorien. Die Hilfsangebote sollten in der bestehenden `public.hilfestelle`-Tabelle gespeichert, den Kategorien zugeordnet und anschließend über `GET /hilfestellen` abrufbar sein.

| Kategorie | Veröffentlichte Datensätze am 01.12.2026 |
|---|---:|
| Frauenhaus | 153 |
| Psychische Hilfe | 37 |
| Hilfetelefon | 21 |
| Rechtliche Hilfe | 12 |
| **Gesamt** | **223** |

Die Zahlen wurden nach der Sammelveröffentlichung über pgAdmin und die öffentliche FastAPI-Abfrage kontrolliert. Für die spätere Prüfung ist der Status immer erneut direkt aus der Datenbank zu ermitteln.

## 2. Bereinigung und Import

Im Zuge der Übernahme wurden folgende Punkte im Projektverlauf bearbeitet:

1. **Testdatensätze bereinigt:** Die früheren `YANA Test`-Einträge wurden vor dem Echtdatenimport kontrolliert entfernt bzw. bereinigt. Dabei mussten abhängige Datensätze und Tabellenbeziehungen berücksichtigt werden.
2. **Optionale Angaben:** Eine Hilfestelle darf keine Anschrift besitzen. Fehlende Adressen sind kein Fehler; leere Eingabewerte dürfen nicht zu einer ungültigen Pflichtangabe führen. Auch Kontaktfelder können fehlen.
3. **Website-Hyperlinks:** In der Excel-Quelle waren Website-Adressen teilweise als Hyperlinks mit abweichendem Anzeigetext hinterlegt. Beim Import wurde die **tatsächliche URL** statt nur des sichtbaren Zelltextes berücksichtigt.
4. **Datenkontrolle:** Der projektspezifische Echtdaten-Test (`test_echtdaten.py`) wurde ausgeführt; **neun Prüfungen bestanden**. Die genaue Testimplementierung ist nicht Teil dieses Dokumentations-ZIP und wird hier nicht nachgebildet.
5. **Import und Portalprüfung:** Die vollständigen **223 Datensätze** wurden in PostgreSQL übernommen und schließlich im Verwaltungsportal angezeigt. Die anfängliche Anzeige von nur 100 Einträgen war eine Begrenzung der Portalübersicht und **kein Hinweis auf fehlende Datenbankeinträge**; die Darstellung wurde im Projektverlauf angepasst.

Der Import ist ein **bereits abgeschlossener Vorgang**. Die Schritte sind ein Ablaufprotokoll und ausdrücklich keine Anweisung, die Daten erneut zu importieren. Ein erneuter Import ohne Duplikatsprüfung könnte zusätzliche Datensätze erzeugen.

## 3. Veröffentlichungsstatus und Abfolge

Nach dem Import standen alle 223 Einträge zunächst auf `draft`.

| Schritt | Maßnahme | Kontrollierter Stand |
|---|---|---|
| A | Fünf schreibfreie Freigabeprüfungen in pgAdmin durchgeführt | Prüfergebnisse erfolgreich |
| B | Drei nicht geschützte Kategorien gesammelt veröffentlicht | 70 `published`, 153 `draft` |
| C | Für alle Frauenhäuser `is_location_public = FALSE` kontrolliert | 153 von 153 geschützt |
| D | Frauenhaus mit `facility_id = 44` als Einzeltest veröffentlicht | 71 `published`, 152 `draft` |
| E | Live-API dieses Eintrags auf geschützte Standortfelder geprüft | `address`, `latitude`, `longitude` jeweils `null` |
| F | Verbleibende 152 Frauenhäuser gesammelt veröffentlicht | **223 `published`** |
| G | Veröffentlichung und Stichproben über `GET /hilfestellen` überprüft | **223 Einträge abrufbar**, Test laut Projektverlauf erfolgreich |

Die Einzelveröffentlichung von ID 44 war bereits erfolgt, als eine erneute SQL-Aktualisierung mit der Bedingung `publication_status = 'draft'` **keine Zeile** zurückgab. Die anschließende Kontrollabfrage zeigte `publication_status = 'published'` und `is_location_public = FALSE`. **Eine leere `UPDATE ... RETURNING`-Antwort bedeutet daher nicht automatisch einen Fehler.**

Die Veröffentlichungen erfolgten teils direkt über SQL in pgAdmin. Diese direkten Datenbankänderungen sind **nicht automatisch gleichbedeutend mit den Audit- und Statusübergangsereignissen des Portal-Workflows**. Vor einem Regelbetrieb sind Nachvollziehbarkeit und ein geregelter Freigabeprozess zu ergänzen.

## 4. Öffentliche API: tatsächliches Verhalten

Der relevante Code liegt im Backend unter `services/api/main.py` und nicht im Flutter-Repository. Das Flutter-Modul `help_repository.dart` **liest** lediglich mit `_apiClient.get('/hilfestellen')` die Daten und bildet sie über `HelpFacility.fromJson` ab.

Der öffentliche FastAPI-Endpunkt `GET /hilfestellen`:

- gibt nur Einträge mit `h.publication_status = 'published'` zurück;
- begrenzt die Kategorien auf `CATEGORY_NAMES` aus `facility_fields.py`;
- liefert `address`, `latitude` und `longitude` nur nach zusätzlicher Standort- und Typfreigabe;
- unterdrückt diese drei Standortfelder bei Kategorie **`Frauenhaus` ausdrücklich immer**, auch bei einer fehlerhaft gesetzten Standortfreigabe;
- liefert andere Spalten wie `name`, `facility_type`, `phone`, `email`, `opening_hours` und `website` nach dem derzeitigen API-Vertrag unverändert.

Die Konstante `CATEGORY_NAMES` wurde in `facility_fields.py` geprüft und enthält alle vier Kategorien: `Rechtliche Hilfe`, `Hilfetelefon`, `Frauenhaus` und `Psychische Hilfe`. Die Konstante `PROTECTED_CATEGORY` ist `Frauenhaus`.

```sql
-- Ausschnitt aus der öffentlichen Sichtbarkeitslogik (sinngemäß)
WHERE h.publication_status = 'published'
  AND k.name = ANY(%s)
```

Für die drei Standortspalten gelten außerdem die Bedingungen `h.is_location_public IS TRUE`, erlaubter Einrichtungstyp in `portal_public_location_type` **und** `k.name <> 'Frauenhaus'`. Eine dieser Bedingungen nicht erfüllt bedeutet `null`.

### Verifizierter Einzeltest

Für `facility_id = 44` wurde nach der Veröffentlichung im **tatsächlich laufenden** `GET /hilfestellen` bestätigt:

```json
{
  "facility_id": 44,
  "category_name": "Frauenhaus",
  "address": null,
  "latitude": null,
  "longitude": null
}
```

*Dieser gekürzte JSON-Ausschnitt zeigt nur die für den Standortschutz wichtigen Werte; es handelt sich nicht um das vollständige API-Objekt.*

Bei der ersten API-Prüfung mit **70** veröffentlichten, nicht geschützten Hilfestellen enthielten **alle** Antworten `facility_type: null` und ebenfalls `address: null`, `latitude: null`, `longitude: null`. In dieser Antwort waren **64 Telefonnummern** und **66 Websites** vorhanden. Daraus folgt **nicht**, dass in PostgreSQL keine Adressen gespeichert sind: Der API-Filter blendet sie gegebenenfalls aus. Der technische Grund für die unterdrückte Standortausgabe ist bei diesen 70 Einträgen insbesondere der fehlende `facility_type`, der keine positive Typfreigabe ermöglicht.

## 5. Verwaltung geschützter Standorte

Die Datei `portal_locations.py` wurde im Projektgespräch überprüft:

- `GET /portal/standorte` prüft Anmeldung und Administratorrolle; die Seite kann intern gespeicherte Standortdaten anzeigen und ist daher besonders schutzbedürftig.
- `POST /portal/standorte/{facility_id}/freigeben` prüft `require_admin`, CSRF, erlaubten Einrichtungstyp, Status `published` und vorhandene Standortdaten. Die Kategorie `Frauenhaus` ist explizit ausgeschlossen.
- `POST /portal/standorte/{facility_id}/sperren` widerruft eine Standortfreigabe.
- `website.py` rendert selbst lediglich `index.html` und führt keine eigene Datenbankabfrage aus. Das Verhalten dieses Templates und seiner Skripte wurde bei dieser Kontrolle nicht vollständig auditiert.

**Prüfungsgrenze:** Ein gesicherter Endpunkt beweist nicht automatisch, dass jeder andere Router, jedes Template, jedes Log und jedes Exportformat vertrauliche Informationen schützt. Auch Namen, Telefonnummern und E-Mail-Adressen können im Einzelfall auf Schutzstandorte schließen lassen. Bei den 152 weiteren Frauenhäusern wurden Kontaktangaben vor der Sammelveröffentlichung projektintern durchgesehen; eine unabhängige Fachprüfung ist nicht dokumentiert.

## 6. Wiederholbare, schreibfreie Kontrollabfragen

Die folgenden Beispiele dürfen zur Statuskontrolle verwendet werden; sie verändern **keine** Daten.

### Veröffentlichungsstand nach Kategorie

```sql
SELECT
    k.name AS kategorie,
    h.publication_status,
    COUNT(*) AS anzahl
FROM public.hilfestelle AS h
JOIN public.kategorie AS k
  ON h.category_id = k.category_id
GROUP BY k.name, h.publication_status
ORDER BY k.name, h.publication_status;
```

### Standortfreigaben von Frauenhäusern

```sql
SELECT
    COUNT(*) AS frauenhaeuser,
    COUNT(*) FILTER (
        WHERE h.is_location_public IS TRUE
    ) AS oeffentliche_standorte,
    COUNT(*) FILTER (
        WHERE h.is_location_public IS DISTINCT FROM FALSE
    ) AS nicht_explizit_gesperrt
FROM public.hilfestelle AS h
JOIN public.kategorie AS k
  ON h.category_id = k.category_id
WHERE k.name = 'Frauenhaus';
```

**Erwarteter Zustand vom 01.12.2026:** `frauenhaeuser = 153`, `oeffentliche_standorte = 0`, `nicht_explizit_gesperrt = 0`.

### Vorbereitende Analyse für die spätere Standortsuche

```sql
SELECT
    k.name AS kategorie,
    COUNT(*) AS gesamt,
    COUNT(*) FILTER (
        WHERE NULLIF(BTRIM(h.address), '') IS NOT NULL
    ) AS mit_adresse,
    COUNT(*) FILTER (
        WHERE h.latitude IS NOT NULL AND h.longitude IS NOT NULL
    ) AS mit_koordinaten,
    COUNT(*) FILTER (
        WHERE NULLIF(BTRIM(h.facility_type), '') IS NOT NULL
    ) AS mit_einrichtungstyp,
    COUNT(*) FILTER (
        WHERE h.is_location_public IS TRUE
    ) AS standort_freigegeben
FROM public.hilfestelle AS h
JOIN public.kategorie AS k
  ON h.category_id = k.category_id
WHERE h.publication_status = 'published'
GROUP BY k.name
ORDER BY k.name;
```

```sql
SELECT facility_type
FROM public.portal_public_location_type
ORDER BY facility_type;
```

**Diese beiden letzten Abfragen wurden als nächster Schritt vorgeschlagen, aber noch nicht durchgeführt.** Ihre Ergebnisse dürfen nicht vorweggenommen werden.

## 7. Offene Aufgaben nach dem Import

1. **Datenqualität:** Anbieterangaben, Erreichbarkeit, Kontaktberechtigung und Aktualität kontinuierlich überprüfen; für Frauenhäuser zusätzlich fachlichen Schutzbedarf klären.
2. **Standortfreigaben:** Vorhandene Adressen, Koordinaten und Einrichtungstypen mit den schreibfreien Abfragen erheben. Bei Nicht-Schutzkategorien nur fachlich geeignete Datensätze klassifizieren und *einzeln* freigeben. **Keine pauschale Standortfreigabe für Frauenhäuser.**
3. **Endpunkt-Audit:** Weitere eingebundene Portal-Router, statische Inhalte, Templates und Logs auf versehentliche Offenlegung prüfen.
4. **Flutter:** Die 223 veröffentlichten Hilfestellen in der Oberfläche ausgeben; Kategorienfilter und Fehler-/Ladezustände prüfen. Karte und Umkreissuche nur für erlaubte Koordinaten implementieren und `null`-Werte korrekt behandeln.
5. **Betriebsprozess:** Für reale Daten administrierte Freigaben, Audit, Sicherungs-/Wiederherstellungsprobe sowie eine getrennte Testdatenbank etablieren.
6. **Geoapify:** Die ältere Dokumentation bestätigt erfolgreiche Tests der neuen Adressmaske in der Testumgebung am 24.11.2026, **aber keine nachgewiesene produktive Übernahme**. Dieses offene Deployment separat prüfen; der erfolgreiche Datenimport beweist es nicht.

Siehe [API-Referenz](api-referenz.md), [Standortdatenschutz](standort-datenschutz.md), [Datenmodell](datenmodell.md), [Portal-Tests](teamportal-tests.md) und [Wiedereinstieg](weiterarbeit.md).
