# Architekturqualität – Vorprüfung Vollständigkeit (Claude Opus 5.5)

Hinweis: KI-unterstützter Review, nicht reviewt
Status: Entwurf · Datum: 2026-12-01 · Betrifft: alle

**Umfang**
- Arc-Spec: EXT-001–035, STATE-001–030, TOOL-001–035, ARC-028, UIX-APP-022, COMP-016.
- Handbuch: `handbuch/src/58-erweiterungen.md`.
- Prototyp: `prototype/packages/**` (Dateien bis 12:36).
- Abgleich mit der UI-Spec (`ui:06`, `ui:09`) und dem Altcode (`lib/tools/coords/_common/formats/*/logic`).

**Methode:** gezielte Lesungen und `Select-String`, nur lesend.

**Ergebnis vorab:** Teil 1 ergibt **„nein“**. Gemäß Auftrag endet die Prüfung nach Teil 1; die Abschnitte 2–5 entfallen.

## 1. Vollständigkeit

### 1.1 Seit dem letzten Bericht geschlossen

| Punkt | Beleg |
|---|---|
| Typisierte `parts`, Untertypen | EXT-022, EXT-023 |
| Parse-Modi „ganze Eingabe / Präfix“ | EXT-024 |
| Drei Sequenzquellen | EXT-025; EXT-014 verweist jetzt darauf |
| Asset-Pflicht | EXT-026 |
| Multitool | Optionsschema inkl. Schlüssel-/Alphabetmodus (EXT-027), `ToolOutput` (EXT-028), Instanzen (EXT-029), Presets und `order` (EXT-035) |
| Architekturtest gegen zentrale Listen | EXT-030 |
| Migrationstabelle | EXT-031 |
| Reihenfolge der Erweiterungspunkte | EXT-032, TOOL-035 |
| Familien-Deeplink und Suchtreffer | EXT-033, EXT-034 |
| Art D aus dem Kern entfernt | EXT-013/018–020 |
| Tool-Einstellungen im Tool-Ordner | TOOL-033 |
| Mitglieds-IDs, Aliase | TOOL-034 |
| Nutzungszähler | STATE-023 |
| Secrets | STATE-024/026–028 |
| Verlaufs-Privacy | STATE-025 |
| Geteilte Alphabete | STATE-029 |
| Grenzen der Zwischenablage | STATE-030 |
| Berechtigungen | ARC-028 |
| Tool-Info mit REST-Pfad | UIX-APP-022 |
| Dublette Multitool | COMP-016 ENTFALLEN |
| Handbuchkapitel 58 | `58-erweiterungen.md` (121 Zeilen, How-tos für Folge, Format, Decoder) |
| Prozess `prototype/` statt `mini/` | Q-22 dokumentiert die Maintainer-Freigabe (`offene-fragen.md:202–205`). AGENTS §2.6 muss der Maintainer selbst nachziehen |

### 1.2 Verbleibende Lücken – Spezifikation

