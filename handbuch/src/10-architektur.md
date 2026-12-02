# 10 · Architektur: Pakete, Schichten, Abhängigkeitsregel
Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Entwurf (Neubau nach Review R4) · Datum: 2026-12-02 · Betrifft: P2, Q3, Q4, T1, T2, U1
Verbindlich: [`spec/01-architektur.md`](../../spec/01-architektur.md) (ARC-001 bis ARC-031), [`spec/18-architekturqualitaet.md`](../../spec/18-architekturqualitaet.md) (ARCH-001 bis ARCH-016), [ADR-0002](../../adr/ADR-0002-schichten-pakete.md), [ADR-0021](../../adr/ADR-0021-kern-infrastruktur.md), [ADR-0042](../../adr/ADR-0042-feldmodell-tool-arten.md)

Dieses Kapitel erklärt, aus welchen Paketen GC Wizard 4.0 besteht, welches Paket welche Aufgabe hat und
warum ein Paket das andere nie importieren darf. Danach kannst du erklären, was die Abhängigkeitsregel ist
und wie sie geprüft wird. Du erkennst außerdem, ob eine neue Datei im richtigen Paket liegt und wo
Plattform-Code (Speicher, Assets, Geheimnisse) hingehört. Und du weißt, an welcher einen Stelle die
Teile zusammengesteckt werden. Wenn dir Wörter wie `interface`, `sealed` oder `Future` noch nichts sagen,
lies zuerst die [Dart- und Flutter-Referenz](96-dart-flutter-referenz.md).

## 1. Die Idee in drei Sätzen

GC Wizard besteht aus **einem Kern ohne Flutter** und **zwei Auslieferungen**, die ihn benutzen: der
Flutter-App (Android, iOS, Web) und einem GUI-losen REST-Server. Ein Tool ist ein Ordner im Kern. Der
Kern beschreibt Eingaben als Daten und rechnet, die App zeichnet daraus Widgets, der Server macht daraus
JSON.

Der Grund für diese Aufteilung ist die Anforderung [P2](../../anforderungen.md): Dieselbe Logik muss ohne
Oberfläche per REST laufen. Das geht nur, wenn die Logik von Anfang an nichts über Widgets weiß. Eine
zweite Folge ist [Q3](../../anforderungen.md): Logiktests laufen mit `dart test` in Millisekunden, ohne
Widget-Baum und ohne Emulator.

> **Begriffe.** *Paket* ist ein Dart-Projekt mit eigener `pubspec.yaml`. *Import* heißt, dass eine Datei
> Namen aus einer anderen benutzt. *Abhängigkeit* heißt, dass ein Paket oder eine Datei ohne das andere
> nicht übersetzt werden kann.

## 2. Drei Pakete in einem Workspace

Der Prototyp ist ein **Pub-Workspace**: ein Wurzel-Projekt, das mehrere Pakete bündelt, die gemeinsam
aufgelöst werden. So liegt nur eine `pubspec.lock` im Wurzelordner und alle Pakete nutzen dieselben
Versionen von Fremdbibliotheken ([ARC-001](../../spec/01-architektur.md)). Die Wurzel
[`pubspec.yaml`](../../prototype/pubspec.yaml) enthält nur die Liste der Pakete:

```yaml
# prototype/pubspec.yaml
name: gcw_prototype_workspace
publish_to: none
environment:
  sdk: ^3.14.0
workspace:
  - packages/gcw_core
  - packages/gcw_app
  - packages/gcw_server
```

```mermaid
%% caption: Die drei Pakete des Workspaces. Pfeile bedeuten „importiert“. Der Kern kennt weder App noch Server.
flowchart TB
  subgraph WS["Pub-Workspace prototype"]
    APP["gcw_app: Flutter-App, Rahmen, Renderer, Adapter"]
    SRV["gcw_server: REST, JSON, Jobs, nur dart:io"]
    CORE["gcw_core: reines Dart, Tools, Verträge, Ports"]
  end
  FL["Flutter, material_ui, shared_preferences"]
  APP --> CORE
  SRV --> CORE
  APP --> FL
```

