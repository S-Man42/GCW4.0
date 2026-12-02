# Spike S-9 – Smoke-Laufzeit je Tool

Hinweis: KI-unterstützter Entwurf, nicht reviewt

**Frage:** Bleibt ein parametrisierter UI-Smoke-Test (Tool pumpen, ein Feld tippen, Aktion auslösen,
Ergebnis prüfen) unter 1 s je Tool, sodass die Matrix aus ADR-0009/`08-tests.md` finanzierbar bleibt?
(Q2, ADR-0009)

**Code:** `flutter test` (VM) mit 50 Dummy-Tools, jedes mit AppBar, fünf Textfeldern, Aktion und
Ergebnis. Je Tool: `pumpWidget`, `enterText`, `tap`, `pump`, Erwartung prüfen, Widget wieder abräumen.
Gemessen wird die Gesamtzeit / 50.

**Ergebnis (2026-12-01, Flutter 3.50.0, Windows-VM):**

```
total: 6124ms, je Tool: 122.5ms
```

**Ergebnis in 3 Zeilen:** Ein Tool-Smoke kostet **122 ms** in der VM; 50 Tools laufen in 6,1 s. Hochgerechnet
auf 1.056 Tools sind das **~2,2 min pro Konfiguration**. Vier Konfigurationen (Hell/Dunkel × zwei Breiten)
wären ~9 min – zu lang für jeden PR, unkritisch für den Nachtlauf.

**Entscheidung:** ADR-0009 bestätigt: **PR** läuft eine Konfiguration (360 × 640, hell, Textskala 1.0),
**Nacht** die volle Matrix. Die Schwelle von 1 s ist eingehalten; kein neuer ADR. Die genaue Aufteilung
steht in `08-tests.md`/`14-build-pipeline.md`.

**Grenze:** VM-Zeit, kein Gerät; Goldens und Bilder sind nicht enthalten. Reale Tools mit Karte oder
Painter sind teurer – die 122 ms sind eine Untergrenze.
