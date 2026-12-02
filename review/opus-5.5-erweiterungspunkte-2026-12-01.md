# Review Erweiterungspunkte (ADR-0036, spec/17) – Claude Opus 5.5

Hinweis: KI-unterstützter Review, nicht reviewt
Status: Entwurf · Datum: 2026-12-01 · Betrifft: T1–T4, U1, P2

**Geprüfter Stand:** `adr/ADR-0036-erweiterungspunkte.md` (11:01:46), `spec/17-erweiterungen.md` (11:02:28), `zielbild.md` §15, `anforderungen.md` T1/T4, `handbuch/README.md`. Die Dateien wurden **während** der Prüfung geändert; die Spec hat jetzt **EXT-001–021** statt der angekündigten 001–018. Ebenfalls geprüft: die Mini-Dateien `gcw_core/lib/src/{sequence_family,coords,tool}.dart`, `lib/tools/{numbers/number_sequences,coords/coordinate_format}/*`, `lib/tool_entries.g.dart`, `gcw_app/lib/src/{tool_page,l10n}.dart`, `test/family_coords_test.dart`.

**Referenzen:** UI-Quelle `09-tools.md` TL-39–42 und TL-114–119, `04-ui-kit.md` UI-160/161, ADR-0017, ADR-0018, ADR-0033, TOOL-013/020/028/031/032, COMP-001–005/015–021.

## 1. Urteil

1. Der Grundgedanke trägt: ein typisierter Vertrag je Fachsammlung, generische Darstellung, kein `switch` über Schlüssel, Enum nur für die Implementierungsart. Die Beitragsarten A–D sind eine echte Präzisierung, keine reine Umetikettierung.
2. **Baubar ist das Konzept so nicht.** Art D (`builder: (context, field) => Widget` im Eintrag) liegt laut Vertrag im **flutterfreien Kern** (`logic/coordinate_formats.dart`). Das verstößt gegen ARC-002/TOOL-005. EXT-020 verbietet zugleich das generierte Widget-Register, das die Paketgrenze verlangt (vgl. `custom_views.g.dart`).
3. Der Entwurf widerspricht sich selbst: Die Formatliste ist eine handgeschriebene Einzeldatei (EXT-002/003, COMP-003, TOOL-031 `format_registry.g.dart` und Zielbild-Szenario 4 verlangen anderes). `SymbolTableView` kollidiert mit TOOL-032. Die Familien-View ist kein zulässiger Body (TOOL-028).
4. Bei T4 fehlen Fälle: Multitool-**Einzeiler mit Defaults** (der Vertrag ist schmaler als ADR-0018), „**eine** Definition → n-te Zahl **und** Vorkommen“, Typ der Teilfelder und Untertypen bei Koordinaten, Asset-Ziffern irrationaler Zahlen, Reihenfolge (T3) außerhalb der Koordinaten.
5. Das Mini setzt das Konzept **nicht treu** um: doppelte Mitgliederliste, zentraler `switch` über `SequenceKind`, Formate ohne `parts`, zentrale Texte, keine Multitool-Demo. Fazit: **definiert, aber noch nicht tragfähig.** Vor dem Ausbau braucht es vier Korrekturen (B1, B2, M1, M2).

## 2. Befunde

### Blocker

| ID | Befund | Beleg | Korrektur |
|---|---|---|---|
| B1 | **Art D ist im Kern nicht baubar.** `CoordinateFormatInfo(…, builder: (context, field) => MapPickerField(field))` braucht `BuildContext` und Widget. Der Eintrag liegt aber im Kern (`logic/coordinate_formats.dart`, `gcw_core`). EXT-020 verbietet ein zentrales Widget-Register, obwohl genau dieses Muster für `CustomBody` gilt (`custom_views.g.dart`, TOOL-031, NAV-016) | spec/17:21, :44, :50–51, :77–78; ADR-0036:18/58–59; ARC-002, TOOL-005 | Der Kern-Vertrag führt nur `uiKey: String?` (oder `hasCustomInput: bool`). Das Widget liegt in `gcw_app` unter gespiegeltem Pfad (`…/coords/formats/<key>/input_view.dart`) und wird über ein **generiertes** Register `extension_views.g.dart` (deferred) gefunden. EXT-020 umformulieren: „ein **handgeschriebenes** Register ist unzulässig“. TOOL-031 ergänzen |
| B2 | **Ort und Registrierung der Koordinatenformate widersprüchlich.** Der Vertrag sagt „Eintrag liegt in `logic/coordinate_formats.dart`“ (eine Liste, handgepflegt). EXT-002 verbietet zentrale Listen, EXT-003 verlangt Generierung, COMP-003 verbietet zentrale Listen, TOOL-031 kennt `format_registry.g.dart`, und Szenario 4 legt `coords/formats/<name>/{definition,logic}` an | spec/17:21; ADR-0036 (Konsequenzen); `zielbild.md` §9 Nr. 4 und §15; COMP-003; `spec/02-tool.md` TOOL-031 | Je Format ein Ordner `coords/formats/<key>/format.dart` mit Top-Level-Konstante `coordinateFormat`; Registry generiert; Reihenfolge über ein Feld `detectOrder` (T3) statt Dateireihenfolge. Provider `coordinateFormats()` liest die generierte Liste |

### Major