| Paket | Aufgabe | Abhängigkeiten laut `pubspec.yaml` |
|---|---|---|
| [`gcw_core`](../../prototype/packages/gcw_core/pubspec.yaml) | Tool-Ordner, Verträge (`ToolDefinition`, `Tool<M>`, `ToolEntry`), Feldmodell, Fehlertypen, Ports, Generator | **keine** (nur `test` zum Entwickeln) |
| [`gcw_app`](../../prototype/packages/gcw_app/pubspec.yaml) | Rahmen, Tool-Seite, Feld-Renderer, Tabs, Verlauf, Adapter für Plattform | `flutter`, `gcw_core`, `shared_preferences`, `material_ui` |
| [`gcw_server`](../../prototype/packages/gcw_server/pubspec.yaml) | HTTP-Einstieg, Abbildung auf JSON und Statuscodes, Jobs, OpenAPI | nur `gcw_core` |

Dass `gcw_core` **gar keine** Laufzeit-Abhängigkeit hat, ist kein Zufall, sondern die stärkste
Absicherung der Regel: Selbst wenn jemand im Kern `import 'package:flutter/widgets.dart';` schreibt, findet
der Compiler das Paket nicht. Ein Architekturtest meldet es zusätzlich mit lesbarer Fehlermeldung
(Abschnitt 8).

> **Abweichung zum Zielbild.** Die Spezifikation nennt in [ARC-003](../../spec/01-architektur.md) auch
> `ui_kit` und `platform` als Importrichtungen. Der Prototyp hat diese beiden Ordner nicht als eigene
> Pakete. Der Rahmen und die Adapter liegen direkt in `gcw_app/lib/src/`. Die Richtung bleibt gleich:
> alles zeigt auf den Kern.

## 3. Clean Architecture auf die Pakete abgebildet

*Clean Architecture* ist ein Ordnungsprinzip: Man denkt sich Schichten wie Ringe. Innen liegt, was sich
selten ändert (fachliche Regeln). Außen liegt, was sich oft ändert (Oberfläche, Datenbank, Plugins).
Abhängigkeiten zeigen nur von außen nach innen. Im Projekt ist das der Leitsatz aus AGENTS 5.8, kein
Dogma. Abweichungen sind erlaubt, wenn sie begründet sind (Kapitel [16](16-architektur-qualitaet.md)).

| Ring (Clean Architecture) | Was liegt dort im Projekt | Paket und Ort |
|---|---|---|
| **Entitäten / Domäne** | Modelle und Fachfunktionen der Tools, `Result`, `AppException`, `FieldSpec` | `gcw_core/lib/tools/**`, `src/result.dart`, `src/fields.dart` |
| **Anwendungsfälle** | „Werte prüfen, Modell bauen, Tool ausführen“ als `ToolEntry.runValues`, Job-Ereignisse | `gcw_core/lib/src/tool.dart`, `src/job.dart` |
| **Ports** | schmale Schnittstellen zur Außenwelt: `KeyValueStore`, `AssetSource`, `SecretStore` | `gcw_core/lib/src/key_value_store.dart`, `assets.dart`, `secrets.dart` |
| **Adapter / Darstellung** | Widgets, Renderer, `ToolForm`, JSON-Abbildung, HTTP-Routen | `gcw_app/lib/src/**`, `gcw_server/lib/**` |
| **Frameworks** | Flutter, `material_ui`, `shared_preferences`, `dart:io` | Fremdcode, nur in den Adaptern |

Domäne und Anwendungsfälle liegen im selben Paket. Der Prototyp trennt sie nicht in zwei Pakete, weil ein
Anwendungsfall hier nur eine kurze Methode (`runValues`) ist. Eine eigene Schicht wäre Zeremonie, die ein
neues Tool nicht billiger macht ([ADR-0002](../../adr/ADR-0002-schichten-pakete.md), Option 3).

```mermaid
%% caption: Abhängigkeitsrichtung der Ringe. Jeder Pfeil zeigt nach innen, nie nach außen.
flowchart TB
  FW["Frameworks: Flutter, Plugins, dart:io"]
  AD["Adapter: gcw_app/src, gcw_server"]
  PORT["Ports: KeyValueStore, AssetSource, SecretStore"]
  UC["Anwendungsfall: ToolEntry.runValues"]
  DOM["Domäne: Tools, Felder, Result"]
  FW --> AD
  AD --> PORT
  AD --> UC
  UC --> DOM
  PORT --> DOM
```

Die Pfeile lesen sich als „kennt“: Der Adapter kennt den Port und den Anwendungsfall. Die Domäne kennt
nichts von beidem. Wichtig ist die zweite Hälfte des Prinzips: Ein Port ist eine Schnittstelle, die der
**Kern** vorgibt und die ein **Adapter** außen umsetzt. Der Kern sagt „ich brauche etwas, das Strings
speichert“, nicht „ich brauche SharedPreferences“.

