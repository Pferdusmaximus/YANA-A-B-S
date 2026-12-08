# Technische Entscheidungen und Begründungen

## VPS statt ausgelagerter Datenbank-Hostingplattform

Das Projekt verwendet einen bestehenden IONOS-VPS mit **2 vCores und 4 GB RAM**. PostgreSQL und das Python-Backend werden auf demselben Server betrieben. Damit können Infrastruktur und Datenbank selbst verwaltet sowie das Deployment nachvollziehbar dokumentiert werden.

### FastAPI statt selbst gehosteter Supabase-Gesamtumgebung

Zu Beginn wurde Supabase erwogen. Da die Gruppe PostgreSQL bereits auf dem VPS eingerichtet hatte und der verfügbare RAM begrenzt ist, wurde stattdessen ein **leichtgewichtiges FastAPI-Backend** mit direktem PostgreSQL-Zugriff ausgewählt.

| Kriterium | FastAPI + PostgreSQL (gewählt) | Selbst gehosteter Supabase-Stack (erwogen) |
|---|---|---|
| Ressourcen | Wenige erforderliche Dienste | Mehrere Dienste und Abhängigkeiten |
| Geschäftslogik | Frei programmierbare Python-Endpunkte | Kombination aus vorgefertigten Diensten und zusätzlicher Logik |
| Datenbank | Vorhandenes PostgreSQL nutzbar | PostgreSQL ebenfalls Kernkomponente |
| Authentifizierung/Storage/Realtime | Muss bei Bedarf separat implementiert werden | Je nach Deployment Bestandteil des Ökosystems |
| Betriebsverantwortung | Selbst zu tragen | Bei Self-Hosting ebenfalls selbst zu tragen |

**Einordnung:** Der höhere Ressourcenbedarf bezieht sich auf eine **selbst gehostete** umfassende Supabase-Installation und ist keine generelle Aussage gegen den gehosteten Supabase-Dienst. FastAPI ersetzt auch nicht automatisch sämtliche Supabase-Funktionen.

## Ubuntu 24.04 statt Ubuntu 26.04

Auf Ubuntu 26.04.1 LTS schlug der verwendete IONOS/Acronis-Installer mit einem Paketprüfungsfehler fehl. Da der Server noch keine relevanten Nutzdaten enthielt, wurde er mit Ubuntu **24.04 LTS** neu aufgesetzt. Danach konnte der Agent installiert und registriert werden. **Die Ursache des ursprünglichen Fehlers wurde nicht abschließend bewiesen.**

## PostgreSQL statt SQLite/MongoDB

Das relationale ER-Modell (Hilfestellen, Kategorien, Leistungen, Nachrichten) benötigt strukturierte Beziehungen und referenzielle Integrität. PostgreSQL unterstützt die geforderten **Primär-/Fremdschlüssel, Transaktionen, relationale Abfragen und spätere Geodaten-Erweiterungen**. Die Entscheidung ist in [Datenmodell](datenmodell.md) praktisch umgesetzt.

## GNOME und pgAdmin Desktop

Die IONOS-Konsole wurde als grafische Bedienoberfläche genutzt. Daher erfolgte die Installation von `ubuntu-desktop-minimal` und `pgadmin4-desktop`. Ein zusätzlicher RDP-Zugang wurde **nicht** eingerichtet. Für 4 GB RAM ist das grundsätzlich möglich, reduziert aber die Reserven für zusätzliche Serverdienste.

## Nginx, systemd und HTTPS

- **systemd** betreibt die API unabhängig vom Terminal und startet sie bei Fehlern erneut.
- **Nginx** ist ein separater Reverse Proxy für öffentliche HTTPS-Verbindungen; Uvicorn lauscht nur auf Loopback.
- **Let's Encrypt** liefert ein echtes öffentlich vertrauenswürdiges Zertifikat für die IP-Adresse; ein Staging-Zertifikat wurde im Setup erkannt und ersetzt.
- **Certbot-Timer + Deploy Hook** automatisieren die Zertifikatserneuerung und den Nginx-Reload.

## Flutter: getrennte Daten-, Logik- und Darstellungsschicht

Im mobilen Client werden Fachbereiche durch **Model + Repository + `ChangeNotifier`-Controller** umgesetzt. Dadurch kann ein Teammitglied die Präsentationsschicht unabhängig entwickeln. Die HTTP-Infrastruktur wird in `ApiClient` und `ApiConfig` gekapselt. Tests der Controller arbeiten mit Fake-Repositories; echte öffentliche API-Abfragen werden getrennt über `tool/` mit `dart run` geprüft. Die Entscheidung wurde durch den HTTP-400-Fehler im Flutter-Test-Runner bestätigt und ist in [Teststrategie](flutter-tests.md) beschrieben.

## Offene Entscheidungen

