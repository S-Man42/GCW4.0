# 22 · App-Rahmen

Status: Entwurf (Runde 5.0) · Datum: 2026-12-01 · Betrifft: U1, U3, P3, P4

| ID | Regel | UI-Quelle | Prüfweg |
|---|---|---|---|
| UIX-APP-001 | Der Rahmen MUSS `WindowClass` (`compact`/`medium`/`expanded`) verwenden; eine View je Tool. | 05 §1.1, UI-002 | `layout_test.dart` |
| UIX-APP-002 | `compact` nutzt die untere Navigationsleiste, `medium`/`expanded` die Seitenleiste. | 05 §1.2/1.3 | `widget_frame_test.dart` |
| UIX-APP-003 | Die Seitenleiste MUSS im Tool sichtbar bleiben; Tool-Seiten liegen im Rahmen. | 05 §1, D24 | `widget_frame_test.dart` |
| UIX-APP-004 | Zurück/Routen MÜSSEN der UI-Spec folgen; der Tab-Zustand bleibt erhalten. | 05 §1.4, NAV-008 | `router_test.dart` |
| UIX-APP-005 | Der Erststart MUSS die Willkommensseite mit Profilwahl zeigen; kein automatisches „Erfahren“. | 05 §2, D4 | `app_test.dart` |
| UIX-APP-006 | „Neu hier“ MUSS die feste Startseite (Tipp, Einstiege, Kategorien) zeigen. | 05 §3.2, D19 | `app_test.dart` |
| UIX-APP-007 | „Erfahren“ MUSS konfigurierbare Blöcke (Aus/Liste/Kacheln, Reihenfolge, Länge) bieten. | 05 §3.3, D19 | `app_test.dart` |
| UIX-APP-008 | Die Spalte „Offene Tools“ gibt es nur in `expanded`; sie zeigt die offenen Tabs. | 05 §3.4, D24 | `widget_frame_test.dart` |
| UIX-APP-009 | Die Suche MUSS Titel, Beschreibung, Keywords und Synonyme über den Build-Index finden. | 05 §4, L10N-013 | `search_test.dart` |
| UIX-APP-010 | Werkzeuglisten MÜSSEN `GcwToolList` nutzen; Favoriten sind eine gefilterte Liste, keine eigene Reihenfolge. | 05 §5, D17 | `widget_test.dart` |
| UIX-APP-011 | Die Tool-Seite MUSS Kopf, Aktionsleiste, Verlauf, Teilen/Info/Mehr und Tipp-Karte nach UI-Spec zeigen. | 05 §6 | `pumpTool` |
| UIX-APP-012 | Das Tool-Modul MUSS beim Öffnen nachgeladen werden (`deferred`), nicht im Startbundle. | 05 §6.8, D11 | `bundle_report` |
| UIX-APP-013 | Tabs entstehen nur auf Wunsch; die Tabs-Seite zeigt Stand, Vorschau und Schließen. | 05 §7, D16 | `tabs_test.dart` |
| UIX-APP-014 | Ein Tab-Wechsel bricht laufende Jobs ab; Eingaben bleiben. | 05 §7, NAV-011 | `tabs_test.dart` |
| UIX-APP-015 | Deep Links öffnen Tool + Felder; die Seitenleiste bleibt im Web sichtbar. | 05 §6, D10/D24 | `deeplink_test.dart` |
| UIX-APP-016 | Menüs/Sheets MÜSSEN die UI-Spec-Reihenfolge und 48-dp-Ziele einhalten. | 05 §6.4–6.6 | Golden/Review |
| UIX-APP-017 | Job-Tools MÜSSEN **eine** `GcwJobArea` inline nutzen (Zustände idle/running/done/failed, Abbruch → idle); tool-eigene Fortschrittsdialoge und `Navigator.pop` im `build()` sind unzulässig. | 05, ui:ERR-77–88, JOB-012/014 | `job_ui_test.dart` |
| UIX-APP-018 | ENTFALLEN (siehe UIX-APP-014): Tab-Wechsel kündigt das Abonnement. | 05 §7, JOB-015 | – |
| UIX-APP-019 | Schlägt `loadLibrary` fehl, MUSS die Seite einen Ladefehler mit „Erneut versuchen“ und Suche zeigen; ein Absturz oder leerer Bildschirm ist unzulässig. | 05/07 ERR-117–122 | `lazy_load_test.dart` |
| UIX-APP-020 | Während ein Tool-Modul lädt, MUSS ein Platzhalter (Skeleton/Spinner) erscheinen; ein Deeplink wartet auf das Modul. | 05 §6.8, P4 | `lazy_load_test.dart` |
| UIX-APP-021 | Werte an ein anderes Tool MÜSSEN als typisierter `ToolHandoff(toolId, fields)` übergeben werden, nicht als untypischer `extra`-Sack; Felder dürfen Listen und Koordinaten enthalten. | ui:TL-68, DELTA-026 | `handoff_test.dart` |
| UIX-APP-022 | Das Tool-Info-Sheet MUSS für exponierte Tools den REST-Pfad aus `server_catalog.g.dart` zeigen; für `omitted` einen Hinweis „nur in der App“. | ui:04 §6.8, BUILD-015 | `tool_info_test.dart` |