## 4. Die Abhängigkeitsregel

Die Regel besteht aus wenigen Sätzen und ist in der Spezifikation mehrfach festgehalten:

- `gcw_app` und `gcw_server` dürfen `gcw_core` importieren, **nie umgekehrt**
  ([ARC-003](../../spec/01-architektur.md), [ARC-004](../../spec/01-architektur.md),
  [ARCH-001](../../spec/18-architekturqualitaet.md)).
- Der Server importiert weder App noch Flutter ([ARCH-003](../../spec/18-architekturqualitaet.md)).
- Ein Tool importiert kein anderes Tool. Gemeinsamer Code liegt in `<kategorie>/_common/`
  ([ARC-008](../../spec/01-architektur.md), [ARC-027](../../spec/01-architektur.md)).
- Der Kern lädt Assets nur über `AssetSource` ([ARC-025](../../spec/01-architektur.md)).

Ein Beispiel für „Tool importiert Tool“ zeigt der Prototyp absichtlich nicht. Er zeigt den erlaubten Weg:
ROT-13 wird vom Einzeltool und vom Multitool gebraucht, deshalb liegt die Funktion `rotate13` in
[`crypto/_common/rot13.dart`](../../prototype/packages/gcw_core/lib/tools/crypto/_common/rot13.dart):

```dart
// packages/gcw_core/lib/tools/crypto/rotation_rot13/codec.dart
import '../../../src/job.dart';
import '../../../src/result.dart';
import '../_common/rot13.dart';
import 'model.dart';

Result<ToolOutput> encodeRot13(Rot13Model model) =>
    Ok(TextOutput(rotate13(model.input)));
```

```dart
// FALSCH: ein Tool greift in den Ordner eines anderen Tools
import '../../crypto/rotation_rot13/codec.dart';   // verletzt ARC-008

// RICHTIG: gemeinsamer Code liegt in _common
import '../_common/rot13.dart';
```

> **Warum das wichtig ist.** Hängen Tools voneinander ab, kann man keines mehr allein verschieben, testen
> oder löschen. „Neues Tool = ein Ordner“ ([T1](../../anforderungen.md)) gilt nur, solange Ordner
> unabhängig sind.

## 5. Warum der Kern flutterfrei ist (P2)

Flutterfrei heißt: Im Kern steht kein `package:flutter/...`, kein `dart:ui` und kein `dart:io`
([ARC-002](../../spec/01-architektur.md)). Drei Gründe, vom wichtigsten zum praktischsten:

1. **Server (P2).** Ein Dart-Programm ohne Flutter-SDK kann nur Pakete laden, die selbst kein Flutter
   brauchen. `gcw_server` hat deshalb nur `gcw_core` als Abhängigkeit. Jedes Tool, das im Kern läuft,
   läuft damit ohne Zusatzaufwand per REST.
2. **Web.** `dart:io` gibt es im Browser nicht. Würde ein Tool es importieren, ließe sich die App nicht für
   Web bauen. Dateizugriffe laufen deshalb über Ports (`AssetSource`), die jede Plattform anders umsetzt.
3. **Tests.** Reine Dart-Tests starten ohne Flutter-Testumgebung und laufen schnell.

Daraus folgt auch eine Designentscheidung, die man leicht übersieht: Der Kern darf keinen **reaktiven
Zustand** halten, denn `ValueNotifier` und `ChangeNotifier` sind Flutter-Typen. Eingabewerte leben
deshalb als Controller in der App (`ToolForm`), der Kern kennt nur die *Beschreibung* der Felder und die
*geprüften Werte*. Die Begründung steht in [ADR-0042](../../adr/ADR-0042-feldmodell-tool-arten.md) und in
[Kapitel 13](13-feldmodell.md).

Die öffentliche Oberfläche des Kerns ist eine einzige Datei,
[`gcw_core.dart`](../../prototype/packages/gcw_core/lib/gcw_core.dart). App und Server importieren nur
diese ([TOOL-036](../../spec/02-tool.md)):

