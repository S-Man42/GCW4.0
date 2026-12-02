# ADR-0001: Rebuild mit paralleler Migration

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag   Klasse: C   Datum: 2026-12-01
Betrifft: Z1, P5

## Entscheidung

GC Wizard 4.0 wird **neu gebaut**, nicht evolutiv umgebaut. Die Altapp bleibt bis zur Parität
lauffähig; migriert wird **familienweise**. Logik und Tests wandern, **Standard-Views (FormBody)
werden neu aus Deskriptoren gebaut**, **CustomBody-Widgets werden als Flutter-Code umgezogen**.
Vor der Migration wird gemeinsam genutzter Code extrahiert. Kein Big-Bang über alle Einträge.

## Kontext

Der Bestand ist technisch nicht mehr sinnvoll inkrementell zu sanieren (Zahlen aus [`bestand.md`](../bestand.md)):

- `registry.dart`: 12.314 Zeilen, 584 Imports, 810 `GCWTool` + 372 `GCWSymbolTableTool` = 1.182 Einträge.
- Eine **zweite** Tool-Liste in `all_tools_view.dart` (983 Zeilen, 328 Typen) plus 37 Selector-Listen.
- Zyklen über globale Variablen: `tools → application/i18n → registry → tools`; `refreshRegistry()`
  leert die Liste und baut sie beim Sprachwechsel neu auf.
- Kein Tool-Vertrag für Zustand: Eingaben liegen in `State`-Feldern, Tabs nur im RAM, 42 Pref-Schlüssel.
- 52 leere `catch`, **0 aktive UI-Tests**, kein globaler Fehler-Hook.
- Web: kein `web/`-Ordner (gitignored), 0 `deferred`-Importe.
- 386 Asset-Zeilen, 372 Symboltabellen, 37 Zahlenfolgen, 30 Koordinatenformate, 50 Multitool-Adapter.

Jede dieser Stellen müsste bei einer Evolution **alle** Tools gleichzeitig anfassen. Das ist mit
wenigen Hobby-Maintainern nicht beherrschbar.

## Optionen

| Option | Deckt IDs ab | Wartbarkeit | Abhängigkeiten | Migration | Web/Performance |
|---|---|---|---|---|---|
| 1. Evolution (Registry entkoppeln, i18n/Tabs/Web nachrüsten) | T1/T2 teilweise, P2/P4 kaum | dauerhaft zwei Muster, hohe Kopplung | unverändert | gering am Anfang, dann Dauerlast | schlecht (Monolith) |
| 2. **Rebuild mit paralleler Migration** | alle | klare Grenzen, ein Muster | kontrolliert (ADR-0011) | hoch, aber automatisierbar | gut (Lazy Loading, Wasm) |
| 3. Big-Bang-Rewrite | alle | kurzfristig sauber | kontrolliert | sehr hoch, kein Sicherheitsnetz | gut, aber Risiko |

## Begründung

Option 1 scheitert an der Kopplung: Ein neues Tool-Modell ohne Registry-Umbau ist nicht möglich, ein
Registry-Umbau ohne i18n-Umbau nicht sinnvoll, und der Server (P2) verlangt einen flutterfreien Kern,
den die Altapp nicht hat. Option 3 wurde verworfen, weil 1.056 Tools und ein kleines Team keinen
Big-Bang verkraften. Option 2 schneidet den Umbau in Familien, die ohnehin gleichartig sind
(25 Familien mit 375 Mitgliedern, 118 Auswahlgruppen), und hält die Altapp als Rückfall.

## Konsequenzen und Risiken

- **Doppelte Pflege** während der Migration: Fehler werden in der Altapp und im neuen Kern behoben.
  Gegenmaßnahme: Pilotfamilien zuerst, Bugfixes nur in der Altapp bis zur Ablösung der Familie.
- **Migration könnte versanden.** Gegenmaßnahme: Paritätskriterium je Familie (Logiktests grün,
  GUI-Test, Link, Server-Schema), sichtbarer Fortschritt in `migration/` (Runde 7).
- **Testnetz fehlt heute.** Die 874 Logiktests werden zum Sicherheitsnetz; GUI-Tests entstehen neu
  (ADR-0009). Ohne sie keine Familienfreigabe.
- **Regressionsrisiko in Sonderfällen** (Karte, Painter, Formelrechner): Sie werden nicht automatisch
  migriert, sondern einzeln (Szenarien 4, 8, 13).

## Umkehrbarkeit / Überprüfen, wenn

Mittel: Der Rebuild läuft parallel; eine Familie kann zurückgestellt oder in der Altapp belassen
werden. Der Grundsatz „Rebuild" ist nach dem Architektur-Freeze (Runde 3) nur durch einen neuen ADR
änderbar. Überprüfen, wenn die Pilotfamilien in Runde 6 mehr Aufwand pro Tool zeigen als die
Evolution (Messung: Zeit je migriertem Tool).

## Annahmen

A-01 (UI-Spec ist GUI-Spec), A-08 (IDs stabil), A-09 (Prototyp ist Wegwerfcode). Siehe [`offene-fragen.md`](../offene-fragen.md).

## Nachtrag Runde 4.5 (P5)

Der Voll-Review belegt: 70 % sind automatisierbar (Symboltabellen, Familien, Logik, Tests), 30 %
Handarbeit. Deshalb: **Standard-Views neu**, **CustomBody-Widgets umziehen**, **Shared-Code vorher
extrahieren** (214 Wurzeln, 157 Ziele; ARC-027/CHK-034). „Umzug der Widgets“ im alten Wortlaut gilt
nur für CustomBody.
