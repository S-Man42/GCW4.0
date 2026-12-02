# Teil B · UI/UX (verbindliche Schicht)

Status: Entwurf (Runde 5.0, Spec-Merge) · Datum: 2026-12-01 · Betrifft: U1, U5, U6, U7, Q1, Q2, P3, P4

Dieser Teil führt die UI/UX-Spezifikation (`refactoring/ui/doc/spec/`) mit der Architektur zusammen.
Er ist **normativ**, dupliziert aber nicht die ~1.600 UI-Regeln: Die UI-Quelle bleibt der Detailkatalog
für Bausteine, Screens, Farben und Testrezepte; hier stehen die **verbindlichen Integrationsregeln**
für das Gesamtprojekt.

## Vorrang

1. **Teil A (Architektur, 01–14)** ist bei technischen Konflikten führend.
2. **Teil B (UI/UX)** ist bei sichtbarem Verhalten führend, soweit [`13-ui-delta.md`](../13-ui-delta.md) nichts anderes sagt.
3. **UI-Quelle** (`refactoring/ui/doc/spec/`, Prototyp) bleibt Detailkatalog; Abweichungen stehen in
   [`13-ui-delta.md`](../13-ui-delta.md).
4. IDs sind stabil: `UIX-…` hier, `THM/UI/APP/ST/ERR/WEB/TL/TST` in der UI-Quelle.

Wo eine UIX-Regel eine UI-Regel wiederholt, ist die **UI-Regel maßgeblich**; die UIX-Fassung dient der
Auffindbarkeit im Gesamtbuch und darf gekürzt werden. Technische Aussagen der UI-Spec gelten nur, soweit
[`../13-ui-delta.md`](../13-ui-delta.md) nichts anderes regelt.

## Kapitel

| Kapitel | Datei | Inhalt | UI-Quelle |
|---|---|---|---|
| Theme, Farbe, Schrift, Maße | [`20-theme.md`](20-theme.md) | Tokens, hell/dunkel, Typografie, Kontrast | 02 |
| UI-Kit | [`21-ui-kit.md`](21-ui-kit.md) | 61 Bausteine, Feldbindung, Zustände, A11y | 04, 04a |
| App-Rahmen | [`22-rahmen.md`](22-rahmen.md) | Navigation, Start, Suche, Listen, Tool-Seite, Tabs | 05 |
| Bildschirme | [`23-bildschirme.md`](23-bildschirme.md) | Willkommen, Einstellungen, Über, Lizenzen, 404 | 05, 06, 07 |
| UI-Tests | [`24-tests.md`](24-tests.md) | Harnisch, Goldens, Matrix, Screenshots | 10, 10a |
