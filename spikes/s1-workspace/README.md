# S-1 · Workspace App + Kern + Server

Status: ausgeführt (2026-12-01) · Ergebnis: **bestanden mit Einschränkung**

## Frage

Lässt sich ein Pub-Workspace aus Flutter-App, reinem Dart-Kern und Dart-Server bauen, sodass der
Server ohne Flutter-Abhängigkeit kompiliert und läuft?

## Aufbau

Drei Pakete unter `packages/`: `gcw_core` (rein), `gcw_app` (Flutter), `gcw_server` (rein, hängt nur
von `gcw_core` ab). Root-`pubspec.yaml` mit `workspace:`.

## Ergebnis

- `flutter pub get` im Workspace: erfolgreich.
- `dart compile exe packages/gcw_server/bin/server.dart`: erfolgreich.
- Ausführen der EXE: `server-ok: core-ok`.
- `dart pub get` mit dem Dart aus dem Flutter-SDK: erfolgreich.

## Einschränkung

Auf der Maschine ist **kein eigenständiges Dart-SDK** installiert (`dart` liegt unter
`C:\workspace\flutter\bin`). Damit ist nicht bewiesen, dass der Workspace mit einem Dart-SDK **ohne**
Flutter installiert/aufgelöst werden kann. Bewiesen ist: Der vom Server erreichbare Bibliotheksgraph
ist flutterfrei (sonst würde `dart compile exe` an `dart:ui` scheitern).

## Entscheidung

ADR-0002/0010 bleiben; die Paketgrenze trägt. Für die volle P2-Garantie muss der Server-Build in CI
mit einem eigenständigen Dart-SDK laufen (S-1b, offen). Kein Architekturwechsel nötig.
