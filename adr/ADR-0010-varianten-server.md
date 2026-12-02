# ADR-0010: Build-Varianten und Server-Variante

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag   Klasse: C   Datum: 2026-12-01
Teilweise ersetzt durch ADR-0022 (Varianten), ADR-0030/0034 (Katalog, Jobs) und ADR-0042 (flacher Body, Schema aus FieldSpec).
Betrifft: P1, P2

Nachtrag (Runde 4.1): Varianten durch ADR-0022 (native Ressourcen) präzisiert; Ausgabeschema durch ADR-0020.

## Entscheidung

**Varianten (P1):** Flutter-Flavors `normal`, `gold`, `nightly` plus `--dart-define` für `APP_ID`,
`APP_NAME`, `APP_LOGO`, `CHANNEL`, `BASE_URL`. Drei IDs (Q-03): `de.sman42.gc_wizard`,
`…_gold`, `…_nightly`. Kein Quellcode- oder Bildaustausch je Build; Logo und Name kommen aus der
Konfiguration. Nightly trägt einen Kanal-Schalter (Update-Hinweise, Beta-Kennzeichen).

**Server (P2):** Eigenes Paket `gcw_server` (nur `gcw_core`, kein Flutter), Einstieg
`bin/server.dart`, Schema aus `ToolField`:

| Endpunkt | Zweck |
|---|---|
| `GET /health` | Lebendigkeit, Version |
| `GET /tools` | IDs, Kategorien, Server-Status (`supported`/`unsupported`) |
| `GET /tools/<id>` | Ein-/Ausgabeschema (Typen, Pflicht, Defaults, Enum, Modus) |
| `POST /tools/<id>` | `{"fields": {...}, "mode": "encode"}` → `{"result": {...}}` |
| `GET /openapi.json` | generierte OpenAPI-Beschreibung |

**Fehler:** `application/problem+json` mit `type`, `title`, `code`, `fields`; 400 (Syntax), 422
(Validierung), 404 (unbekannt/omitted), 409 (Job beendet), 429 (Job-Limit), 504 (Timeout), 500 (intern, ohne Stacktrace).
**Grenzen:** synchron, Timeout 10 s (konfigurierbar), keine Jobs/Streaming, keine Auth (A-05).
**i18n:** Fehlertexte über `Accept-Language`/`code`; Ergebnisdaten bleiben unübersetzt.
**Konfiguration:** `HOST`, `PORT`, `GCW_TIMEOUT_MS`, `GCW_LOG_LEVEL` (ENV/Argumente).

## Kontext

Der Bestandsserver (`gcw_server`) startet shelf auf `localhost:4044`, kennt **5** Mapper
(AlphabetValues, Morse, Reverse, RomanNumbers, Rotator), importiert `deeplinks.dart` (Flutter-UI) und
hat kein Schema, keine Registry-Anbindung und keine Fehlerabbildung. Gold/Nightly existieren heute nur
als Name/Logo, nicht als Build-Konfiguration; die App-ID ist fest.

## Optionen

| Option | Deckt IDs ab | Wartbarkeit | Abhängigkeiten | Migration | Web/Performance |
|---|---|---|---|---|---|
| 1. Status quo (5 Mapper, feste ID) | P1/P2 nein | zwei Wahrheiten | shelf in App | keine | Server unbrauchbar |
| 2. **Schema aus `ToolField` + Flavors** | P1, P2 | eine Definition, generiert | `shelf` nur im Server | 1.056 Tools automatisch | gut |
| 3. Handgeschriebene REST-Endpunkte je Tool | P1/P2 | 1.056 Stellen | wie 2 | sehr hoch | gut |

## Begründung

Option 2 nutzt genau die Struktur, die für UI und Tests ohnehin entsteht: `ToolField` beschreibt
Name, Typ, Pflicht und Default; daraus lässt sich das JSON-Schema ableiten. Nicht schemafähige Tools
( Dateien, Karte, Painter, Streaming) sind `omitted` und liefern 404 mit Grund, nicht still versteckt
(Q-02). Flavors erfüllen P1 ohne Codeänderung; die drei IDs erhalten getrennte Speicherbereiche.

## Konsequenzen und Risiken

- **Schema-Grenzen**: Koordinaten, Tabellen und Key-Value werden als strukturierte JSON-Typen
  definiert; Bilder/Dateien sind `omitted`. Die omitted-Liste wird generiert und getestet.
- **Kein Auth/Betrieb**: Hosting, Rate-Limits, TLS sind nicht Teil des Auftrags (A-05); der Server ist
  ein Beleg, kein öffentlicher Dienst.
- **Timeout**: Lange Tools (Primzahlen, Hash-Breaker) laufen in den Timeout; sie bleiben 504 und
  werden nicht in Jobs ausgelagert (Q-02).
- **OpenAPI** wird aus demselben Schema erzeugt; Abweichungen zwischen Doku und Server sind damit
  ausgeschlossen.
- **Varianten**: Nightly-Updates und Store-Kanäle sind Betriebsthema (B-05); die Architektur liefert
  nur die Schalter.

## Umkehrbarkeit / Überprüfen, wenn

Hoch: Der Server ist ein separates Paket; Endpunkte lassen sich versionieren (`/v1/...`). Überprüfen,
wenn mehr als ~20 % der Tools nicht schemafähig sind oder wenn ein Timeout die wichtigsten Tools
unbrauchbar macht (dann Jobs nachziehen, neuer ADR).

## Annahmen

A-05 (kein Auth/Betrieb), Q-02 (Umfang), Q-17/ADR-0030 (Katalog), Q-03 (IDs). Keine neuen Annahmen.

## Nachtrag Runde 4.5 (Server-Katalog)

Nicht sinnvolle Tools (Symboltabellen, Karte, Painter, Dateien, UI-only) werden **nicht exponiert**:
`server: omitted(reason)`; direkter Aufruf 404, kein 501. `GET /tools`/OpenAPI listen nur exponierte
Tools (ADR-0030). Der 501-Anteil entfällt.

## Nachtrag Runde 5.2 (ADR-0034)

Jobs: POST /tools/<id>/jobs (202), GET /jobs/<id>, DELETE /jobs/<id> (409 auf beendete),
Limit 429 mit Retry-After, TTL/Timeout über GCW_JOB_*. Kurze Tools bleiben synchron mit Timeout.