| ID | Lücke | Beleg | Art |
|---|---|---|---|
| V-1 | **ADR-0037 fehlt.** Drei Regeln verweisen darauf (STATE-026/027/028). Damit fehlen die Abhängigkeitsprüfung nach 5.6 für `flutter_secure_storage` (Prototyp nutzt das Paket, `secret_store.dart:11`), die Optionen und die Web-Begründung | `Get-ChildItem adr -Filter ADR-003[7-9]*` = leer | **F** |
| V-2 | **STATE-008 vs. STATE-023/024.** STATE-008 schreibt die Bereichsliste abschließend vor (`settings, tool_state, history, tabs, favorites, recents, tool_data, meta`). STATE-023 nutzt `usage/<toolId>`, ohne `v1/`-Präfix und ohne Bereich. Für den `SecretStore` ist kein Schlüsselschema definiert | `spec/03-zustand.md` STATE-008, STATE-023 | **W** |
| V-3 | **STATE-030 widerspricht der UI-Spec ohne Delta.** Standard 100 Einträge / 30 Tage; ui:06 legt 10 / 7 fest, Bereich 1–50 bzw. 1–365. 100 liegt **außerhalb** des UI-Bereichs | STATE-030; `ui/doc/spec/06-zustand.md:189–190`, ST-133 | **W** |
| V-4 | **Familienmitglied ohne Registry-Eintrag ohne Delta.** TOOL-034/EXT-033 legen „Tool-ID bleibt `<familie>`, eigener Registry-Eintrag unzulässig“ fest. ui:TL-39/40 sagt: Jedes Mitglied hat eine eigene stabile ID und gehört in Gruppe/Kategorie wie in der Altapp. In `13-ui-delta.md` steht keine Zeile dazu (DELTA-016 verlangt sie) | TOOL-034, EXT-033; ui:09 TL-39/40; `13-ui-delta.md` (keine Familien-Zeile) | **W** |
| V-5 | **Favoriten, Zuletzt und Nutzung je Mitglied nicht modelliert.** STATE-023 zählt je `toolId`, Favoriten und Recents sind tool-bezogen (STATE-008). Heute gibt es 185 Mitglieds-Tools mit eigenem Favoriten- und Zählerstatus. Ohne `(toolId, memberId)` gehen die Favoriten der Altnutzer verloren; EXT-031 migriert nur IDs | STATE-023, STATE-008, EXT-031; `PREFERENCE_FAVORITES`, `TOOL_COUNT` | **F** |
| V-6 | TOOL-032 verlangt den generischen `SymbolTableView`, TOOL-028 kennt keinen passenden Body-Typ (7 Varianten). Welcher Body rendert Symboltabellen? | TOOL-028, TOOL-032 | W (Minor) |
| V-7 | EXT-023: „Format … trägt Ellipsoid/Genauigkeit“. Im Code sind das Parameter des Formatierens (`buildCoordinate(…, ellipsoid)`, `coordinates.dart:114 ff.`), keine Formateigenschaft. „API-Schlüssel“ als Koordinaten-Voreinstellung hat keinen Bestandsbezug (`apiKey` ist dort = `persistenceKey`, z. B. `utm/logic/utm.dart`) | EXT-023 | W (Minor) |
| V-8 | EXT-033 `/tool/<familie>/<member>` belegt dasselbe Pfadsegment wie `subRoutes` (NAV-002/019, TOOL-027). Die Kollisionsregel fehlt | EXT-033, NAV-019 | Minor |
| V-9 | Veraltete Bereiche: `zielbild.md:309` EXT-001–034 (Ist 035); `spec/README.md:31` TOOL-001–032 (Ist 035); `handbuch/README.md:15/22/28` ARC-001–027, STATE-001–022, EXT-001–01x | s. Beleg | Minor |
| V-10 | STATE-021 („Alle Daten löschen“) nennt weder Nutzungszähler, geteilte Daten, Zwischenablage noch `SecretStore` | STATE-021 | Minor |

### 1.3 Verbleibende Lücken – Prototyp (Demo der Spec)

