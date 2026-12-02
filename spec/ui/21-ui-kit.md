# 21 · UI-Kit

Status: Entwurf (Runde 5.0) · Datum: 2026-12-01 · Betrifft: U1, U6, Q2

| ID | Regel | UI-Quelle | Prüfweg |
|---|---|---|---|
| UIX-KIT-001 | Tool-Views MÜSSEN ausschließlich `ui_kit`-Widgets (`Gcw*`) verwenden; direkte Material-Widgets sind unzulässig. | 04 §1, UI-006 | `imports_test.dart` |
| UIX-KIT-002 | Jedes öffentliche Widget liegt in einer Datei, heißt `Gcw…`, liegt unter `lib/ui_kit/<kategorie>/` und wird im Barrel exportiert. | 04 §1.1, ARC-30 | `ui_kit_test.dart` |
| UIX-KIT-003 | Eingabebausteine MÜSSEN an `ToolField` gebunden sein; der Zustand liegt im Modell, nicht im Widget. | 04 §1.2, STATE-002 | `widget_test.dart` |
| UIX-KIT-004 | Standardparameter (Titel, Wert, `onChanged`, `notitle`) MÜSSEN eingehalten werden; Layout kommt aus `GcwLayout`-Tokens, nicht aus `Expanded(flex:)` im Tool. | 04 §1.3, UI-010 | Review |
| UIX-KIT-005 | Tippziele MÜSSEN mindestens 48 dp groß sein; Semantik-Labels sind Pflicht. | 04 §1.4/1.7, UI-015 | `a11y_test.dart` |
| UIX-KIT-006 | Schrift/Farbe/Abstände kommen aus Theme/Tokens, nicht aus dem Widget. | 04 §1.5, UIX-THM | Review |
| UIX-KIT-007 | Web-Verhalten (Fokus, Hover, Tastatur) MUSS dem Desktop-Standard folgen. | 04 §1.6 | `web_test.dart` |
| UIX-KIT-008 | Zustände (leer, laden, Fehler, deaktiviert) MÜSSEN sichtbar und konsistent sein. | 04 §1.8, ERR-006 | `widget_test.dart` |
| UIX-KIT-009 | `style: auto` MUSS die Steuerelement-Art nach Konfiguration wählen; Abweichungen brauchen `// GCW-STYLE`. | 04 §1.9, A6 | Review |
| UIX-KIT-010 | Eingabe-/Ausgabewidgets MÜSSEN die App-Zwischenablage anbieten. | 04 §1.12, D7 | `widget_test.dart` |
| UIX-KIT-011 | Jeder Baustein MUSS einen Widget-Test haben; kritische Bausteine zusätzlich einen Golden-Test. | 04 §1.13, TEST-012 | `flutter test` |
| UIX-KIT-012 | Fähigkeitsstufen (`requires`/`optional`) MÜSSEN im `ui_kit`/Rahmen behandelt werden, nie im Tool. | 04 §1.11, A4 | `capability_test.dart` |
| UIX-KIT-013 | Die 61 Bausteine und ihre Ablösungen sind im UI-Katalog dokumentiert; neue Bausteine brauchen einen Eintrag. | 04 §2, 04a | Review |
| UIX-KIT-014 | Im Web MÜSSEN Kontextmenü-Sperre und der Eintrag „Zwischenablage …“ über den Plattformadapter (`*_web.dart`) laufen; Tool-Views enthalten keine Web-Sonderfälle. | 08 WEB-81–83, ARC-013 | `web_test.dart` |
| UIX-KIT-015 | Jede Feldart (`FieldKind`, sealed) MUSS genau einen Renderer haben; die Auswahl MUSS ein `switch` ohne `default` in `buildField` sein, damit der Compiler fehlende Zweige meldet (präzisiert durch ADR-0041). Die Tool-Seite DARF Feld-Widgets nicht selbst kennen. Ein Test MUSS jeden Zweig bauen. | 04 ?1.2, UI-023 | `field_renderer_test.dart` |
