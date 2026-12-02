# ADR-0011: Abhängigkeitspolicy und Ist-Bewertung

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag   Klasse: C   Datum: 2026-12-01
Teilweise ersetzt durch ADR-0027: Versionsangaben werden exakt gepinnt, die Lockdatei ist eingecheckt.
Betrifft: Q4

## Entscheidung

**Policy:**
1. Bordmittel zuerst (SDK, dart.dev, flutter.dev, Google). Alles andere nur mit Wrapper.
2. **Exakte Versionen** (kein `^`, kein `any`); `pubspec.lock` wird eingecheckt.
3. Git-Abhängigkeiten mit festem Commit oder vendored; kein beweglicher Branch.
4. Ein Paket in genau einer Version; keine Doppel-Einbindungen.
5. Lizenz muss mit **GPLv3** (Projektlizenz) vereinbar sein; Prüfung je Paket.
6. Neue Abhängigkeit nur über die Checkliste (Maintainer, Pflege, Lizenz, transitive Last,
   Plattformen, Ersetzbarkeit) und Eintrag in der Paketliste.
7. Klassen: **a** = Plugin/Plattformzugriff (nur `platform/`, `ui_kit`), **b** = reines Dart
   (auch `gcw_core`). Ein Architekturtest prüft die Listen gegen `pubspec.lock`.

**Ist-Bewertung (Stichprobe, pub.dev-API 2026-12-01):**

| Paket | Version | Publisher | Lizenz | Pflege | Nutzung | Risiko | Maßnahme |
|---|---|---|---|---|---|---|---|
| `material_ui` | 1.11.0 (aktuell 1.12.0) | flutter.dev | BSD-3 | 160/160, 322 Likes, 2026-11-30 | 696 Dateien | niedrig | exakt pinnen, **ein** Importpunkt im `ui_kit` |
| `cupertino_ui` | 1.0.2 | transitiv (Publisher ungeprüft) | BSD-3 | wie oben | 2 Dateien | niedrig | mit `material_ui` pinnen |
| `flutter_midi_engine` | 0.3.0 | brewnbeer.com | MIT | 150/160, 6 Likes, 2026-11-21 | 1 Datei | mittel | Audio-Adapter + Capability `midi` |
| `r_scan` | 0.1.6+1 (Fork: masewo) | rhyme95.cn | BSD-3 | 70/160, `has:error`, **letztes Release 2021** | 1 Datei | **hoch** | Wrapper; Fork auf Commit pinnen; Ersatz prüfen |
| `unrar_file` | 1.1.0 (Fork: Makarov96) | ohne Publisher | Apache-2.0 | 130/160, **letztes Release 2021** | 1 Datei | **hoch** | Wrapper; Fork vendoren oder Ersatz prüfen |
| `flutter_map` | 8.3.2 | Community-Team (ungeprüft) | BSD-3 | aktiv | 1 Datei | mittel | Karten-Adapter (ADR-0013) |
| `code_text_field` | Git (GCWizard-Fork) | eigener Fork | prüfen | eigener Code | 5 Dateien | mittel | Commit pinnen; Editor-Wrapper |
| `flutter_dtmf` | Git (GCWizard-Fork) | eigener Fork | prüfen | eigener Code | 1 Datei | mittel | Audio-Adapter |
| `latlong2` | 0.10.1 | Community (ungeprüft) | BSD-3 | aktiv | 109 Dateien | niedrig | Werttypen im Kern, kein Wrapper nötig |
| `image` / `archive` | 4.13.1 / 4.7.1 | Community | MIT/Apache | aktiv | 20 / 5 | niedrig | reine Dart-Nutzung im Kern |
| `pointycastle` / `encrypt` | 3.9.1 / 5.0.3 | Community | MIT/BSD | aktiv | 1 / 1 | mittel | Krypto-Wrapper |
| `math_expressions` | 3.2.0 | Community (ungeprüft) | MIT | prüfen | 5 Dateien | mittel | im Formelrechner kapseln (ADR-0016) |
| `photo_view`, `touchable`, `auto_size_text`, `code_text_field`, `scrollable_positioned_list` | diverse | Community | MIT/BSD | gemischt | UI-Kit | mittel | nur `ui_kit`-Wrapper, nie Tool-Import |
| `provider`, `prefs`, `universal_html` | 6.x / 4.2 / 2.3 | Community | MIT/BSD | – | 7 / 40 / 1 | – | **entfällt** (D2) |
| `shelf` | 1.4.3 | Dart-Team | BSD-3 | aktiv | 0 in `lib` | – | nur `gcw_server` |
| `cached_network_image`, `http_parser` | – | – | – | – | **0** | – | **entfällt** (unbenutzt) |

