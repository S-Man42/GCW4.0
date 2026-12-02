# 23 · Bildschirme und Dialoge

Status: Entwurf (Runde 5.0) · Datum: 2026-12-01 · Betrifft: U1, Q1

| ID | Regel | UI-Quelle | Prüfweg |
|---|---|---|---|
| UIX-SCR-001 | Die Willkommensseite MUSS Profilwahl, Sprachen (aktuell + Fallback) und Datenschutz-Hinweis zeigen. | 05 §2, D4 | `app_test.dart` |
| UIX-SCR-002 | Einstellungen MÜSSEN in Allgemein, Darstellung, Sprache, Koordinaten, Tools, Sichern/Laden gegliedert sein. | 05/06 | `settings_test.dart` |
| UIX-SCR-003 | Die Sprachwahl MUSS in den Einstellungen verfügbar sein und persistieren. | 02 §4, L10N-020 | `settings_test.dart` |
| UIX-SCR-004 | „Über“ MUSS Version, Maintainer, Lizenz, Quellen und Links nach UI-Spec zeigen. | 05 | `widget_test.dart` |
| UIX-SCR-005 | Lizenzen MÜSSEN als Liste mit Typ, Titel, Autor, Datum, Quelle und Genehmigung erscheinen. | 05, A8 | `widget_test.dart` |
| UIX-SCR-006 | Der Zwischenablage-Editor MUSS eine eigene Seite mit Einträgen, Löschen und Einfügen sein. | 05, D7/D13 | `widget_test.dart` |
| UIX-SCR-007 | 404/Unbekannt MUSS eine Suche und einen Weg zurück anbieten. | 05, NAV-005 | `router_test.dart` |
| UIX-SCR-008 | Leere Zustände MÜSSEN erklärt werden (keine leere Fläche ohne Hinweis). | 04 §1.8, ERR-006 | `widget_test.dart` |
| UIX-SCR-009 | Fehler-Dialoge MÜSSEN Titel, verständlichen Text und genau eine klare Aktion haben. | 07, ERR-006 | `widget_test.dart` |
| UIX-SCR-010 | Profilwechsel setzt die Startseite zurück; Rückfrage nur bei angepasster Startseite. | 05, A14 | `app_test.dart` |
| UIX-SCR-011 | Update-/Neuigkeiten-Dialoge erscheinen erst nach dem ersten Frame. | 05, ARC-020 | `bootstrap_test.dart` |
| UIX-SCR-012 | Alle Bildschirme MÜSSEN bei 360 dp und Textskala 3.0 ohne Überlauf funktionieren. | 05, UI-016 | `pumpTool` |
