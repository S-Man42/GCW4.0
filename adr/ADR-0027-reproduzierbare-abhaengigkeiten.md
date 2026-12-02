# ADR-0027: Reproduzierbare Abhängigkeiten

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag   Klasse: C   Datum: 2026-12-01
Betrifft: Q4, P1, P2
Ersetzt teilweise: ADR-0011

## Entscheidung

- **Lockfile ist die Wahrheit:** `pubspec.lock` wird versioniert; CI und lokal laufen mit
  `dart pub get --enforce-lockfile`.
- **Constraints:** reguläre Abhängigkeiten mit Caret (`^x.y.z`); **exakte Pins** nur für
  `material_ui` (Wochenrelease) und Git-Abhängigkeiten.
- **Git:** jede Git-Abhängigkeit mit festem `ref` (Commit) oder vendored.
- **Lizenzliste** wird aus `pubspec.lock` erzeugt (Name, Version, Quelle, Lizenz), nicht als
  Stichprobe gepflegt.
- **Kein `any`**, eine Version je Paket; Abweichungen brauchen `// EXCEPTION`.
- **Audit:** CI prüft Lock-Konsistenz, Klassenlisten, doppelte Versionen und die Lizenzliste.

## Kontext

Der Review belegt: Das lokale `pubspec.lock` passt nicht zur `pubspec.yaml` (`code_text_field` als
hosted 1.1.0 statt Git, `material_ui` als transitiv statt direkt, `unrar_file` 1.0.0 vs. 1.1.0), vier
Git-Forks haben keinen `ref`, `material_ui: any`. Q4 war deshalb zu optimistisch.

## Optionen

| Option | Deckt IDs ab | Wartbarkeit | Abhängigkeiten | Migration | Web/Performance |
|---|---|---|---|---|---|
| 1. Exakte Pins + Lock (bisher) | Q4 teilweise | doppelte Pflege | – | – | – |
| 2. **Caret + Lock + enforce** | Q4 | eine Wahrheit, reproduzierbar | – | Lock neu erzeugen | – |
| 3. Nur Lock, keine Constraints | Q4 teilweise | unklar bei Update | – | – | – |

## Begründung

Option 2 ist der Dart-Standard: Constraints beschreiben die Absicht, das Lockfile den Stand. Exakte
Pins an allen Stellen erzeugen doppelte Pflege und verhindern Sicherheitsupdates. `--enforce-lockfile`
macht CI reproduzierbar.

## Konsequenzen und Risiken

- **Lock neu erzeugen** und einchecken; Git-Refs nachtragen; `material_ui` exakt pinnen.
- **CI** bricht bei Lock-Drift; Updates laufen bewusst über `pub upgrade` + Commit.
- **Lizenzliste** wird generiert; GPLv3-Kompatibilität bleibt Prüfpflicht.
- **Vier Forks:** Commit pinnen oder vendoren; `r_scan`/`unrar_file` bleiben Risiko (A-16).
- **`js 0.7.2`** transitiv: Verursacher im Prototyp/CI ermitteln; Wasm-Fallback bleibt.

## Umkehrbarkeit / Überprüfen, wenn

Hoch: Lockfile und Constraints sind Konfiguration. Überprüfen, wenn `--enforce-lockfile` bei
Flutter-Updates zu oft bricht oder ein Paket keine Caret-Version verträgt.

## Annahmen

Q4, A-16, Review M8/m10.