```dart
// packages/gcw_core/lib/gcw_core.dart (Auszug)
// Verträge
export 'src/fields.dart';
export 'src/job.dart';
export 'src/result.dart';
export 'src/tool.dart';
export 'src/groups.dart';

// Ports (Schnittstellen zur Plattform, umgesetzt in App/Server)
export 'src/assets.dart';
export 'src/key_value_store.dart';
export 'src/secrets.dart';
```

`export` macht die Namen einer Datei für jeden verfügbar, der `gcw_core.dart` importiert. Weder die
Modelle noch die Tool-Klassen einzelner Ordner stehen dort. Ein neues Tool ändert diese Datei also nie.

## 6. Ports und Adapter

Ein **Port** ist eine kleine Schnittstelle (`abstract interface class`) im Kern. Ein **Adapter** ist die
Klasse außen, die sie mit echter Technik umsetzt. Die Spezifikation verlangt, dass jede I/O-Fähigkeit so
gekapselt ist ([ARCH-005](../../spec/18-architekturqualitaet.md), [ARCH-006](../../spec/18-architekturqualitaet.md)).
Der Prototyp hat drei Ports:

| Port (Kern) | Zweck | Adapter App | Adapter Server | Test-Ersatz |
|---|---|---|---|---|
| `KeyValueStore` | Strings und Stringlisten unter Schlüsseln speichern | `PrefsKeyValueStore` (SharedPreferences) | keiner (der Server speichert nichts) | `InMemoryKeyValueStore` |
| `AssetSource` | Textdateien (z. B. Symboltabellen) laden | `RootBundleAssetSource` (Flutter-Bundle) | `FileAssetSource` (Dateisystem) | `InMemoryAssetSource` |
| `SecretStore` | geheime Werte lesen, schreiben, löschen | `SecureSecretStore` (`flutter_secure_storage`) | keiner | `InMemorySecretStore` |

### 6.1 Der Port und sein Adapter am Beispiel Speicher

```dart
// packages/gcw_core/lib/src/key_value_store.dart
abstract interface class KeyValueStore {
  Future<String?> readString(String key);
  Future<void> writeString(String key, String value);
  Future<List<String>?> readStringList(String key);
  Future<void> writeStringList(String key, List<String> value);
  Future<void> remove(String key);

  /// Alle Schlüssel (für Pruning/Migration).
  Future<Set<String>> keys();
}
```

`abstract interface class` bedeutet: nur der Vertrag, keine Umsetzung. Jede Klasse, die ihn mit
`implements` übernimmt, muss alle sechs Methoden liefern. Der Adapter der App ist die **einzige** Datei
mit dem Plugin ([`prefs_key_value_store.dart`](../../prototype/packages/gcw_app/lib/src/prefs_key_value_store.dart)):

```dart
// packages/gcw_app/lib/src/prefs_key_value_store.dart (Auszug)
import 'package:gcw_core/gcw_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class PrefsKeyValueStore implements KeyValueStore {
  PrefsKeyValueStore({this.prefix = ''});

  /// z. B. `gold/`; leer für die Normal-Variante.
  final String prefix;
  SharedPreferences? _prefs;

  Future<SharedPreferences> get _instance async =>
      _prefs ??= await SharedPreferences.getInstance();

  String _key(String key) => '$prefix$key';

  @override
  Future<String?> readString(String key) async =>
      (await _instance).getString(_key(key));
  // … weitere Methoden gleich aufgebaut
}
```

Der `prefix` trennt im Web die Build-Varianten Normal, Gold und Nightly (P1): Sie teilen sich dieselbe
Browser-Domäne, haben aber getrennte Schlüsselräume. Die Stores darüber arbeiten mit unpräfixierten
Schlüsseln und merken davon nichts.

### 6.2 Vertragstreue (Liskov)

Jeder Adapter muss denselben Vertrag erfüllen wie der Port ([ARCH-010](../../spec/18-architekturqualitaet.md)).
Der Test-Ersatz ist deshalb kein „Mock mit anderem Verhalten“, sondern eine echte kleine Umsetzung:

```dart
// packages/gcw_core/lib/src/assets.dart
final class InMemoryAssetSource implements AssetSource {
  final Map<String, String> files;
  const InMemoryAssetSource([this.files = const {}]);

  @override
  Future<String> loadString(String path) async {
    final value = files[path];
    if (value == null) throw StateError('asset not found: $path');
    return value;
  }
}
```