| ID | Konzept | Stand | Beleg |
|---|---|---|---|
| P-1 | Koordinaten-`parts` | `CoordinatePart(id, labelKey, numeric: bool)`: **nicht** typisiert (Hemisphäre, Grenzen, Zeichensatz, Nachkommastellen, Fokus-Sprung fehlen). Keine Untertypen, Priorität, Exklusivität, Parse-Modi; `format` immer Dezimal | `gcw_core/lib/src/coords.dart:10–37` vs. EXT-022–024 |
| P-2 | Zahlenfolgen-Quellen | unverändert: `enum SequenceKind` + zentraler `switch`; EXT-025 nicht demonstriert | `sequence_family.dart:14–16` (Stand 10:49) |
| P-3 | Multitool | **Semantik falsch:** Als `FamilyBody` wird **ein** Decoder gewählt; im Bestand laufen **alle** konfigurierten Instanzen parallel auf die Eingabe (`multi_decoder_main.dart:170 ff.`). Die Liste `multiToolMembers` liegt zentral in `lib/src`, Mitglieder sind doppelt gepflegt (`multi_tool/definition.dart:10–13`). Es gibt `String → String` statt `ToolOutput`, keine Optionen, kein `keyMode`, keine Presets und keine Instanzen | `src/multitool.dart:8–20`; EXT-016/027–029/035, TOOL-020 |
| P-4 | Globaler Fehlerfang | nur `ErrorWidget.builder`; `FlutterError.onError` und `PlatformDispatcher.onError` fehlen | `gcw_app/lib/main.dart:22`; ERR-009 |
| P-5 | Verlauf | speichert weiterhin **nach jedem erfolgreichen Lauf** (`tool_page.dart:206–217`) statt beim Verlassen/Schließen (STATE-015). Ein JSON-Schlüssel `history.v1` (STATE-006/007); die Nutzungszähler ebenso (`usage.dart:12`). Sensible Felder werden entfernt (STATE-025 ✓) | `history.dart:53`, `usage.dart:12` |
| P-6 | Dokumentation | `prototype/README.md` steht weiter auf „Status: geplant“; `flutter_secure_storage` und `shared_preferences` ohne Prüfung nach 5.6 (AGENTS §7.5) | `prototype/README.md:4` |

Belegt sind im Prototyp: Deeplink-Parsing samt Anbindung (`deeplink.dart`, `tab_host.dart:67`, `deeplink_test.dart`), „In neuen Tab kopieren“ (`tab_host.dart:84`), Einstellungsseite mit „Nutzung zurücksetzen“, Sortierung „Häufig“ (`home_page.dart:65–91`), `SecretStore` mit Keystore- und RAM-Adapter (`secret_store.dart`), Architekturtests für Kern und Server (Importe ohne Flutter/App).

### 1.4 Urteil

**Vollständig: nein.**
- **Spezifikation:** 5 Lücken mit Gewicht: V-1 fehlendes ADR, V-2/V-3/V-4 Widersprüche ohne Delta, V-5 fehlendes Konzept für Favoriten/Nutzung je Mitglied. Dazu 5 Minor (V-6–V-10).
- **Prototyp:** demonstriert Multitool, Koordinaten-Teilfelder, Sequenzquellen, globalen Fehlerfang und Verlaufszeitpunkt **nicht** nach Spec (P-1–P-5).

Für Teil 2 genügt es, V-1 bis V-5 zu schließen. Die Prototyp-Punkte betreffen nur die Demo, nicht die Architekturbewertung.

## 2.–5. Architektururteil, Bewertung, Änderungsimpact, Top-5

**Entfällt** (Teil 1 = nein, gemäß Auftrag gestoppt).

## 6. Offene Punkte

| Nr. | Frage | Stand |
|---|---|---|
| N4 | ADR-0037 „Secrets“: Paket (`flutter_secure_storage`, Prüfung nach 5.6), Web-Best-Effort, Schlüsselschema | offen (V-1) |
| N5 | Bereich `usage` (und ggf. `secrets`) in STATE-008 aufnehmen oder STATE-023 umschlüsseln? | offen (V-2), Empfehlung: STATE-008 erweitern, Schlüssel `v1/usage/<toolId>[/<memberId>]` |
| N6 | Zwischenablage-Defaults: UI (10/7) übernehmen oder per DELTA abweichen? | offen (V-3), Empfehlung: UI-Werte |
| N7 | Familienmitglied als eigener Registry-Eintrag (ui:TL-40) oder nur `memberId` (TOOL-034)? Bei „nur `memberId`“: DELTA-Zeile + Favoriten/Zuletzt/Nutzung je `(toolId, memberId)` | offen (V-4/V-5) |
| N8 | Multitool-Semantik im Prototyp: „alle Instanzen gleichzeitig“ (Bestand) statt Einzelauswahl | offen (P-3) |
| F3, F6–F10, E4 | wie zuvor | offen |

Nach Schließen von V-1 bis V-5 kann Teil 2 (Architekturqualität) ohne erneute Vollprüfung folgen.
