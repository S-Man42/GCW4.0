# Spike S-8 – Build-Varianten (Flavors)

Hinweis: KI-unterstützter Entwurf, nicht reviewt

**Frage:** Lassen sich `normal`, `gold`, `nightly` allein per Konfiguration und Ressourcen
unterscheiden – App-ID, Name, Icon –, ohne Quellcode zu ändern? (P1, ADR-0022/0005)

**Code:** Flutter-Projekt (Android), `productFlavors` in `android/app/build.gradle.kts` mit
`flavorDimensions`, `resValue("string", "app_name", …)` und `applicationId`/`applicationIdSuffix`;
`AndroidManifest.xml` nutzt `@string/app_name`; je Flavor ein eigenes `mipmap-*/ic_launcher.png`.
Gebaut wurden drei Debug-APKs (`--flavor normal|gold|nightly`), geprüft mit `aapt2 dump badging` und
per SHA-256 der Icon-Ressourcen im APK.

**Ergebnis (2026-12-01, Flutter 3.50.0, AGP mit `buildFeatures.resValues = true`):**

```
normal  → org.gcwizard.s8_flavors           label 'GC Wizard'          (Icon: main)
gold    → org.gcwizard.gold                 label 'GC Wizard Gold'     (Icon: gold)
nightly → org.gcwizard.s8_flavors.nightly   label 'GC Wizard Nightly'  (Icon: nightly)
Bauzeit je Variante (warm): 37–39 s
```

**Ergebnis in 3 Zeilen:** Alle drei Varianten bauen mit **identischem Code**; App-ID und Name kommen
ausschließlich aus der Flavor-Konfiguration. Das Icon wird über gleichnamige Ressourcen je Flavor
überschrieben – **für jede Dichte**, sonst bleibt die Hauptvariante sichtbar (im Test war nur
`xxxhdpi` ersetzt und unterschied sich als einzige). `resValues` muss in AGP 8+ explizit aktiviert sein.

**Entscheidung:** ADR-0022 bestätigt (native Flavors, keine Code-/Bildänderung, `appFlavor` als
Kanalquelle). BUILD-003 bleibt unverändert; als Umsetzungshinweis kommt „Icon-Override in **allen**
Dichten“ und „`buildFeatures.resValues = true`“ in die Build-Dokumentation.

**Grenze:** Nur Android geprüft. iOS (`--flavor` mit Schemes/`Info.plist`) und `appFlavor` zur Laufzeit
sind **unverifiziert**; iOS bleibt laut ADR-0023 manuell.