Der Server-Adapter [`FileAssetSource`](../../prototype/packages/gcw_server/lib/file_asset_source.dart)
(`File('$root/$path').readAsString()`) wirft bei einer fehlenden Datei eine `FileSystemException`, der
Flutter-Adapter einen `FlutterError`, der Test-Ersatz einen `StateError`. Die Ausnahmetypen sind also
verschieden. Das Tool `flag_lookup` fängt deshalb bewusst `on Object` und meldet **einen** typisierten
Fehler (`error_symbol_asset`, Art `io`), siehe
[`flag_lookup/run.dart`](../../prototype/packages/gcw_core/lib/tools/symbols/flag_lookup/run.dart). So
bleibt das Verhalten unabhängig vom Adapter.

### 6.3 Ein Port mit einem einzigen Verbraucher

`SecretStore` ist die Schnittstelle für geheime Werte ([STATE-026](../../spec/03-zustand.md)). Den Adapter
[`SecureSecretStore`](../../prototype/packages/gcw_app/lib/src/secret_store.dart) (mit `flutter_secure_storage`) und den
Test-Ersatz `InMemorySecretStore` gibt es im Prototyp; `AppServices.secrets` reicht den Port weiter. Der einzige
Verbraucher ist die Einstellungsseite: Sie speichert einen „Demo-Token“ darüber. Kein Tool braucht geheime Werte, die
Seite zeigt nur, wie der Weg aussieht und dass die Abhängigkeit hinter dem Port bleibt.

### 6.4 So legst du einen neuen Port an

1. Schmale Schnittstelle im Kern als `abstract interface class` in `gcw_core/lib/src/<name>.dart`
   anlegen. Höchstens etwa fünf Methoden ([ARCH-011](../../spec/18-architekturqualitaet.md)).
2. In `gcw_core.dart` mit `export` freigeben.
3. Adapter im Paket der Plattform (`gcw_app/lib/src/` oder `gcw_server/lib/`) mit `implements` schreiben.
4. Test-Ersatz im Kern ergänzen (`InMemory…`), damit Tests keine Plattform brauchen.
5. In der Composition Root (Abschnitt 7) verdrahten.

## 7. Composition Root: die eine Stelle, an der verdrahtet wird

Wer erzeugt den `PrefsKeyValueStore`? Nicht ein Widget, nicht ein Tool, sondern genau eine Stelle am Rand
der Anwendung: die **Composition Root**. Sie baut alle Dienste und reicht sie nach innen weiter
([ARCH-007](../../spec/18-architekturqualitaet.md), [ARC-005](../../spec/01-architektur.md)). Für die App
ist das [`services.dart`](../../prototype/packages/gcw_app/lib/src/services.dart):

```dart
// packages/gcw_app/lib/src/services.dart (Auszug)
typedef Clock = DateTime Function();
typedef IdGenerator = String Function();
typedef ToolLoader = Future<ToolEntry> Function(String id);

final class AppServices {
  final HistoryStore history;
  final UsageStore usage;
  final FavoritesStore favorites;
  final KeyValueStore storage;
  final AssetSource assets;
  final Clock now;
  final IdGenerator newId;

  /// Metadaten für Liste, Suche und Gruppen; lädt keine Tool-Module.
  final List<ToolDefinition> tools;

  /// Lädt ein Tool-Modul bei Bedarf (Web: eigener Chunk).
  final ToolLoader loadTool;

  AppServices({ /* alle Felder required, favorites optional */ });

  factory AppServices.standard() {
    final storage = PrefsKeyValueStore(prefix: storagePrefix);
    return AppServices(
      history: HistoryStore(storage),
      usage: UsageStore(storage),
      storage: storage,
      assets: const RootBundleAssetSource(),
      now: DateTime.now,
      newId: () => DateTime.now().microsecondsSinceEpoch.toString(),
      tools: core.toolDefinitions,
      loadTool: core.loadTool,
    );
  }
}
```

Was hier zu sehen ist:

- **Felder haben Schnittstellentypen.** `storage` ist ein `KeyValueStore`, nicht ein
  `PrefsKeyValueStore`. Nur `standard()` kennt die konkrete Klasse.
- **Uhr und ID sind Funktionen.** `now` und `newId` lassen sich im Test ersetzen. `DateTime.now()` in
  einem Widget wäre dagegen nicht prüfbar ([ARCH-013](../../spec/18-architekturqualitaet.md)).
- **`tools` sind nur Daten.** Der Start lädt die `ToolDefinition`s für Liste und Suche. Das Modul eines
  Tools kommt erst über `loadTool` ([TOOL-040](../../spec/02-tool.md), Kapitel [15](15-generator.md)).