- Authentifizierungsmodell (einschließlich anonymer Beratung und Admin-Oberfläche).
- Rollenmodell in PostgreSQL und FastAPI.
- Standortbasierte Suche und Umgang mit potenziell vertraulichen Hilfsstandorten.
- Art und Dauer der Chatdatenspeicherung.
- Getrennte Deployment-/Test-/Produktivumgebungen.
- Ressourcenmonitoring und Lasttests auf 2 vCores / 4 GB RAM.
- Flutter-UI-Integration der **bereits getesteten** API-/Controller-Schicht (noch ausstehend).

## Nachvollziehbarkeit der Änderungen

Eine zeitliche Zusammenfassung von Servereinrichtung, TLS und neu hinzugekommener Flutter-API-Schicht steht im [Entwicklungsprotokoll](entwicklungsstand.md).

## Ergänzung November 2026: Website und geschütztes Teamportal

Für die öffentliche Website und das Portal wurde **FastAPI mit serverseitigen Jinja2-Templates**, HTML und CSS statt eines zusätzlichen JavaScript-SPA-Frameworks gewählt. Gründe: Wiederverwendung des vorhandenen Backends/Servers, geringe Infrastrukturkomplexität, klare Dateistruktur und einfache Integration von Sessions und Rollenprüfungen. Die Zuständigkeiten sind unter [Teamportal-Architektur](teamportal-architektur.md) beschrieben.

Die Anmeldung wurde auf PostgreSQL-eigene Portal-Tabellen aufgebaut und **getrennt vom Chat-Modell `nutzerin`** gehalten. Passwörter werden mit Argon2 gehasht, Sessions haben einen serverseitig prüfbaren Hash. Das Backend verwendet `admin` (YANA-Team) und `partner` (externe Organisation) und beschränkt Partnerdaten über `portal_facility_assignment`. Es protokolliert Neuaufnahmen, Statuswechsel und Änderungsfreigaben. Für veröffentlichte Kontaktdaten werden Änderungsvorschläge getrennt gespeichert und erst nach Administratorentscheidung übernommen.

Der frühere Abschnitt „Offene Entscheidungen“ stammt aus der Flutter-/Serverphase. **Login- und Basis-Rollenmodell für das interne Teamportal sind inzwischen umgesetzt**; inzwischen sind eingeschränkte Partnerrechte und Freigabeprozesse ursprünglich für fiktive Einträge vorhanden; seit 01.12.2026 gibt es zusätzlich 223 reale veröffentlichte Hilfsangebote. Inzwischen sind auch die grafische Partnerverwaltung und der **zweistufige Schutz für Adressen und Koordinaten** umgesetzt. Offen bleiben weitere vertrauliche Felder, vollständige Chat-/Nutzerinnen-Authentifizierung und die Prüfung echter Einrichtungen. Siehe [Wiedereinstieg](weiterarbeit.md).

## Entscheidung vom 23.11.2026: Benutzerverwaltung ohne Mailserver

Für den Schulprojekt-Prototyp wurde bewusst die Variante **„Automatisch generiertes Startpasswort“** gewählt. Der YANA-Administrator erstellt Partner im bestehenden Portal; `secrets.token_urlsafe(24)` erzeugt ein nur einmalig angezeigtes Passwort. Bei der ersten Anmeldung erzwingt das Backend die Änderung des Passworts. Deaktivierung, Reaktivierung und Admin-Reset setzen/entziehen die Berechtigungen serverseitig und beenden Sessions.

**Begründung:** Kein zusätzlicher Mailserver, keine öffentlichen Registrierungs- oder Einladungsendpunkte, überschaubarer Funktionsumfang und klare Rollenverteilung. **Nachteil:** Die sichere manuelle Passwortübergabe ist organisatorisch zu regeln; echte Partner erfordern weitere Verifikation, MFA und Audit. [Vollständiges Konzept](teamportal-benutzerverwaltung.md).

## Ergänzung 24.11.2026: Design und externer Geocoding-Dienst

- **Einheitliches weiß-lila Designsystem** statt mehrerer blau/türkiser Akzentvarianten: zentralisierte CSS-Regeln, gemeinsames Layout und kompakte Verwaltungslisten.
- **Geoapify als externes Geocoding** für ausdrücklich nicht vertrauliche öffentliche Anschriften. Die Anfrage erfolgt auf Knopfdruck über FastAPI statt als lokaler Geodatenindex auf dem 2-vCore-/4-GB-VPS. Der API-Schlüssel bleibt serverseitig.
- **Nullable Koordinaten** erlauben Entwürfe ohne erfolgreiches Geocoding. Eine positive Standortermittlung bedeutet noch keine öffentliche Standortfreigabe.
- **Sicherheitsgrenze:** Schutzunterkünfte dürfen nicht über den externen Dienst geocodiert werden; die Prüfung erfolgt im Backend.

Die Verbindung, Manipulationsprüfung und das Speichern wurden im Testverzeichnis erfolgreich geprüft; das neue Produktivdeployment ist zum Checkpoint noch nicht bestätigt. Siehe [Geocoding](geocoding.md) und [Wiedereinstieg](weiterarbeit.md).
