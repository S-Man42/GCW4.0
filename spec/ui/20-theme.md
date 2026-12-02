# 20 · Theme, Farbe, Schrift, Maße

Status: Entwurf (Runde 5.0) · Datum: 2026-12-01 · Betrifft: U6, U1

| ID | Regel | UI-Quelle | Prüfweg |
|---|---|---|---|
| UIX-THM-001 | Hell und Dunkel MÜSSEN vollständig sein; die Systemvorgabe ist der Startzustand. | 02 §1, ARC-6 | `theme_test.dart` |
| UIX-THM-002 | Farben MÜSSEN aus `ColorScheme`/`GcwTokens` kommen; feste Farben nur für Daten mit `// GCW-DATA-COLOR`. | 02 §1, A13 | Lint/Review |
| UIX-THM-003 | Kontrast MUSS WCAG AA für Text und Fokus erfüllen; Auswahl/Fokus sind sichtbar. | 02 §1.3 | `a11y_test.dart` |
| UIX-THM-004 | Maße (Abstände, Radien, Icon-Größen) MÜSSEN aus `GcwMetrics` kommen. | 02 §2 | Review |
| UIX-THM-005 | Typografie MUSS aus dem `TextTheme`/den Gcw-Textrollen kommen; kein `fontFamily` im Tool. | 02 §3 | Review |
| UIX-THM-006 | Noto Sans (UI/Unicode-Fallback) und Courier Prime (Ergebnisse) MÜSSEN mitgeliefert werden; Roboto entfällt. | 02 §3.3, D6 | `assets_test.dart` |
| UIX-THM-007 | Textskala 3.0 MUSS ohne Überlauf funktionieren; 360 dp ist die kleinste Breite. | 02 §2, UI-016 | `pumpTool` |
| UIX-THM-008 | Ein `style:` mit anderem Wert als `auto` MUSS `// GCW-STYLE: <Grund>` tragen. | 02 §1, A6 | Lint/Review |
| UIX-THM-009 | Theme-/Token-Wechsel MUSS ohne Änderung an Tool-Ordnern möglich sein. | 02, U1 | `golden_test.dart` |
| UIX-THM-010 | Farb-/Maß-Tokens MÜSSEN zentral dokumentiert und getestet sein; Tool-Ordner enthalten keine Duplikate. | 02 | Review |
| UIX-THM-011 | Sprach-, Theme- und Schriftgrößenwechsel MÜSSEN **ad hoc ohne Neustart** wirken – auch in bereits geöffneten Tabs und Dialogen. | 02/06, Maintainer 2026-12-01 | `settings_live_test.dart` |
| UIX-THM-012 | Die Schriftgröße MUSS drei Stufen haben (`small` 0,875, `medium` 1,0, `large` 1,25), mit der Systemskala multipliziert und auf 0,8–3,0 begrenzt; kein Schieberegler; sofort wirksam, persistiert. | ui:THM-33/34, Maintainer 2026-12-01 | `settings_live_test.dart` |
