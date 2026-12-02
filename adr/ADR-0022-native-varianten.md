# ADR-0022: Build-Varianten mit nativen Ressourcen

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag   Klasse: C   Datum: 2026-12-01
Betrifft: P1, P3
Ersetzt teilweise: ADR-0010

## Entscheidung

Die drei Varianten werden **nativ** konfiguriert, nicht nur per `--dart-define`:

- **Android:** `productFlavors` `normal`, `gold`, `nightly` mit eigener `applicationId`
  (`de.sman42.gc_wizard`, `…_gold`, `…_nightly`), `resValue` für `app_name`, `manifestPlaceholders`
  und je Flavor `src/<flavor>/res/mipmap-*` für das Launcher-Icon.
- **iOS:** drei Build-Konfigurationen/Schemes mit eigenen Bundle-IDs, Display-Namen und
  `AppIcon`-Sets; `CFBundleName`/`CFBundleDisplayName` je Konfiguration.
- **`appFlavor`** (Flutter) ist die Quelle für den Kanal; `--dart-define` liefert nur nicht-native
  Werte (`CHANNEL`, `BASE_URL`). Kein doppeltes `CHANNEL`.
- **Web:** ein Build, aber ein **Speicher-Präfix je Kanal** (`normal`, `gold`, `nightly`), damit
  Varianten auf derselben Origin getrennt bleiben; Name/Logo über `--dart-define`/Manifest.
- **Signierung:** je Variante eigene Signatur (Keys außerhalb des Repos, nie gelesen/zitiert).

## Kontext

Der bisherige Entwurf wollte App-ID, Name und Logo über `--dart-define` setzen. Das ist technisch
falsch: Launcher-Icon, App-Name und Bundle-ID sind native Ressourcen. Im Bestand zeigt
`flutter_icons.image_path` auf das Nightly-Logo, die `applicationId` ist fest, iOS hat einen Namen.

## Optionen

| Option | Deckt IDs ab | Wartbarkeit | Abhängigkeiten | Migration | Web/Performance |
|---|---|---|---|---|---|
| 1. Nur `--dart-define` (bisher) | P1 nein | einfach, aber falsch | – | – | – |
| 2. **Native Flavors + `appFlavor`** | P1 | einmalige Konfiguration | – | – | – |
| 3. Drei getrennte Apps/Repos | P1 | hohe Pflege | – | hoch | – |

## Begründung

Nur native Ressourcen liefern Icon/Name/ID ohne Codeänderung. `appFlavor` ist die offizielle
Flutter-Quelle und verhindert zwei Kanalvariablen. Option 3 ist für ein Hobby-Team zu teuer.

## Konsequenzen und Risiken

- **Drei Signaturpfade**; Keys bleiben außerhalb des Repos (AGENTS 2.2).
- **Store-Einträge**: Gold bleibt eigene App; Nightly wird nicht veröffentlicht (A-05/B-05).
- **Web**: ein Origin, drei Speicherpräfixe; ein Link kann nicht automatisch die Variante wählen.
- **Tests**: Build-Konfigurationstest prüft IDs, Namen, Icons und `appFlavor`; Gerätetest in Runde 6.
- **`assetlinks.json`** muss alle drei IDs (bzw. die veröffentlichten) führen (P3).

## Umkehrbarkeit / Überprüfen, wenn

Hoch: Flavors sind Konfiguration; ein Zurück auf eine ID ist möglich, kostet aber Store-/Update-Pfade.
Überprüfen, wenn Nightly doch in einen Store soll oder wenn Web-Varianten getrennte Origins brauchen.

## Annahmen

Q-03 (drei IDs), A-05 (kein Betrieb), B-05 (Update-Kanäle zurückgestellt). Review M9.
