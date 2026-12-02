# S-2 · Flutter-Assets aus einem reinen Dart-Paket

Status: ausgeführt (2026-12-01) · Ergebnis: **bestanden**

Der Test wurde im S-1-Workspace aufgebaut (gleiche Paketstruktur), damit App, Kern und Bundle
zusammen geprüft werden.

## Frage

Werden Assets, die in einem reinen Dart-Paket (`gcw_core`) deklariert sind, in der App gefunden und
in das Bundle (Android/Web) übernommen?

## Aufbau

`gcw_core/assets/hello.txt` mit `flutter: assets: - assets/hello.txt` in der Kern-`pubspec.yaml`.
Die App lädt `packages/gcw_core/assets/hello.txt`.

## Ergebnis

- `flutter test`: Test lädt den String erfolgreich (`All tests passed`).
- `flutter build bundle`: `build/flutter_assets/packages/gcw_core/assets/hello.txt` vorhanden (14 B).
- `flutter build web`: `build/web/assets/packages/gcw_core/assets/hello.txt` vorhanden (14 B).
- Der Web-Build meldet zusätzlich „Wasm dry run succeeded“.

## Entscheidung

ADR-0003/0021 (Assets im Tool-Ordner des Kerns, Zugriff über `AssetSource`) bleiben. Der Zugriffspfad
lautet `packages/gcw_core/...`; die App kapselt ihn im `RootBundleAssetSource`.