| ID | Befund | Beleg | Korrektur |
|---|---|---|---|
| M1 | **„Eine Definition“ für Zahlenfolgen nicht garantiert.** ADR-0036 verlangt „eine Familie je Bedienmuster“ (5 Familien, TL-42). Ob **ein** `SequenceMember` alle fünf Familien speist, steht nirgends. Sonst wären es fünf Einträge je Folge, und T4 („eine Definition, Widgets n-te Zahl und Vorkommen entstehen automatisch“, AGENTS §4) ist verfehlt. ADR-0017 hatte das gelöst („eine Definition → fünf Werkzeuge“) | ADR-0036:68–72; EXT-014/015; ADR-0017:10–11; COMP-015 | EXT-022: „Eine Folge MUSS genau **einen** `SequenceMember` haben; der Generator bildet daraus die Mitglieder aller Bedienmuster-Familien (Kreuzprodukt), mit IDs `numbersequence_<art>_<id>`.“ |
| M2 | **Familie als Body nicht definiert, Mitglieder-Identität unklar.** „Eine Familien-View rendert die Mitgliederauswahl“ ist mit TL-39/40 (jedes Mitglied hat eigene stabile ID, Aliase, Gruppe), A-08 (222 alte IDs, Favoriten/Links) und TOOL-028 (7 Bodies, kein `FamilyBody`) unvereinbar, solange das Mitglied nur ein Auswahlwert ist. Das Mini führt `FamilyBody` ein | ADR-0036:68–72; spec/17:89 („Familie … Mitgliederauswahl“); `prototype/…/src/tool.dart:22`; TL-39/40; TOOL-028 | Festlegen: Jedes Familienmitglied ist ein **generierter Registry-Eintrag** (eigene ID, Deeplink, Favorit) mit `FormBody` der Familie; die „Auswahl“ ist Navigation (Gruppe), kein Feld. `FamilyBody` dann nicht einführen. Wird er doch gewollt: TOOL-028 + ADR-0033 ergänzen und eine ID-Migration je Mitglied regeln |
| M3 | **Multitool-Vertrag fällt hinter ADR-0018 und T4 zurück.** `MultiToolMember (id, labelKey, run)` hat kein Optionsschema mit Defaults, kein `requiresKey`, kein Beispiel, keinen Sortierschlüssel. AGENTS T4 verlangt einen **Einzeiler** mit sinnvollen Defaults (ROT-13 ohne Alphabetwahl). Ein separates `run` dupliziert das `run`/`ToolCodec` des Tools | spec/17:23; ADR-0018:10–12; TOOL-006 | Vertrag `MultiToolMember.fromTool(toolDefinition, codec: …, defaults: {...})`: ein Einzeiler, der `ToolCodec`/`run` des Tools wiederverwendet. Dazu `order`, `defaults`, `requiresKey`; Persistenz der Nutzerauswahl nach ADR-0018/STATE-008 |
| M4 | **Generator-Mechanik für Erweiterungspunkte nicht baubar spezifiziert.** Für `multi_tool.dart`, Familienquellen, Formate und Irrationale fehlt, was TOOL-002 für Tools festlegt: Dateiname, **Name der Top-Level-Konstante**, Typ und Bootstrap-Ausführung. Ohne das findet der Generator nichts | spec/17:21–26; TOOL-002/009 | Je Erweiterungspunkt: Datei + Konstante (`multiToolMember`, `sequenceMember`, `coordinateFormat`, `irrationalConstant`) + generierte Datei + Provider in der Vertragstabelle |
| M5 | **Teilfelder und Untertypen ohne Typ.** `parts` ist nicht typisiert. UI-Quelle: Teilfelder sind `ToolField`s (`decimal`/`integer`/`text`), Winkel mit Suffix °, Richtung als `bearing`, Hemisphäre N/S/E/W als Auswahl, Untertypen als zweite Auswahl (TL-117, UI-161). Die Teilfeld-Schlüssel sind offen (ui:OFFEN W1). ADR-0036:62 nennt Untertypen, der Vertrag hat kein Feld dafür. Ohne Typ braucht die UI Format-Sonderfälle | spec/17:21; ADR-0036:52/61–62; ui:TL-117/118, ui:UI-160/161 | `CoordinatePart(key, labelKey, kind: FieldKind, suffix?, choices?, range?)` + `subtypes: List<CoordinateSubtype>?` im Vertrag; stabile Part-Schlüssel vor dem Bau (W1) |
| M6 | **Konflikte mit bestehenden Regeln.** `SymbolTableView` (ADR-0036:88) vs. TOOL-032 („ohne eigene View; Liste = `TableBody`, Raster = `PainterBody`“). „Familien-View“ vs. TOOL-028. „keine zentrale Liste“ (EXT-002) vs. generierte Sammlungen (`multi_tool_members.g.dart`) und handgeschriebene Familienquellen (`family.dart`) | ADR-0036:85–90; EXT-002; TOOL-031/032 | `SymbolTableView` streichen (TOOL-032 gilt). EXT-002 präzisieren: „Eine **handgepflegte** Liste über Ordner hinweg ist unzulässig; generierte Sammlungen und die Mitgliederdatei **innerhalb** des Erweiterungspunkt-Ordners sind zulässig.“ |
| M7 | **Regel-IDs während der Überarbeitung umnummeriert, Verweise veraltet.** Multitool früher EXT-014, jetzt EXT-016. Die How-to-Pflicht für das Handbuch (früher EXT-017) ist **entfallen**. „Neue Erweiterungspunkte“ früher EXT-018, jetzt EXT-021. ADR-0036:81 verweist mit „EXT-016“ auf die falsche Regel (gemeint EXT-018). `spec/README.md:46`, `zielbild.md:309`, `anforderungen.md` T1/T4 und `handbuch/README.md:28` nennen weiter EXT-001–018 | spec/17:47–52; `spec/README.md` „IDs werden nie umnummeriert“ | IDs der ersten Fassung wiederherstellen und neue Regeln **anhängen** (EXT-019 ff.). Entfallenes als `ENTFALLEN` markieren; die How-to-Pflicht wieder aufnehmen; Bereiche überall nachziehen |
| M8 | **Doppelte Wahrheiten.** TOOL-020 = COMP-016 = EXT-016 (Multitool dreifach), COMP-021 ≈ EXT-017 (Irrationale), COMP-015/TOOL-013 ≈ EXT-014/015 (Familien), COMP-001/003 ≈ EXT-002/012/013 (Formate) | spec/02, spec/11, spec/17 | EXT als Dachregel; die älteren Regeln als `ENTFALLEN (siehe EXT-…)` markieren oder ausdrücklich zu Detailregeln erklären |
| M9 | **Reihenfolge (T3) nur für Koordinaten geregelt.** Familienmitglieder, Multitool-Decoder und Irrationale haben keine Ordnungsregel. Generierte Sammlungen wären sonst in Dateisystem-Reihenfolge | EXT-012; AGENTS §4 T3 | EXT-023: „Jede generierte Sammlung MUSS nach einem expliziten Feld (`order`) oder einem deklarierten `sortMode` sortiert sein.“ |