- **`factory`** ist ein Konstruktor, der erst Teile baut und dann das fertige Objekt zurückgibt. Mehr dazu
  steht in der [Referenz](96-dart-flutter-referenz.md).

Der Aufruf selbst steht in [`main.dart`](../../prototype/packages/gcw_app/lib/main.dart):

```dart
// packages/gcw_app/lib/main.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  installErrorHandlers();
  runApp(PrototypeApp(services: AppServices.standard()));
}
```

Im Test baut stattdessen
[`test_services.dart`](../../prototype/packages/gcw_app/test/support/test_services.dart) dieselbe Klasse
mit Ersatzteilen:

```dart
// packages/gcw_app/test/support/test_services.dart (Auszug)
AppServices inMemoryServices({ Clock? now, IdGenerator? newId,
                               AssetSource? assets, KeyValueStore? storage }) {
  final store = storage ?? InMemoryKeyValueStore();
  var counter = 0;
  return AppServices(
    history: HistoryStore(store),
    usage: UsageStore(store),
    storage: store,
    assets: assets ?? const InMemoryAssetSource(),
    now: now ?? () => DateTime(2026, 1, 1),
    newId: newId ?? () => 'id-${++counter}',
    tools: toolDefinitions,
    loadTool: (id) async => toolEntries.firstWhere(
      (entry) => entry.id == id,
      orElse: () => throw UnknownToolException(id),
    ),
  );
}
```

Die Datei liegt **bewusst unter `test/`**. Nur dort darf `toolEntries` (alle Tools sofort geladen)
vorkommen. Käme es in `lib/` der App vor, würde der Web-Build alle Tools ins Startbundle ziehen (P4).

**Die Server-Seite.** Der Server hat dieselbe Idee in klein: `ServerConfig` (aus Umgebungsvariablen)
→ `GcwApi` (Routen) mit eigener `JobRegistry` und `FileAssetSource`
([BUILD-027](../../spec/09-build-server.md)). Details stehen in Kapitel [65](65-server.md).

## 8. Ablauf eines Laufs vom Tippen bis zum Ergebnis

Das folgende Diagramm zeigt, wie die Schichten zusammenarbeiten, wenn jemand bei ROT-13 Text eingibt und
auf „Run“ tippt. Die App macht Eingabe und Anzeige, der Kern prüft und rechnet. Die Darstellung des
Ergebnisses entscheidet wieder die App.

```mermaid
%% caption: Vom Tippen bis zum Ergebnis. Nur ToolEntry und die Prüfung gehören zum Kern, der Rest ist App.
sequenceDiagram
  participant U as Nutzerin
  participant P as ToolPage
  participant F as ToolForm
  participant J as JobController
  participant E as ToolEntry
  participant V as validateValues
  participant T as Tool
  U->>F: tippt in das Textfeld
  U->>P: tippt auf Run
  P->>F: values()
  F-->>P: Map mit Rohwerten
  P->>J: start(entry, values)
  J->>E: runValues(values, ctx)
  E->>V: Felder und Rohwerte prüfen
  V-->>E: Ok mit FieldValues
  E->>T: create(values), dann encode oder decode
  T-->>E: Ok(TextOutput)
  E-->>J: Stream mit JobDone
  J-->>P: notifyListeners
  P-->>U: Ergebnis wird gezeigt
```

Die einzelnen Schritte im Code:

1. **Eingabe sammeln.** `ToolForm.values()` ([`tool_form.dart`](../../prototype/packages/gcw_app/lib/src/tool_form.dart))
   macht aus den Controllern eine `Map<String, Object?>`. Es prüft nichts und korrigiert nichts außer dem
   Dezimalkomma. Leere Zahlenfelder fehlen in der Map, damit der Kern `error_field_missing` meldet statt
   still eine `0` zu erfinden.
2. **Lauf starten.** `JobController.start` ([`job_controller.dart`](../../prototype/packages/gcw_app/lib/src/job_controller.dart))
   ruft `entry.runValues(values, ctx)` auf und hört den Ereignisstrom ab.
3. **Prüfen, Modell bauen, ausführen.** Das ist `ToolEntry.runValues` im Kern
   ([`tool.dart`](../../prototype/packages/gcw_core/lib/src/tool.dart)). Genau diesen einen Einstieg nutzen
   App, Server und Tests. Details dazu in [Kapitel 12](12-tool-modell.md) und [Kapitel 13](13-feldmodell.md).
