# Spike S-7 – Web-Speicher für Tabs und Verlauf

Hinweis: KI-unterstützter Entwurf, nicht reviewt

**Frage:** Reicht `localStorage` (Web-Adapter von `SharedPreferencesWithCache`) für 20 offene Tabs à
16 KiB und 1.000 Verlaufseinträge, und wo liegt die Quota? (U2, U3, U4, ADR-0004)

**Code:** Dart-Test, der **in Chrome** über `dart:js_interop` direkt `localStorage` anspricht
(`dart test -p chrome`), keine Flutter-Abhängigkeit. Gemessen: Schreiben/Lesen von 20 Tab-Records
(JSON, ~12 KiB je), 1.000 Verlaufsschlüssel (~103 B je), Gesamtzahl der Schlüssel und das Verhalten
beim Füllen bis zur Quota.

**Ergebnis (2026-12-01, Chrome, Dart 3.14.0):**

```
write 20 tabs (12 KiB je):        1.400 µs
write 1000 history keys (103 B): 10.700 µs
read 20 tabs:                     1.900 µs
read 1000 history keys:           1.100 µs
keys: 1020, payload: 335 KiB
quota nach 4768 KiB: JSObject (QuotaExceededError)
```

**Ergebnis in 3 Zeilen:** 20 Tabs + 1.000 Verlaufseinträge (335 KiB) schreiben in **14 ms** und lesen in
**3 ms**; das ist weit unter dem 200-ms-Ziel. Die Quota liegt bei **~4,7 MB**, gemessen am Schreiben
16-KiB-Blöcke. Ein Record je Schlüssel ist damit tragfähig, solange der Verlauf begrenzt wird.

**Entscheidung:** ADR-0004 bestätigt (`KeyValueStore`, ein Schlüssel je Record, kein Sammel-JSON). Als
Konsequenz wird der **Verlauf gedeckelt** (Richtwert: 1.000 Einträge bzw. 512 KiB, älteste zuerst
entfernen); die Deckelung kommt als Spec-Regel in `03-zustand.md`.

**Grenze:** Gemessen wurde `localStorage` direkt, nicht der `shared_preferences`-Adapter (Aufschlag
durch Präfix/JSON ist klein). Safari-Quota (5 MB, teils 10 MB) ist **unverifiziert**.