### Minor

| ID | Befund | Beleg | Korrektur |
|---|---|---|---|
| m1 | EXT-010 („genau **eine** Funktion“) passt nicht zu Formaten, die zwei Funktionen brauchen (`parse` + `format`; ADR-0036:57 sagt selbst „zwei Funktionen“) | spec/17:41 | „die Funktionen des Vertrags“ |
| m2 | EXT-008 nennt als erlaubte Dateien nur Eintrag, Texte und Test; generierte Dateien ändern sich aber zwingend mit | spec/17:39 | „… und generierte Dateien (`G`)“ |
| m3 | `touch_test.dart` kann kein Diff prüfen; das ist eine CI-Aufgabe (`git diff --name-only` gegen eine Allowlist) | EXT-008 | als CI-Regel in `spec/14` |
| m4 | EXT-005 (`forbidden_api_test`) ohne Verfahren; ein `switch` über Schlüssel ist per grep unzuverlässig erkennbar | spec/17:36 | Architekturtest: alle Schlüssel aus den generierten Registern sammeln; ein String-Literal mit einem solchen Schlüssel in `gcw_app/lib/{app,ui_kit}/**` lässt den Test fehlschlagen |
| m5 | Nur „Review“: EXT-010, EXT-015, EXT-017, EXT-018, EXT-021 (EXT-004 teilweise) | spec/17 | als SOLL führen oder prüfbar machen (EXT-017: Test „jeder Erweiterungspunkt der Tabelle hat einen generierten Provider“) |
| m6 | `IrrationalConstant.value/digits` ohne Asset-Bezug, obwohl Ziffernmengen > 100 KB nach TOOL-021 Assets sind. Das Bedienmuster (n-te Stelle, Ziffernfolge suchen) ist nicht genannt | spec/17:24, COMP-021, TOOL-021 | `digitsAsset` + Bedienmuster-Familien wie bei M1 |
| m7 | Die Tabelle der Erweiterungspunkte nennt 6 Punkte, die UI-Quelle führt 25 Familien (Hashes 51, Segmente 23, BCD 16 …). EXT-021 verlangt Vollständigkeit vor dem Code | spec/17:19–26; ui:TL-39 | Verweis „alle Familien aus ui:09b sind Erweiterungspunkte dieses Musters“ oder vollständige Liste |
| m8 | EXT-012 „Reihenfolge = Auto-Erkennung“ vs. COMP-004 „mehrere Treffer zur Auswahl anbieten“: die Rolle der Reihenfolge ist unscharf (Priorität oder erster Treffer?) | EXT-012, COMP-004 | „Die Reihenfolge ist die **Rangfolge** der Kandidaten; alle Treffer werden angeboten.“ |
| m9 | Handbuchkapitel `58-erweiterungen.md` existiert nicht (`Test-Path` = False). Die Pflicht zum How-to ist mit M7 entfallen | `handbuch/README.md:28` | siehe §6 |

## 3. Vollständigkeitsmatrix T4 (und T1–T3, soweit berührt)

| Fall (AGENTS §4) | Ort | Status |
|---|---|---|
| Multitool-Eintrag per **Einzeiler** | EXT-016, TOOL-020, COMP-016 | **teilweise:** Ort geregelt, Einzeiler/Defaults fehlen (M3) |
| Tools liefern sinnvolle **Default-Optionen** | ADR-0018 (Optionsschema), nicht in EXT | **fehlt** in spec/17 (M3) |
| Multitool-**Liste und Eingaben nicht zentral** gespeichert | ADR-0018 (typisierte Persistenz) | teilweise (kein EXT/STATE-Bezug) |
| Neue Zahlenfolge = **eine** Definition | EXT-014/015, ADR-0036 | **teilweise:** fünf Familien, Quelle „ein Mitglied → alle Familien“ fehlt (M1) |
| „n-te Zahl“ und „**Vorkommen suchen**“ entstehen automatisch | ADR-0036:41 (Aufzählung), Mini nur n-te Zahl | **teilweise** |
| Neues Koordinatenformat | EXT-012/013, ADR-0036 §1 | **teilweise:** Ort widersprüchlich (B2), `parts`/Untertypen untypisiert (M5), Art D nicht baubar (B1) |
| Integration irrationaler Zahlen | EXT-017, COMP-021 | **teilweise:** Vertrag ohne Asset und Bedienmuster (m6) |
| T1 ein Ordner | EXT-002 | teilweise (Formatliste zentral, B2) |
| T2 Registrierung generiert, ohne versteckte Pflege | EXT-003 | teilweise (Generator-Konventionen fehlen, M4) |
| T3 Reihenfolge explizit | EXT-012 | **fehlt** außer bei Koordinaten (M9) |

## 4. Konflikte mit bestehenden Regeln