4. **Anzeigen.** `JobController` setzt `output` oder `error` und ruft `notifyListeners()`. Die
   `ToolPage` baut sich neu und `GcwResultView` zeigt das Ergebnis oder markiert das Feld, das der Kern im
   Fehler genannt hat ([UI-025](../../spec/05-ui.md)).

!shot[proto](proto-rot13-result "ROT-13 im Prototyp: Eingabe links, Ergebnis rechts. Dieselbe Prüfung wie im Server.")

> **Der Server macht denselben Lauf.** `GcwApi` ruft ebenfalls `entry.runValues(values, ctx)` auf. Nur
> der Anfang (JSON statt Textfeld) und das Ende (JSON und Statuscode statt Widget) unterscheiden sich.

## 9. Wie die Regel geprüft wird

Regeln, die nur in einem Dokument stehen, werden vergessen. Der Prototyp prüft sie deshalb mit Tests, die
Quelltext lesen. Das ist robust und braucht keine Zusatzwerkzeuge:

| Test | Datei | Was er prüft |
|---|---|---|
| Kern ohne Flutter | [`gcw_core/test/architecture_test.dart`](../../prototype/packages/gcw_core/test/architecture_test.dart) | kein `package:flutter`, `package:material_ui`, `dart:ui`, `package:gcw_app`, `package:gcw_server`, kein `import 'dart:io'` in `lib/` |
| Tool importiert kein Tool | gleiche Datei | Zielordner eines Imports ist der eigene oder `_common` ([ARC-008](../../spec/01-architektur.md)) |
| `definition.dart` ohne Logik | gleiche Datei | nur `dart:`, `src/tool.dart`, `src/fields.dart`, `members_data.dart`, `*_registry.g.dart` ([TOOL-023](../../spec/02-tool.md)) |
| Server ohne Flutter und App | [`gcw_server/test/architecture_test.dart`](../../prototype/packages/gcw_server/test/architecture_test.dart) | kein `package:flutter`, `material_ui`, `gcw_app` ([ARCH-003](../../spec/18-architekturqualitaet.md)) |
| Tool-Seite ohne Feld-Widgets | [`gcw_app/test/architecture_app_test.dart`](../../prototype/packages/gcw_app/test/architecture_app_test.dart) | `tool_page.dart` enthält keinen Feld-Widget-Namen |

Ein Ausschnitt zeigt das Prinzip:

```dart
// packages/gcw_core/test/architecture_test.dart (Auszug)
for (final file in files) {
  final text = stripComments(file.readAsStringSync());
  expect(text.contains('package:flutter'), isFalse, reason: file.path);
  expect(text.contains('package:material_ui'), isFalse, reason: file.path);
  expect(text.contains('dart:ui'), isFalse, reason: file.path);
  expect(text.contains('package:gcw_app'), isFalse, reason: file.path);
  expect(text.contains('package:gcw_server'), isFalse, reason: file.path);
  expect(text.contains("import 'dart:io'"), isFalse, reason: file.path);
}
```

`stripComments` entfernt vorher Kommentare, damit ein erwähnter Import in einer Erklärung nicht als
Verstoß zählt. Der Test ist bewusst einfach und hat Grenzen: Er sucht den Text `import 'dart:io'` mit
einfachen Anführungszeichen. Ein `import "dart:io"` oder ein `export` würde er nicht finden. Der
Review fängt das ab. Die Lints zu [ARC-011](../../spec/01-architektur.md) (`prefer_relative_imports`, `avoid_relative_lib_imports`) stehen
in [`analysis_options.yaml`](../../prototype/analysis_options.yaml) des Prototyps nicht ausdrücklich; die Regel hält der Code
trotzdem ein (innerhalb eines Pakets relativ, paketübergreifend `package:`).

> **Wo `dart:io` doch vorkommt.** Der Test liest nur `lib/`. Der Generator liegt in
> `gcw_core/tool/gen.dart` und darf `dart:io` nutzen ([ARC-012](../../spec/01-architektur.md)), denn er
> ist ein Werkzeug und gehört nicht zur App. Kapitel [15](15-generator.md) zeigt ihn.

## 10. Häufige Fehler

