# 03 · Identität, Zustand, Persistenz, Tabs

Status: Entwurf (Runde 4) · Datum: 2026-12-01 · Betrifft: U2, U3, U4, P3

## 1. Identität und Modell

| ID | Regel | Bezug | Prüfweg |
|---|---|---|---|
| STATE-001 | `tool_id` und `field_id` sind Vertrag; Umbenennung MUSS einen Alias und eine Migration haben. | U2, A-08 | `migration_test.dart` |
| STATE-002 | Eingabewerte einer Tool-Seite MÜSSEN in `ToolForm` (App) liegen; `State`-Felder der Seite dürfen sie nicht halten. | U2, ADR-0004, ADR-0042 | Review, `tool_form_test.dart` |
| STATE-003 | `ToolForm` MUSS `values()` (Rohwerte für den Kern), `snapshot()` (Stand für Tab und Verlauf) und `hasInput` liefern; im Zielbild zusätzlich `preview`, `resultPreview` und `isPristine` (ui:APP-143). | U2, ADR-0004, ADR-0042 | `tool_form_test.dart` |
| STATE-004 | ENTFALLEN (Maintainer 2026-12-02: GC Wizard hat keine vertraulichen Eingabefelder; `FieldSpec.sensitive` entfällt). Geheimnisse der App (Tokens) laufen über `SecretStore` (STATE-024–028). | Q1 | – |
| STATE-005 | Ein Tool MUSS `ToolStateRepository` und `HistoryRepository` nur über den Host ansprechen. | U2 | `imports_test.dart` |

## 2. Records und Speicher

| ID | Regel | Bezug | Prüfweg |
|---|---|---|---|
| STATE-006 | Jeder Record MUSS `{"v": <int>, "data": …}` enthalten und einzeln unter einem Schlüssel liegen. | U4, ADR-0004 | `storage_test.dart` |
| STATE-007 | Ein Sammel-JSON aller Tool-Zustände ist unzulässig. | U2, ADR-0004 | `storage_test.dart` |
| STATE-008 | Schlüssel MÜSSEN dem Schema `v1/<bereich>/<id>` folgen (`settings`, `tool_state`, `history`, `tabs`, `favorites`, `recents`, `tool_data`, `usage`, `meta`); Familien nutzen `v1/<bereich>/<familie>/<member>`. Secrets liegen NICHT hier, sondern im `SecretStore` (STATE-026). | U4 | `storage_test.dart` |
| STATE-009 | Ein Record MUSS eine Größenprüfung haben; Tabs sind auf 20 × 16 KiB begrenzt. | U4, ST-111 | `storage_test.dart` |
| STATE-010 | Verlauf MUSS auf 1.000 Einträge **und** 512 KiB begrenzt werden (älteste zuerst, S-7); Pruning darf nie den letzten Eintrag löschen. | U4, S-7 | `history_test.dart` |
| STATE-011 | Unbekannte Schema-Versionen MÜSSEN in den Safe-Mode führen; der Speicher bleibt unverändert. | Q1, ADR-0004 | `migration_test.dart` |

## 3. Tabs und Verlauf

| ID | Regel | Bezug | Prüfweg |
|---|---|---|---|
| STATE-012 | Ein Tab MUSS einen Snapshot, `pristine`, `preview`, `resultPreview` und `touchedAt` führen. | U3, ST-101 | `tabs_test.dart` |
| STATE-013 | Tabs entstehen nur durch „In neuem Tab öffnen“ oder „Tab kopieren“; Tippen auf ein Tool öffnet keinen Tab. | U3, D16 | `tabs_test.dart` |
| STATE-014 | Zwei Tabs desselben Tools MÜSSEN unabhängig sein; Werte werden einmalig kopiert, nicht synchronisiert. | U3, Q-05 | `tabs_test.dart` |
| STATE-015 | Der Verlaufseintrag MUSS beim Verlassen oder Schließen entstehen, nicht bei jeder Eingabe. | U3, Q-05 | `tabs_test.dart` |
| STATE-016 | Eine volle Tab-Liste MUSS ablehnen und hinweisen; sie darf keinen Tab verdrängen. | U3, ST-105 | `tabs_test.dart` |

## 4. Migration und Verbote