| Neue Aussage | Bestehende Regel | Art |
|---|---|---|
| Eintrag in `logic/coordinate_formats.dart` (eine Liste) | COMP-003, TOOL-031 `format_registry.g.dart`, Szenario 4, EXT-002/003 | Widerspruch (B2) |
| `builder` mit Widget im Eintrag (Kern) | ARC-002, TOOL-005; Muster `custom_views.g.dart` | Widerspruch (B1) |
| EXT-020 „kein zentrales Widget-Register“ | TOOL-031 `custom_views.g.dart`, NAV-016 | Widerspruch (B1) |
| `SymbolTableView` | TOOL-032 | Widerspruch (M6) |
| „Familien-View“ / Mini `FamilyBody` | TOOL-028, ADR-0033; ui:TL-39/40 (eigene IDs) | Lücke/Widerspruch (M2) |
| `MultiToolMember (id, labelKey, run)` | ADR-0018 (Optionsschema, Defaults, Sortierschlüssel) | Rückschritt (M3) |
| „keine zentrale Liste“ | `multi_tool_members.g.dart`, `families.g.dart`, `family.dart` | Präzisierung nötig (M6) |
| „keine Enum für Identität“ / `SequenceKind` | EXT-006 (Enum für Implementierungsart erlaubt) | **vereinbar**, aber nur, wenn der Eintrag selbst `compute`/`values` trägt (EXT-014). Ein zentraler `switch (kind)` widerspricht EXT-010 (siehe §5) |
| Teilfelder generisch | ui:TL-116–119, ui:UI-160/161 | vereinbar, wenn `parts` typisiert ist (M5) |
| Familien je Bedienmuster | ui:TL-42, ADR-0017 | vereinbar nach Korrektur M1 |
| Multitool dreifach | TOOL-020, COMP-016, EXT-016 | Dublette (M8) |

**Daten- vs. Verhaltens-Erweiterung:** Die Trennung trägt nur, wenn **das Verhalten im Eintrag steckt**. „Primzahlen als Liste, Fibonacci als Funktion“ ist nach EXT-014 richtig gedacht. Mit `SequenceKind` + zentralem `switch` (Mini) wird jede neue Rechenart zur Änderung an einer geteilten Datei, also kein Plugin mehr. Empfehlung:

```dart
sealed class SequenceSource {}
final class ValuesSource extends SequenceSource { final List<int> values; }
final class ComputeSource extends SequenceSource { final BigInt Function(int n) compute; }
```

Damit ist kein Enum und kein `switch (kind)` nötig, und Tear-offs von Top-Level-Funktionen bleiben `const`-fähig.

## 5. Mini-Abweichungen

| # | Abweichung | Beleg | Soll |
|---|---|---|---|
| 1 | Mitglieder **doppelt** gepflegt: `src/sequence_family.dart` und `FamilyBody([...FamilyMemberInfo...])` in `definition.dart`. Eine neue Folge berührt damit zwei Dateien | `sequence_family.dart:40–60`, `number_sequences/definition.dart:10–15` | eine Quelle; Generator/Provider leitet die Anzeige ab |
| 2 | `enum SequenceKind` + zentraler `switch` in `sequenceValue`. Primzahlen sind nicht „Liste“, Fibonacci keine Funktion im Eintrag. Der Kommentar sagt selbst: „neue Arten brauchen einen Fall in `sequenceValue`“ | `sequence_family.dart:14–16`, :63–70 | `SequenceSource` im Eintrag (§4) |
| 3 | Nur „n-te Zahl“, keine weitere Bedienmuster-Familie; Mitglieder ohne eigene Tool-ID (Auswahl im Tool) | `tool_page.dart` (`_isFamily`, `_backToMembers`) | mindestens n-te Zahl + Vorkommen aus **einer** Quelle; Mitglied als Registry-Eintrag (M1/M2) |
| 4 | `FamilyBody` ist nicht in TOOL-028 | `src/tool.dart:22` | siehe M2 |
| 5 | `CoordinateFormatInfo(key, titleKey, parse, format)` **ohne `parts`** und Untertypen. Die UI zeigt ein Freitextfeld + Format-Dropdown, keine generischen Teilfelder. EXT-013 ist damit nicht belegt | `src/coords.dart:10–20`, `tool_page.dart:279/339` | `parts` für DEC/DMM/DMS (Hemisphäre, Grad, Minuten, Sekunden) + generischer Renderer |
| 6 | `format()` liefert für alle Formate Dezimal, kein Roundtrip (COMP-005) | `coords.dart:29–31` | `format` je Format |
| 7 | Formatliste handgeschrieben in `lib/src` (kein Erweiterungspunkt-Ordner, nicht generiert, Top-Level-`List` statt Provider-Funktion); keine Auto-Erkennung nach Reihenfolge (das Tool parst nur das gewählte Format) | `coords.dart:24–28`, `coordinate_format/run.dart:15–22` | Ordner je Format + generiert (B2); Erkennung über alle Formate in Rangfolge |
| 8 | Texte zentral in `gcw_app/lib/src/l10n.dart`, Schlüssel ohne `tool<Id>`-Präfix (`member.fibonacci`). Ein neues Mitglied berührt eine App-Datei | `l10n.dart:26–52`; TOOL-016, L10N-002 | Texte im Tool-Ordner |
| 9 | Keine Multitool-Demo; der Einzeiler-Pfad ist unbelegt | `prototype/README.md` (Q-08) | mindestens ROT-13 als `MultiToolMember.fromTool(...)` mit generierter Sammlung |
| 10 | `tool_entries.g.dart` importiert `run.dart` (nicht `definition.dart`), nicht deferred; `run.dart` importiert `definition.dart` | `tool_entries.g.dart:3–8`; TOOL-023/025/031 | Mini-Vereinfachung kennzeichnen oder angleichen |
| 11 | `sequenceValue` liefert bei `n < 0` stillschweigend `NaN`; Fibonacci läuft ab n > 92 in `int`-Überlauf | `sequence_family.dart:64`; ERR-004 | `Result`/`BigInt` bzw. `maxIndex` (ADR-0017) |
| 12 | Tests: kein Test „Mitglied hinzufügen“ bzw. „Schlüssel eindeutig“ (EXT-007/011) | `test/family_coords_test.dart` | ergänzen |