Vollständige Liste: `pubspec.yaml` (57 + 7). Die Tabelle ist eine Risiko-Stichprobe, keine
Lizenzprüfung aller Pakete.

## Kontext

Der Bestand hat 4 Git-Forks, zwei `any`-Constraints (`material_ui`, `cupertino_ui`), ein ignoriertes
`pubspec.lock`, `shelf` in der App und 0-Import-Pakete. Q4 verlangt Vertrauenskriterien,
Wrapper-Pflicht für kleine Libs, Extraktionsprüfung und keine Doppelversionen.

## Optionen

| Option | Deckt IDs ab | Wartbarkeit | Abhängigkeiten | Migration | Web/Performance |
|---|---|---|---|---|---|
| 1. Status quo | Q4 nein | unbemerktes Risiko | `any`, Forks | keine | unverändert |
| 2. **Policy + Wrapper + Pins + Audit** | Q4 | kontrolliert | eine Version je Paket | Wrapper-Arbeit | gut |
| 3. Radikale Reduktion sofort | Q4 teilweise | klein, aber Funktionsverlust | wenige | hoch | gut |

## Begründung

Option 1 ist der heutige Zustand: `material_ui: any` kann jederzeit brechen, `r_scan`/`unrar_file`
sind seit 2021 ohne Release, und ein Architekturtest kann ohne Klassifikation nichts prüfen. Option 3
würde Funktionen streichen, bevor die Migration sie bewertet hat. Option 2 schafft Prüfbarkeit und
lässt Ersatz offen.

## Konsequenzen und Risiken

- **`material_ui`** ist flutter.dev und Wasm-ready, wird aber häufig veröffentlicht; exakter Pin und
  ein einziger Importpunkt (`ui_kit`-Barrel) halten den Tausch billig.
- **`r_scan`/`unrar_file`**: hohes Ausfallrisiko. Wrapper erlauben einen Wechsel; Vendoring des Forks
  ist der Rückfall. Ob die Funktionen (QR aus Bild, RAR) bleiben, ist eine Produktentscheidung, keine
  Architekturfrage.
- **Git-Forks**: eigener Code ist unkritisch, aber Commit pinnen und Lizenz prüfen.
- **Lizenzen**: BSD-3/MIT/Apache-2.0 sind mit GPLv3 vereinbar; die übrigen Pakete werden vor
  Aufnahme geprüft (Tabelle ergänzen).
- **Audit-Test**: liest `pubspec.lock`, prüft Klassenlisten, verbietet `^`/`any` und doppelte
  Versionen; schlägt bei Abweichung fehl.

## Umkehrbarkeit / Überprüfen, wenn

Hoch pro Paket: Wrapper sind die Wechselstelle. Überprüfen, wenn `material_ui` eine breaking change
innerhalb einer Woche liefert, wenn `r_scan`/`unrar_file` nicht mehr bauen oder wenn ein Paket keine
Wasm-Unterstützung hat.

## Annahmen

A-10 (`material_ui` bleibt), A-05 (kein Betrieb/Auth). Q4 ist die Anforderung; die Zahlen stammen aus
der pub.dev-API (2026-12-01) und eigenen Importzählungen.

## Nachtrag Runde 4.4 (Voll-Review)

Caret + versioniertes Lock + `--enforce-lockfile` ersetzen die exakten Pins (ADR-0027); Git-Forks
bekommen einen Commit, die Lizenzliste wird aus dem Lock erzeugt.