| ID | Regel | Bezug | Prüfweg |
|---|---|---|---|
| STATE-017 | Die Altlasten (42 Pref-Schlüssel, Zwischenablage, Multitool-/Formel-/Kartenlisten) MÜSSEN migriert oder bewusst verworfen werden; jeder Schlüssel hat eine Zuordnung. | U4, P5 | `migration_test.dart` |
| STATE-018 | `provider`, `prefs` und `universal_html` MÜSSEN im Zielcode fehlen. | U4, D2 | `imports_test.dart` |
| STATE-019 | Im Safe-Mode darf kein Schreibzugriff erfolgen. | Q1, ARC-019 | `bootstrap_test.dart` |
| STATE-020 | Sicherung/Laden MUSS das versionierte Record-Format nutzen; ein unverschlüsselter Dump ist zulässig (A14). | U4 | `backup_test.dart` |
| STATE-021 | „Alle Daten löschen“ MUSS Einstellungen, Tool-Zustände, Verlauf, Tabs, Favoriten, Nutzungszähler, geteilte Daten und Zwischenablage entfernen; `SecretStore`-Werte werden gelöscht. | U4, ui:ST-233–236 | `privacy_test.dart` |
| STATE-022 | Beim Wechsel in `paused`, `hidden` oder `detached` MUSS der Host offene Änderungen schreiben (Flush); laufende Jobs werden nach JOB-015 behandelt. | U4, ui:ST-233–236 | `lifecycle_test.dart` |
| STATE-023 | Nutzungszähler (`v1/usage/<familie>/<member>` bzw. `<toolId>`: `count`, `lastUsed`) MÜSSEN geführt werden, damit „Häufig“ (`count`) und „Zuletzt“ (`lastUsed`) sortieren können; sie zählen nicht als Verlauf. | U4, ui:ST-D18 | `usage_test.dart` |
| STATE-024 | Geheime Werte (API-Schlüssel, Tokens) MÜSSEN als `SecretValue` behandelt werden: nie in Verlauf, Tab-Datei, Sicherung oder Log; Speicherung nur im RAM oder über einen OS-Keystore-Adapter. | Q1, U2 | `secret_test.dart` |
| STATE-025 | ENTFALLEN (Maintainer 2026-12-02: GC Wizard hat keine vertraulichen Eingabefelder). Der Verlauf speichert die Werte-Map unverändert. | Q1 | – |
| STATE-026 | Geheime Werte MÜSSEN über die Schnittstelle `SecretStore` (`read`/`write`/`delete`) laufen; der Kern kennt kein Plugin. Der Keystore-Adapter in der App (`flutter_secure_storage`, nur in einer Datei) MUSS vorhanden sein (Maintainer-Anforderung 2026-12-02, ersetzt „erst mit dem ersten Tool“). | Q1, Q4, ADR-0037, ADR-0042 | Review |
| STATE-027 | Tokens MÜSSEN klassifiziert sein: öffentlicher Client-Token (restringiert, Build-Konfiguration) oder geheimer Wert (Keystore, nie Repo/Log/Link/Verlauf). | Q1, P4, ADR-0037 | Review, `secret_test.dart` |
| STATE-028 | Im Web ist Keystore-Speicherung Best Effort (WebCrypto + localStorage); die UI MUSS das kennzeichnen, und geheime Werte DÜRFEN nur auf ausdrückliche Nutzeraktion gespeichert werden. | Q1, P4, ADR-0037 | `web_secret_test.dart` |
| STATE-029 | Geteilte Nutzerdaten (z. B. eigene Alphabete) MÜSSEN unter `v1/tool_data/shared/<art>` liegen, nicht in Tool-Einstellungen; sie sind toolübergreifend lesbar und migrierbar. | U4, ui:06 ST-127 | `shared_data_test.dart` |
| STATE-030 | Die Zwischenablage MUSS Grenzen haben (max. Einträge, Aufbewahrungstage; Standard 10/7 (UI-Spec)) und beim Pruning die ältesten entfernen. | U4, ui:06 ST-133 | `clipboard_test.dart` |
| STATE-031 | Bei Familien MÜSSEN Favoriten, „Zuletzt“, Nutzungszähler und Verlauf den Verbund `<familie>/<member>` als ID verwenden, damit die 185 alten Mitglieds-Einträge migrierbar bleiben. | U2/U4, EXT-031 | `family_state_test.dart` |
| STATE-032 | Tab-Zustand (Vorschau, offene Tabs, aktiver Tab, Persistenz) MUSS in einem eigenen Controller außerhalb des Widget-Baums liegen; der Host ist reine Darstellung. | U3, ADR-0038 | `tabs_controller_test.dart`, Review |
| STATE-033 | Ein Tab MUSS über seine stabile ID adressiert werden (Snapshot, Schließen, Auswahl); Rückrufe mit Listenindex sind unzulässig. Ein Snapshot für eine unbekannte oder geschlossene ID MUSS wirkungslos sein. | U3, ADR-0041 | `tabs_controller_test.dart`, `tabs_close_regression_test.dart` |
| STATE-034 | Favoriten MÜSSEN eine **Menge** von Tool-IDs unter `v1/favorites` sein, ohne eigene Reihenfolge (ui:ST-121, D17); angezeigt wird alphabetisch nach Titel. Stern, Favoritenseite und Rahmen lesen dieselbe Quelle (`FavoritesStore`). Unbekannte IDs werden übersprungen, nicht gelöscht. | U2, U4, ui:APP-1, ui:ST-121 | `app_test.dart` (Favorit) |
| STATE-035 | Das Standard-Koordinatenformat aus den Einstellungen MUSS gelten, wenn ein Tool ohne gespeichertes `format` geöffnet wird; ein gespeicherter Wert hat Vorrang. | U4, ui:D2.1 | `app_test.dart`, `tool_form_test.dart` |
| STATE-036 | Nach einem Neustart MÜSSEN die Tabs geladen sein, wenn `restore_tabs` an ist (Standard), sonst startet die Tab-Liste leer; angezeigt wird keiner. Die App beginnt auf dem Ziel aus „Beim Start“ (Startseite, zuletzt besuchtes Ziel oder festes Ziel; Standard Startseite). Eine Vorschau (Tool ohne Tab) überlebt den Neustart nicht. | U3, ui:ST-113, ui:APP-167, DELTA-037 | `app_test.dart` (Neustart); Einstellungen im Prototyp nicht umgesetzt |
| STATE-037 | „Tab kopieren“ MUSS die Kopie direkt hinter dem Original anlegen und die angezeigte Seite stehen lassen; aus der Vorschau entsteht ein neuer Tab am Ende, der angezeigt wird. Eine volle Liste (20) lehnt mit Hinweis ab. | U3, ui:APP-139, STATE-016 | `app_test.dart`, `tabs_controller_test.dart` |
| STATE-038 | Verlauf und Nutzungszähler MÜSSEN `v1/history/index` + `v1/history/<id>` bzw. `v1/usage/<toolId>` mit Umschlag `{v, data}` nutzen; kaputte Datensätze werden übersprungen, nie mit erfundenen Werten gefüllt. Bei App-Pause entsteht kein Verlaufseintrag, nur der Tab-Stand wird gesichert. | U4, STATE-006/008/010, ui:ST-68, ERR-004 | `history_test.dart` |
| STATE-039 | Die **App-Zwischenablage** MUSS ein Kern-Dienst (`ClipboardService`, reines Dart) sein: Einträge `{id, text, created}` neueste zuerst unter `v1/tool_data/clipboard` mit Umschlag `{v, data}`, höchstens 10 Einträge und 7 Tage (STATE-030), Text auf 20 KB gekürzt, doppelter Text rückt nach vorn statt sich zu wiederholen, der neueste Eintrag bleibt immer. Jeder Kopierknopf (`GcwResult`) MUSS in System- **und** App-Zwischenablage schreiben; die Systemzwischenablage wird nie gespeichert. | U4, ui:ST-131–137, D7 | `clipboard_test.dart`, `ui_kit_test.dart` |
| STATE-038 | Verlauf und Nutzungszähler MÜSSEN `v1/history/index` + `v1/history/<id>` bzw. `v1/usage/<toolId>` mit Umschlag `{v, data}` nutzen; kaputte Datensätze werden übersprungen, nie mit erfundenen Werten gefüllt. Bei App-Pause entsteht kein Verlaufseintrag, nur der Tab-Stand wird gesichert. | U4, STATE-006/008/010, ui:ST-68, ERR-004 | `history_test.dart` |