## 6. Handbuchkapitel 58 (Soll-Inhalt, Datei fehlt)

Drei How-tos mit vollständigem Diff: neues Koordinatenformat in Art B, C und D; neue Zahlenfolge, die in allen Bedienmuster-Familien erscheint; neuer Multitool-Decoder als Einzeiler. Dazu:
- Entscheidungsbaum „Erweiterungspunkt, Familie oder eigenes Tool?“ (EXT-018).
- Generator-Konventionen je Punkt (M4).
- Test-Rezepte für Eindeutigkeit, Smoke und Diff-Allowlist.
- „Häufige Fehler“: zentraler `switch`, doppelte Mitgliederliste, Widget im Kern, Enum als Identität.
- Ein Diagramm: Eintrag → Generator → Provider → generischer Renderer.

## 7. Offene Punkte (nächste Schleife)

| Nr. | Frage | Empfehlung |
|---|---|---|
| E1 | Familienmitglieder als eigene Registry-Einträge (TL-40, alte IDs) oder als Auswahl in einem Tool? | eigene Einträge (A-08, Favoriten, Deeplinks) |
| E2 | Ist `FamilyBody` gewollt (neue Body-Variante) oder erzeugen Familien `FormBody`-Tools? | `FormBody` je Mitglied, kein neuer Body |
| E3 | Art D: Widget in `gcw_app` + generiertes Register zulassen? | ja (Muster `custom_views.g.dart`) |
| E4 | Stabile Teilfeld-Schlüssel für Koordinaten (ui:OFFEN W1) | vor dem Bau des generischen Renderers festlegen |
| E5 | Soll den Prototyp eine Multitool-Demo erhalten (Q-08 schließt sie bisher aus)? | ja, ein Eintrag genügt, sonst bleibt T4 unbelegt |
| E6 | ID-Stabilität in spec/17: zurück auf die Erstfassung oder Umnummerierung akzeptieren, weil noch Entwurf? | zurück, gemäß `spec/README.md` |

## 8. Codeabgleich der drei Fälle (Altbestand, read-only)

**Prüfgrundlage:** ADR-0036 mit Beitragsarten A–D und spec/17 mit EXT-001–021 (Stand 11:02).

**Methode:** Gelesen bzw. gezählt mit `Get-Content` und `Select-String` in:
- `lib/tools/coords/_common/{logic,widget,formats}`,
- `lib/tools/science_and_technology/number_sequences`,
- `lib/application/registry.dart`, `lib/application/category_views/selector_lists/number_sequences`,
- `lib/tools/crypto_and_encodings/general_codebreakers/multi_decoder`.

Es wurde nichts gebaut und nichts geändert.

### 8.1 Koordinaten

**Heutiger Mechanismus**

| Stelle | Befund | Beleg |
|---|---|---|
| Identität | `enum CoordinateFormatKey`: `ALL` + 30 Formate + ~60 Untertypen (GK1–5, 14 × Lambert, 3 × S2, 31 × SlippyMap, 2 × Mapcode) | `logic/coordinate_format_constants.dart:32–131` |
| Parse-Priorität | handgeschriebene Liste `allCoordinateFormatDefinitions` („sorted by priority“, „Geohash must be last“), dazu `standardCoordinateFormatDefinitions` (DMS/DMM/DEC) | `coordinate_format_constants.dart:133–167` |
| Definition | `CoordinateFormatDefinition(type, persistenceKey, apiKey, parseCoordinate, defaultCoordinate)`; Untertypen über die Unterklasse `…WithSubtypesDefinition(subtypes)` | `logic/coordinate_format.dart:28–48` |
| Einfügen/Erkennung | `parseCoordinates`: zuerst **ein** Standardformat (erster Treffer gewinnt), dann **alle** übrigen Treffer mit `StateCode.OK`; zwei Modi (`wholeString` = ganze Eingabe, sonst Präfix) | `logic/coordinate_parser.dart:7–32` |
| Eingabe-UI | `gcw_coords.dart` bindet 37 `part`-Dateien ein (30 Format-Widgets + 7 `TextInputFormatter`). Die Wahl läuft über die handgeschriebene Liste `allCoordinateWidgetInfos`, nach `type` mit `firstWhereOrNull` gesucht. Das ist kein `switch`, aber eine zentrale Liste | `widget/gcw_coords.dart:72–108, 176–177` |
| Formatieren | `buildCoordinate`: **`switch` über 30 `CoordinateFormatKey`-Fälle** mit `fromLatLon(coords[, subtype][, ellipsoid])` | `logic/coordinates.dart:114 ff.` (31 Treffer) |
| Sonderfälle | Ausgabegenauigkeit nur für DMM über `Prefs` (`coordinate_text_formatter.dart:12`); Untertyp-Default aus `Prefs` (`default_coord_getter.dart`) | – |

**Was die Format-Widgets tatsächlich tun:** Die Merkmale stammen aus einer Stichwortsuche über alle 30 `gcw_coords_*.dart`.