| Fehler | Warum falsch | Richtig |
|---|---|---|
| `import 'package:flutter/material.dart'` in `gcw_core` | Server und Web-Build brechen, Test schlägt fehl ([ARC-002](../../spec/01-architektur.md)) | Darstellung in `gcw_app`, im Kern nur Daten |
| `SharedPreferences.getInstance()` in einem Widget | Plugin im Widget, nicht testbar ([ARCH-012](../../spec/18-architekturqualitaet.md)) | `services.storage` aus `AppServices` benutzen |
| `DateTime.now()` in `build()` | Zeit nicht ersetzbar im Test ([ARCH-013](../../spec/18-architekturqualitaet.md)) | `services.now()` |
| `toolEntries` in `lib/` der App | zieht alle Tools ins Startbundle ([TOOL-040](../../spec/02-tool.md)) | `toolDefinitions` und `loadTool(id)` |
| Neue Plugin-Klasse direkt in einer Tool-Datei | Austausch ändert viele Dateien | Port im Kern, Adapter in der App ([Szenario 14](../../zielbild.md)) |
| Gemeinsamer Code als Import quer in ein anderes Tool | bricht [ARC-008](../../spec/01-architektur.md) | nach `<kategorie>/_common/` verschieben |

## 11. Wo der Prototyp von der Spezifikation abweicht

Bei Widerspruch gilt die Spezifikation. Die folgende Liste hilft, den Prototyp richtig zu lesen:

| Spezifikation | Prototyp | Bedeutung |
|---|---|---|
| [ARC-011](../../spec/01-architektur.md): innerhalb eines Pakets relativ, paketübergreifend `package:` | Tool-Dateien im Kern nutzen relative Importe wie `../../../src/fields.dart`, die App importiert den Kern mit `package:gcw_core/gcw_core.dart` | erfüllt; nur die Lints fehlen in `analysis_options.yaml` |
| [ARC-003](../../spec/01-architektur.md): `ui_kit`, `platform` | kein eigenes Paket, Ordner `gcw_app/lib/src/` | Absicht des Prototyps, Richtung bleibt |
| [ARC-016](../../spec/01-architektur.md): lange Startsequenz mit Registry-Prüfung, Migration, Safe-Mode | `main()` setzt Binding, Fehler-Hooks, ruft `runApp` | Der Prototyp zeigt den Kern der Reihenfolge (Fehler-Hooks vor allem anderen), nicht die vollständige Sequenz |
| [ARC-001](../../spec/01-architektur.md): `pubspec_test.dart` | existiert nicht | Die Paketgrenze ist durch die `pubspec.yaml` selbst erzwungen |
| [ARC-023](../../spec/01-architektur.md): `strict-casts`, `strict-inference`, `strict-raw-types` | `analysis_options.yaml` setzt `strict-casts` und `strict-raw-types`, nicht `strict-inference` | Beim Übernehmen ergänzen oder die Regel anpassen |
| [ARCH-011](../../spec/18-architekturqualitaet.md): Schnittstellen typisch höchstens fünf Methoden | `KeyValueStore` hat sechs (`readString`, `writeString`, `readStringList`, `writeStringList`, `remove`, `keys`) | „Typisch“ lässt eine Ausnahme zu. Die Schnittstelle ist trotzdem einheitlich (Lesen und Schreiben je Typ). Aufteilen würde zwei Adapter statt einem bedeuten |
| [ADR-0021](../../adr/ADR-0021-kern-infrastruktur.md): `AssetSource` mit `load` (Bytes) und `loadString` | Der Prototyp-Port hat nur `loadString` | Bytes (Bilder, ZIP) kommen mit der ersten Symboltabelle mit Bildern, wie bei `SecretStore` nach Bedarf |
| [ARC-010](../../spec/01-architektur.md): erzeugte Dateien in `packages/gcw_core/lib/*.g.dart` (Tabelle in TOOL-031), dazu ein markierter Asset-Block in `pubspec.yaml`; nie von Hand ändern; `*.g.dart` nicht eingecheckt, der Asset-Block schon | der Prototyp legt sie als `lib/*.g.dart` direkt neben `gcw_core.dart` ab ([ADR-0040](../../adr/ADR-0040-generierte-dateien.md)); der Asset-Block steht (von `tool/gen.dart` geschrieben) in `packages/gcw_core/pubspec.yaml` | erfüllt |

Weiter mit [Kapitel 12](12-tool-modell.md): Wie ein Tool aussieht, das in diese Architektur passt.
