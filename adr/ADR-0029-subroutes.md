# ADR-0029: Subroutes als View-Varianten

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag   Klasse: C   Datum: 2026-12-01
Betrifft: P3, U1, T1
Ersetzt teilweise: ADR-0005, ADR-0006

## Entscheidung

Eine Unterseite (`subRoute`) ist **keine eigene ToolDefinition**. Sie ist eine View-Variante des
Elterntools:

```dart
final class ToolSubRoute {
  final String segment;      // /tool/<id>/<segment>
  final String titleKey;
  final ToolBody<M> body;    // View-Deskriptor, gleiches Modell
}
```

Das Elterntool listet `subRoutes`. Der Router öffnet `/tool/<id>/<segment>` mit demselben Modell und
`run`; nur der Body wechselt. Der Server nutzt für alle Subroutes das Schema/`run` des Elterntools
(`POST /tools/<id>`); Subroutes sind kein eigener Server-Endpunkt.

## Kontext

Die UI-Spec verlangt Unterseiten (TL-67: Formelrechner, Zufallslisten, Periodensystem, Multitool-
Konfiguration). NAV-002 schloss sie aus. Eine eigene Definition je Unterseite würde Registry,
Schema, Server und Tests vervielfachen; die meisten Unterseiten teilen Eingaben und Berechnung.

## Optionen

| Option | Deckt IDs ab | Wartbarkeit | Abhängigkeiten | Migration | Web/Performance |
|---|---|---|---|---|---|
| 1. Eigene ToolDefinition je Subroute | P3, T1 | viele Einträge/Schemata | – | hoch | – |
| 2. **View/Route am Elterntool** | P3, U1 | ein Modell, ein Schema | – | gering | – |
| 3. Keine Subroutes | P3 nein | – | – | – | – |

## Begründung

Option 2 erfüllt die sichtbare Anforderung mit minimalem Vertrag: Eine Unterseite ist ein anderer
Ausschnitt desselben Tools. Der Server bleibt eindeutig (ein Schema je Tool). Wenn eine Unterseite
später eigene Eingaben braucht, wird sie ein eigenes Tool (neuer ADR), nicht eine versteckte Definition.

## Konsequenzen und Risiken

- **Modell:** Das Elternmodell muss die Felder aller Subroutes tragen; zu viele Varianten werden
  unübersichtlich.
- **Router:** `/tool/<id>/<segment>` setzt den Body; der Tab-/Link-Zustand bleibt beim Elterntool.
- **Server:** Subroutes teilen das Schema; keine separaten Endpunkte. Das ist bewusst.
- **Tests:** Smoke-Test öffnet jede Subroute und prüft Titel/Body.
- **UI-Spec:** TL-67 bleibt sichtbar erfüllt; `subRoutes` ist die einzige Erweiterung.

## Umkehrbarkeit / Überprüfen, wenn

Hoch: Subroutes sind Daten am Elterntool. Überprüfen, wenn eine Unterseite eigene Felder/Server-Schema
braucht (dann eigenes Tool, neuer ADR).

## Annahmen

TL-67, Q-11 entschieden (ADR-0033, drei Pakete + Body-Varianten). Review M4.