| Gruppe | Formate | Interaktion | Beitragsart |
|---|---|---|---|
| Grad-Formate | DEC, DMM, DMS | Hemisphäre als `GCWSignDropDown` (N/S, E/W), Ganzzahl-Teilfelder mit Längengrenze und **Fokus-Sprung bei voller Länge** (`dec:119–120`, `requestFocus`), `TextInputFormatter` | B (`parts`) + C |
| Gitter mit zwei Zahlen | SwissGrid, SwissGrid+, DutchGrid, Mercator | 2 × `GCWDoubleTextField` | B + C |
| Gitter mit Untertyp | Gauß-Krüger, Lambert | `GCWDropDown` für den Untertyp + 2 × Double | B (+ `subtypes`) + C |
| Zone + Buchstaben | UTM, MGRS | Zonen-Spinner mit `_UTMLonZoneTextInputFormatter`, 1–3 Buchstaben-Dropdowns, Ost/Nord mit `min: 0.0` | B + C |
| Drei Zahlen | XYZ | 3 Felder | B + C |
| Untertyp + Zahlen/Text | SlippyMap (Zoom 0–30), S2Cells, Mapcode | `GCWDropDown` + Felder | B (+ `subtypes`) + C |
| Codes als Text | Geohash, GeoHex, Geo3x3, Maidenhead, Makaney, NAC, OLC, Quadtree, Bosch, GARS, DFCI, 4 × Reverse Wherigo | `GCWTextField` + **Zeichensatz-Formatter** (z. B. Geohash: Regex `^[0-9bcdefghjkmnpqrstuvwxyz]*$`, `geohash_textinputformatter.dart:4`); Reverse Wherigo mit 3 Feldern | B + C |

**Machbarkeit:** **Kein** Format braucht eine eigene Interaktion (Karte, Picker). Alle 30 lassen sich als **B + C** abbilden. Art D ist für Koordinaten unnötig; damit lässt sich Blocker B1 für diesen Fall durch Weglassen lösen.

`parts` + `parse` + `format` reicht jedoch **nicht**. Es fehlen diese Vertragsfelder:

| Fehlt | Warum (Beleg) |
|---|---|
| `CoordinatePart`: `kind` (int/double/text/sign/choice), `maxLength`, `min`/`max`, `charset` (Regex), `choices` (Hemisphäre, UTM-Buchstaben), `suffix` (°, ′, ″), `autoAdvance` | Grad-Widgets, Formatter, Dropdowns (Tabelle oben) |
| `subtypes: List<(key, titleKey)>` + `defaultSubtype` (Einstellung) | 5 Formate, ~60 Untertypen; `default_coord_getter.dart` |
| `format(LatLng, {subtype, ellipsoid, precision}) → String` statt `format(lat, lon)` | `buildCoordinate` nutzt Ellipsoid und Untertyp; Genauigkeit DMM (`coordinate_text_formatter.dart:12–14`) |
| `parse(String, {wholeString}) → ParseResult` (mit Zustand, nicht nur `null`) | zwei Parse-Modi und `StateCode` (`coordinate_parser.dart`) |
| `detectPriority` + `isStandard` (Standardformate exklusiv, erster Treffer) | Prioritätsliste und Sonderregel (`constants.dart:133–167`, `parser.dart:12–19`) |
| `persistenceKey` (= Schlüssel) **und** `apiKey` | `CoordinateFormatDefinition(apiKey)`; Web-API und P2 |
| `example` / Anzeigename | `GCWCoordWidgetInfo.name/example` (`gcw_coords_dmm.dart:9–12`) |

### 8.2 Zahlenfolgen

**Heutiger Mechanismus**

| Stelle | Befund | Beleg |
|---|---|---|
| Identität | `enum NumberSequencesMode` (37 Werte) + zentrale Map `NUMBERSEQUENCES` (Titel + Instanz) | `_common/logic/number_sequence.dart:85–123, 132–170` |
| Verhalten | `abstract class BaseNumberSequence` mit **vier** Operationen: `calculateRange` (n-te Zahl über `calculateRange(n,n)`), `getNumbersWithNDigits`, `getFirstPositionOfSequence` (Vorkommen und Prüfen) sowie Helfer `…Base(List<String>)` bzw. `…BaseFunction(BigInt Function(int))` | `number_sequence.dart:172–270` |
| Bedienmuster | 5 gemeinsame Widgets + 5 Logikdateien (`nthnumber`, `range`, `checknumber`, `digits`, `containsdigits`); „Prüfen“ ist aus „Vorkommen“ abgeleitet | `_common/widget/*`, `_common/logic/number_sequence_checknumber.dart` |
| Je Folge | 5 Widget-Unterklassen mit **eigenen Grenzen** je Bedienmuster (Fibonacci: `maxIndex 111111`, Ziffern `maxDigits 1111`, Vorkommen `maxIndex 1111`) | `fibonacci/widget/fibonacci.dart:8–30` |
| Registrierung | **185** Registry-Einträge (`id: 'numbersequence_nth'` + `id_prefix: 'fibonacci_'`) und 38 Auswahllisten-Dateien | `Select-String registry.dart` = 185; `selector_lists/number_sequences` = 38 Dateien |
| Laufzeit | async über `GCWAsyncExecuter` (`calculateNumberAtAsync`) | `number_sequence_nthnumber.dart:13–21` |

**Quellenarten der 37 Folgen** (Zählung über `*/logic/*.dart`):

| Art | Anzahl (ca.) | Beispiele | Hinweis |
|---|---|---|---|
| Werteliste als Dart-Literal | ~23 | primes (**7,0 MB**), lucky (1,1 MB), happy (1,1 MB), bell (0,9 MB), lychrel, carmichael, … | verletzt TOOL-021 (> 100 KB als Asset) |
| Formel `f(n)` | 6 | fermat, mersenne, mersennefermat, jacobsthal ×3 | `…BaseFunction` |
| Iterativ, alle Operationen überschrieben | ~8 | fibonacci, lucas, pell, pell_lucas, factorial, recaman, look_and_say, catalan | eigene inkrementelle Suche (`fibonacci/logic/fibonacci.dart:5–35`) |

