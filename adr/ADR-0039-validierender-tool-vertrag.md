# ADR-0039: Validierender Tool-Vertrag (kein stiller Default)

Status: Vorschlag · Klasse: C · Datum: 2026-12-01
Betrifft: T2, Q1, P2, TOOL-024

## Entscheidung

Jedes Tool validiert seine Eingaben **beim Bau des Modells**. Die eine Klasse `Tool<M>` liefert
`definition`, `parse(values) → Result<M>` und `execute(model, mode, ctx)`. Fehlende oder falsch
typisierte Werte ergeben `Err(AppException('error_field_type'))` und werden nie durch `0`, `''` oder
einen anderen Default ersetzt (ERR-004). UI und Server behandeln den Fehler wie jeden anderen
typisierten Fehler.

Die frühere Phase 2 (**Zusammenführung der Typen**) ist **umgesetzt**: `ToolMeta`, `ModelFactory`,
`RunnerFn`, `ToolRunner` und `JobToolRunner` entfallen; die Registrierung hält nur noch einen
`ToolEntry` als gelöschter Adapter um `Tool<dynamic>`.

## Kontext

Der Prototyp nutzte `(values['x'] as num?) ?? 0` und `as String? ?? ''`. Ein Tippfehler im Feldnamen
oder ein falscher JSON-Typ wurde damit still zu einem falschen Ergebnis; der Server antwortete im
Fehlerfall mit 500 und Exception-Text. Das verletzt Q1 und P2.

## Optionen

| Option | Deckt Q1/P2 | Aufwand | Risiko |
|---|---|---|---|
| A: Defaults beibehalten | nein | null | falsche Ergebnisse, 500er |
| **B: validierende Fabrik (`Result`)** | ja | klein pro Tool | Boilerplate je Modell |
| C: vollständiges `Tool<M>`-Refactoring | ja | groß, querschnittlich | Registrierung/Generator |

## Begründung

B behebt den Fehler an der Quelle (Modellbau) und lässt Registry, Generator und UI unverändert.
Der Server kann dieselbe Validierung nutzen (422 statt 500). C ist wünschenswert, aber für 800 Tools
ein eigener Migrationsschritt; B ist Voraussetzung dafür, nicht Ersatz.

## Konsequenzen

- `Tool<M>` mit `parse`/`execute`; `ToolEntry` bleibt als gelöschter Adapter für Registry, UI und Server.
- `ToolEntry.runValues` wandelt `Err` in `JobFailed` (UI zeigt es, Server 422).
- Jedes Tool hat eine `create`-Funktion, die Pflichtfelder prüft; Tests decken den Fehlerfall ab.
- Server: `_validate` prüft zusätzlich Feldtypen aus `FieldSpec` (400/422, problem+json).
- Kein `as XModel` mehr nötig, weil die Fabrik typisiert liefert.

## Umkehrbarkeit / Überprüfen, wenn

Wenn die Typen weiter zusammengeführt werden, bleibt die Regel „kein stiller Default“ unverändert.

## Annahmen

- `AppException('error_field_type')` ist als UI-Text vorhanden (L10N).
- Die Schema-Validierung im Server bleibt vorerst bei `FieldSpec`; OpenAPI folgt später.