**Machbarkeit:** Fünf Familien je Bedienmuster (EXT-015) passen exakt zum Bestand (5 Widgets, TL-42). Der Mitgliedsvertrag „Werteliste **oder** Berechnungsfunktion“ (EXT-014) reicht **nicht**:
- Iterative Folgen (Fibonacci, Recamán, Look-and-say) sind weder effiziente Listen noch effizient wahlfrei berechenbar. „Bereich“ und „Vorkommen“ über `compute(n)` würden O(n²).
- „Ziffern“ und „Prüfen“ brauchen **Monotonie**, um abzubrechen. Recamán ist nicht monoton.
- Die Grenzen sind je **Mitglied × Bedienmuster** verschieden.

Beitragsart: Listenfolge = A (Asset), Formel/Iteration = C, keine D.

**Fehlende Vertragsfelder:**
- `source: ListSource(asset) | TermSource(BigInt Function(int)) | IterSource(Iterable<BigInt> Function())`,
- `offset` (Index-Basis),
- `finite`/`length`,
- `monotonic`,
- `limits` je Bedienmuster (`maxIndex`, `maxDigits`),
- optionale Überschreibungen (`firstPosition`, `withDigits`) für Effizienz,
- `oeis`,
- `longRunning`/Job (ADR-0034).

### 8.3 Multitool

**Heutiger Mechanismus**

| Stelle | Befund | Beleg |
|---|---|---|
| Decoder | 50 Dateien `widget/tools/md_tool_*.dart`. Je Decoder ein **StatefulWidget** `AbstractMultiDecoderTool(id, name, internalToolName, onDecode(String input, String key) → Object?, requiresKey, optionalKey, options)`; der State baut die **Optionsmaske** | `base_multi_decoder_tool.dart:3–21`, `md_tool_rotation.dart` |
| Zentrale Stellen | `md_tools.dart`: (1) `_mdtToolsRegistry` (Liste ab :3), (2) Default-Optionen-Map (:55 ff.), (3) **`switch (mdtTool.internalToolName)` mit 47 Fällen** (:136 ff.), (4) Voreinstellungsliste `_initializeMultiToolDecoder` mit mehrfachen **Instanzen** desselben Decoders (Römisch Subtraktion/Addition, Zahlenbasen 2/3/8/16, Base16/32 …) (:292 ff.) | `md_tools.dart` |
| Persistenz | `Prefs.getStringList(PREFERENCE_MULTIDECODER_TOOLS)`: Liste von `MultiDecoderToolEntity(id, name, internalToolName, options[name,value])`; der Name wird beim Erststart **lokalisiert gespeichert** | `persistence/json_provider.dart:10/19`, `persistence/model.dart` |
| Ausführung | Für jede Instanz `onDecode(input, key)`. Ergebnis `String`, `Future<String?>` oder Bild (`binary2image` → `input2Image`). Fehler werden **geschluckt** (`catch (e) {}`), leere Ergebnisse ausgeblendet. Ein gemeinsames Schlüsselfeld wird je nach `requiresKey`/`optionalKey` übersprungen | `multi_decoder_main.dart:170 ff.`, `md_tool_binary2image.dart` |
| Umfang | 35 von 50 Decodern haben Optionen, Schlüssel oder sind async; 17 nutzen den Schlüssel; Optionswerte stammen teils aus Datenlisten (Alphabete, Tastaturlayouts, Telefonmodelle) | Stichwortsuche über `md_tool_*.dart` |

**Heute nötig für einen neuen Decoder:** eine `md_tool_*.dart` + drei Stellen in `md_tools.dart` (Registry-Liste, Default-Map, `switch`) + `en.json`, optional ein Eintrag in der Voreinstellungsliste.

**Machbarkeit:** Kein Decoder braucht eine eigene Interaktion jenseits von Optionsfeldern. Art D ist unnötig. ~15 Decoder ohne Optionen und Schlüssel sind **A/C-Einzeiler** (`MultiToolMember.fromTool(...)` über `ToolCodec`); ~35 brauchen ein **Optionsschema (B)**.

`MultiToolMember (id, labelKey, run)` reicht **nicht**. Fehlende Vertragsfelder:
- `options: List<ToolField>` mit `default` und `choices` (auch **Choices-Provider** für Datenlisten),
- `keyMode` (none/required/optional),
- `run(input, key, options) → FutureOr<Result<ToolOutput>>` (Text **und** Bytes/Bild; Fehler als `Err` statt `catch {}`),
- `presets` (Default-Instanzen mit Optionen, sortiert),
- `order`,
- ein **Instanzmodell** (`instanceId`, Nutzername **oder** Titel aus `labelKey` + Optionen, Reihenfolge) als typisierter Record (STATE-008, ADR-0018) statt einer Prefs-Liste mit gespeicherten Übersetzungen,
- `sensitive` für Schlüssel (STATE-004).

### 8.4 Betroffene Stellen: heute vs. Konzept

| Fall | Heute betroffen | Im Konzept betroffen (nach Korrektur) | Restaufwand (grob) |
|---|---|---|---|
| Neues Koordinatenformat | `formats/<name>/{logic,widget}` + Enum + Prioritätsliste + `part` in `gcw_coords.dart` + `allCoordinateWidgetInfos` + `switch` in `buildCoordinate` + `en.json` (**7 Stellen**) | `coords/formats/<key>/format.dart` (Vertrag mit `parts`, `parse`, `format`, `subtypes`, `detectPriority`) + `l10n/en.arb` + Test; `G`: `format_registry.g.dart` | einmalig: generischer Teilfeld-Renderer (Sign/Int/Double/Text/Choice, Fokus-Sprung, Formatter), ~60 Untertypen als Daten, 30 Formate migrieren. **Mittel** |
| Neue Zahlenfolge | Logikordner + 5 Widget-Klassen + Enum + `NUMBERSEQUENCES` + 5 Registry-Einträge + Auswahlliste + `en.json` (**≈ 8 Stellen**) | ein `SequenceMember` (Quelle + Grenzen) + Text + Test (+ Asset bei Liste); `G`: 5 Familien-Einträge | einmalig: 5 Familien-Views, generische Operationen aus `IterSource`/`TermSource`/`ListSource`, ~23 Listen (≈ 12 MB) in Assets. **Mittel** |
| Neuer Multitool-Decoder | `md_tool_*.dart` (Widget) + 3 Stellen in `md_tools.dart` + `en.json` (+ Voreinstellung) (**4–5 Stellen**) | `tools/<decoder>/multi_tool.dart` (Einzeiler oder Optionsschema) + Text + Test; `G`: `multi_tool_members.g.dart` | einmalig: generische Optionsmaske, Instanz-Persistenz + Migration von `PREFERENCE_MULTIDECODER_TOOLS`, Ausgabe über `ToolOutput`. **Mittel** |

### 8.5 Befunde aus dem Code

| ID | Severity | Befund | Beleg | Korrektur |
|---|---|---|---|---|
| C-M1 | **Major** | Der Koordinatenvertrag `(key, titleKey, parts, parse, format, builder?)` kann die 30 realen Formate nicht ohne Sonderfälle abbilden: Untertypen, Ellipsoid/Genauigkeit beim Formatieren, zwei Parse-Modi, Parse-Zustand, Priorität/Standardformate und API-Schlüssel fehlen. `parts` ist untypisiert | §8.1; spec/17:21 | Vertrag um die Felder aus §8.1 erweitern; `CoordinatePart` typisieren (M5) |
| C-M2 | **Major** | „Werteliste **oder** Funktion“ (EXT-014) deckt die ~8 iterativen Folgen nicht effizient ab; Monotonie und Grenzen je Bedienmuster fehlen | §8.2; `fibonacci/logic/fibonacci.dart`; `fibonacci/widget/fibonacci.dart:8–30` | `SequenceSource` mit drei Varianten + `monotonic`, `offset`, `limits` |
| C-M3 | **Major** | Multitool ist ein **Instanz**-Modell (derselbe Decoder mehrfach mit verschiedenen Optionen, Nutzernamen, Reihenfolge, Voreinstellungen). spec/17 kennt nur den Decoder-Typ | §8.3; `md_tools.dart:292 ff.`; `persistence/model.dart` | Vertrag (Typ) und `MultiToolInstance` (Record) trennen; Migration der Prefs-Liste (STATE-017) |
| C-M4 | **Major** | ~23 Folgen tragen ihre Werte als Dart-Literale, bis 7,0 MB (`primes`). Ohne Asset-Pflicht im Vertrag landen sie im Web-Startbundle bzw. in den `deferred`-Teilen und im Generator-Bootstrap | Dateigrößen `number_sequences/*/logic`; TOOL-021 | `ListSource(asset: …)` verbindlich; Migrationsskript Literal → Asset |
| C-m1 | Minor | Drei zentrale Stellen sind heute **keine** `switch`, sondern handgeschriebene Listen (`allCoordinateWidgetInfos`, `allCoordinateFormatDefinitions`, `_mdtToolsRegistry`). Ein Architekturtest, der nur `switch` sucht, fände sie nicht | §8.1, §8.3 | Architekturtest auch auf handgepflegte Sammlungen von Vertragstypen außerhalb `*.g.dart` (EXT-002) |
| C-m2 | Minor | Multitool-Optionen haben Werte aus Datenlisten (Alphabete, Layouts, Telefonmodelle); statische `choices` reichen nicht | `md_tool_alphabet_values.dart`, `md_tool_keyboard_layout.dart`, `md_tool_vanity_multitap.dart` | `choices` als Provider (`List<Choice> Function()`) |
| C-m3 | Minor | Bestandsfehler, die das Konzept beseitigen muss, aber nicht erwähnt: geschluckte Fehler im Multitool (`catch (e) {}`) und im Parser (`coordinate_parser.dart:21`); lokalisierte Namen in Prefs | s. o.; ERR-005 | im How-to und in der Migration nennen |
| C-hinweis | positiv | Die Logik aller drei Fälle ist flutterfrei (`formats/*/logic`: 0 Treffer, `number_sequences/*/logic`: 0 Treffer für `flutter`/`material_ui`/`Prefs`/`i18n`). Ausnahme: `default_coord_getter.dart` liest `Prefs` | `Select-String` | Kern-Umzug mechanisch machbar (ARC-002) |

### 8.6 Urteil zum Codeabgleich

**Deckt das Konzept die drei realen Fälle ab? Teilweise.** Die **Struktur** passt in allen drei Fällen: ein Eintrag je Variante, generierte Sammlung, generische Darstellung. Keiner der drei Fälle braucht Art D (eigene UI); die Kopplung, die das Konzept beseitigen soll, ist im Code eindeutig belegt (7 / ≈ 8 / 4–5 Stellen je Erweiterung).

Die **Verträge** sind aber zu schmal für die realen Daten:
- **Koordinaten:** Untertypen, typisierte Teilfelder mit Hemisphäre, Formatter, Fokus-Sprung und Grenzen, Ellipsoid/Genauigkeit, Parse-Modi und Priorität fehlen.
- **Zahlenfolgen:** Iterator-Quelle, Monotonie, Grenzen je Bedienmuster und Asset-Pflicht für die Listen fehlen.
- **Multitool:** Optionsschema mit Defaults und Choices-Providern, Schlüsselmodus, `ToolOutput` inklusive Bild, Voreinstellungen und vor allem das **Instanzmodell** fehlen.

Mit diesen Feldern (§8.1–8.3) wird das Konzept baubar. Art D kann für alle drei Erweiterungspunkte entfallen; damit entschärft sich Blocker B1 bis zu einem echten Bedarfsfall.
