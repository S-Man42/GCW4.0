# Review R5 · C2: Bildprüfung `ui` und `widget`

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag · Datum: nicht erfasst (Sitzung R5) · Betrifft: HB-20, HB-05, Kapitel 06, 07, 08, 09, 50, 56
Ergänzt `c-handbuch.md` (dort 13 `ui`- und 3 `widget`-Bilder geprüft).

## 1. Umfang und Methode

| Kennzahl | Wert | Beleg |
|---|---|---|
| Referenzen `!shot/!shots/!wide [ui]` | 64 Stellen, 35 verschiedene Bilder | Skript über `handbuch/src/*.md` |
| Referenzen `[widget]` | 132 Stellen, 128 verschiedene Bilder (alle in `56-objektkatalog.md`) | dito |
| Dateien | `html/ui/img/screens/` 74 PNG (37 hell + 37 dunkel), `html/ui/img/widgets/` 256 PNG (128 + 128) | `Get-ChildItem` |
| Neu geöffnet (`read_file`, Hellvariante) | **22 `ui`** (alle bisher ungeprüften) + **54 `widget`** + 2 unreferenzierte `ui` = **78 Bilder** | siehe Tabellen |
| Nicht geöffnet | 74 `widget`-Bilder (nur Unterschrift gelesen), alle `.dark`-Dateien (nur Existenz) | – |

Hinweis zum Pfad: Die Bilder liegen unter `handbuch/html/ui/img/{screens,widgets}/`, nicht unter `handbuch/assets/img/{ui,widget}/` (dort nur `proto/`, 56 Dateien). Der Quelltext nutzt die Typen `ui` und `widget`, der Build kopiert sie nach `html/ui/img/`.

Verteilung der 54 `widget`-Bilder (Kapitel 56): Eingabe 15, Ausgabe/Anzeige 9, Rahmen/Overlays/Menüs 13, Listen/Karten/Kacheln 6, Spezial (Zeichnen, Brett, Karte, Formel) 11.

## 2. `ui`-Bilder (Zielbild, `screens/`) — 22 neu geprüft

| Datei | Kap:Zeile | Unterschrift (kurz) | Zu sehen | Passt? | Maßnahme |
|---|---|---|---|---|---|
| start-anpassen-sheet-handy | 06:41 | Sheet Startseite anpassen … und Länge | Sheet mit Griff, 5 Blockkarten (Zuletzt benutzt/Favoriten/Häufig/Was möchtest du lösen?/Kategorien) mit Aus/Liste/Kacheln; unten abgeschnitten | teilweise: „Länge“ nicht sichtbar (C2-08) | Bild höher/gescrollt aufnehmen oder „und Länge“ streichen |
| suche-leer-handy | 06:72 | Suche ohne Eingabe, Zuletzt benutzt und Zuletzt gesucht | Suchfeld mit Platzhalter, 3 Fortsetzen-Karten, 3 letzte Suchen | ja | – |
| suche-treffer-handy | 06:76, 50:487, 57:150 | Treffer im Namen | „code“, 4 Treffer, „Code“ hervorgehoben, Sterne | ja; 3 Verwendungen mit je gleicher Aussage | 50:487 oder 57:150 streichen (C2-10) |
| suche-treffer-stichwort-handy | 06:76, 50:487 | Treffer über ein Stichwort | „punkte“, 5 Treffer, „gefunden über „Punkte““ in Akzentfarbe | ja | – |
| tools-wurzel-handy | 06:136 | Tools-Wurzel mit Alle Tools und Kategorien | „Alle Tools (A–Z) 51“, 9 Kategorien mit Zähler; Summe 50 + Formelrechner = 51 stimmt | ja | – |
| symboltabellen-raster-handy | 06:140, 22:28 | Symboltabellen als Raster | Segment Liste/Raster, 10 Kacheln mit Einzelzeichen als Platzhalter (Morse = ein Strich, Tierkreis als Emoji), letzte Kachel unten abgeschnitten | ja, aber Kachelsymbole sind Platzhalter, nicht echte Symbole (siehe C2-11) | Kapitel 22 vermerken: „Symbolik schematisch“ |
| liste-alle-handy | 06:205, 57:46 | Alle Tools mit Buchstabengruppen | Suche, Chips, A–Z/Häufig/Zuletzt, „51 Einträge“, Gruppenkarten, A–Z-Leiste rechts | ja; Leiste klein (C2-13) | – |
| liste-alle-web | 06:205 | A–Z-Leiste und Detailpanel | 2560×1600: Seitenleiste, 3 Spalten, Leiste oben, rechts Detailpanel „Buchstabenwerte“ mit Öffnen/Fortsetzen/Neuer Tab | ja; Text bei Verkleinerung schwer lesbar (C2-13) | Ausschnitt 1280 px Breite zusätzlich oder statt |
| liste-zuletzt-handy | 06:218 | Sortierung Zuletzt mit Fortsetzen-Pille | Segment „Zuletzt“, 3 Karten mit Pillen, danach nie Benutzte (7-Segment, Affine) | ja | – |
| liste-optionen-sheet-handy | 06:222 | Optionen-Sheet … | Sheet „Caesar Chiffre“: Fortsetzen (Hallo Welt · vor 2 Std.), Leer öffnen, In neuem Tab, Aus Favoriten entfernen, Info und Handbuch | ja; Stern „entfernen“ als Umriss (C2-12) | – |
| favoriten-handy | 06:312 | Favoriten als normale Liste | „4 Einträge“, 4 Karten, Pillen | ja | – |
| liste-favoriten-chip-handy | 06:312 | Chip Favoriten in Alle Tools | Chip aktiv, „4 von 51 Einträgen“, Leiste B C M R | ja; doppelt zu favoriten-handy inhaltlich | – (bewusst zwei Wege) |
| sheet-info-handy | 07:136 | Info-Sheet … | Sheet „Caesar Chiffre“, Kategorie-Plakette, Beschreibung, Beispiel ABC → NOP, Handbuch öffnen (Online), Lizenzen | ja | – |
| sheet-mehr-handy | 07:136 | Mehr-Sheet mit vier Gruppenkarten | 4 Karten (Favorit / Tab-Aktionen / Handbuch+Lizenzen / „Alphabete verwalten“ tool-eigen) | ja | – |
| sheet-verlauf-handy | 07:533, 30:683, 57:152 | Verlauf-Sheet … | Zeilen „Khoor Zruog“ (gestern, 3) und „GC8XYZ Mystery“ (Mo, 5), „Verlauf löschen“ | ja; 2. Zeile zeigt Klartext-ähnlichen Text bei Verschiebung 5 (C2-11) | Beispiel „Ifqqt …“ o. ä. |
| zwischenablage-sheet-handy | 07:616 | Sheet Zwischenablage über einem Eingabefeld | Sheet, Bearbeiten…/Alle löschen, Geräteablage, 4 Einträge | ja; Daten passen nicht zum Editor-Bild (C2-03) | Daten angleichen |
| zwischenablage-editor-handy | 07:616 | Editor mit Hinweis auf die Obergrenzen, Speichern und Abbrechen | Hinweiskarte mit „(max_items)“ und „(keep_days)“, Editor mit „GC8XYZ Mystery …“ 14:32, 3 Einträge, „Alle löschen“ | ja; interne Schlüsselnamen im Nutzertext (C2-06) | Quelle melden (`ui-abgleich.md`) |
| sheet-teilen-qr-handy | 07:646 | Teilen als QR-Code mit dem Schalter Eingaben mitsenden | Segment QR-Code, QR, Schalter an, Link kopieren/Teilen | ja | – |
| tabs-leer-handy | 08:172 | Ohne Tabs: Leerkarte und Knopf Zu den Tools | „0 offene Tools“, gestrichelte Karte, Knopf; 85 % leere Fläche | ja | auf oberen Teil zuschneiden (C2-13) |
| menue-neu-handy | 08:380 | Hauptmenü im Profil Neu hier … | Sheet „GC Wizard“: Schalter Experten-Modus (aus), Einstellungen, Sichern und Laden, Handbuch, Changelog, Über, Mithelfen | ja | – |
| menue-erfahren-handy | 08:380, 08:428 | Hauptmenü im Profil Erfahren … | wie vorher, statt Experten-Modus „Startseite anpassen“ | ja; 08:428 meint danach „Einstellungen“, nächstes Bild zeigt aber Profil „Neu hier“ (C2-11) | – |
| einstellungen-sheet-handy | 08:428, 09:558 | Einstellungen-Sheet … / mit Darstellung und Schriftstufe | Profil-Segment (Neu hier aktiv), Schriftgröße (Mittel), „Weitere Einstellungen“: Allgemein, Koordinaten, Werkzeuge, Zwischenablage | teilweise: „Darstellung“ (09:558) nicht sichtbar, nur Schriftgröße | Unterschrift 09:558 ändern |
| **tool-neu-handy** (unreferenziert) | – | – | Tool Caesar leer: Tipp „Gib einen Text ein …“, Eingabe, Einstellungen, gestrichelter Leerzustand, Leiste Teilen/Verlauf/Tabs/Mehr | n. a. | in 07 (Leerzustand, Profil Neu hier) einbauen (C2-09) |
| **liste-suche-handy** (unreferenziert) | – | – | Suche „chiffre“ in der Liste, „8 von 51 Einträgen“, Treffer hervorgehoben, Leiste A B C P V | n. a. | in 06 (Listensuche) einbauen (C2-09) |

## 3. `widget`-Bilder (Kapitel 56) — 54 geprüft

Spalte „Zeile“ = Zeile der Referenz in `56-objektkatalog.md`. Alle Bilder haben eine eingebrannte Chip-Beschriftung (orange) mit Komponente und Zustand; die Lesbarkeit ist bei 760 px Breite durchweg gut.

### 3.1 Eingabe

| Datei | Zeile | Unterschrift (kurz) | Zu sehen | Passt? | Maßnahme |
|---|---|---|---|---|---|
| gcwtextinput-2 | 176 | Fehlerzustand … sowie ein schreibgeschütztes Feld | roter Rahmen, Morse mit „x“, Fehlertext; „Klartext“-Feld **ohne** Kopier-Symbol | teilweise: Chip „readOnly: kopierbar“, Kopierknopf fehlt (C2-05) | Bild korrigieren |
| gcwtextinput-3 | 176 | Kontextmenü mit „Zwischenablage…“ hinter „Einfügen“ | Menü Ausschneiden, Kopieren, Einfügen, **Zwischenablage…** (fett, Akzent), Alles auswählen | ja; Ausschneiden/Kopieren gleiches Symbol (C2-12) | – |
| gcwcodeeditor-1 | 207 | Handy: LUA mit Zeilennummern und Umbruch | 6 Zeilen Lua, farbig, Nummern | teilweise: Umbruch nicht erkennbar (C2-14) | langere Zeile einfügen |
| gcwlisteditor-3 | 229 | keyValue ab mittel: nebeneinander | Zeichen/Wert + „+“, 3 Zeilen A=1, B=2, Ä=27 | ja | – |
| gcwnumberinput-2 | 251 | Bereichsfehler, Einheit im Feld, Formatfehler | Jahr 2125 Fehler, Peilung 127,5 mit „°“ **unten rechts** in hohem Feld, Entfernung „12,x“ Fehler | ja; Feld 3-zeilig hoch, „°“ weit vom Wert (C2-13) | einzeiliges Feld aufnehmen |
| gcwpager-2 | 281 | Tippen auf die Mitte öffnet ein Sheet | Sheet „Zu Seite springen“, „Seite (1 bis 12)“, 7, Abbrechen/Springen | ja | – |
| gcwchoice-3 | 303 | Ab 13 Optionen: Suchfeld oben im Sheet | Sheet **„Zeitzone“**, Suche „g“, Treffer **Griechisch / Georgisch (Buchstaben)** | **nein**: Titel passt nicht zu Alphabeten (C2-01) | Titel „Alphabet“ |
| gcwalphabetchoice-1 | 332 | Eigenes Alphabet: Textfeld mit Festbreitenschrift | Auswahl „Eigenes Alphabet“, Feld mit 23 Buchstaben (ohne J, U, W) | ja | – |
| gcwswitch-2 | 354 | Checkbox in Mehrfachauswahl, deaktivierte Zeile mit Grund | 3 Checkboxen (x+y, x*y, x^y), Schalter „Zeitzone verwenden“ grau, Grund darunter | ja | – |
| gcwdatetimeinput-2 | 398 | Ungültiges Datum, Jahr 1 ohne Kalenderknopf, Zeitzone, Dauer | 31.2 mit Fehler „Der Monat hat nur 28 Tage“, Jahr 1, Zeitzone Europe/Berlin, Dauer 2 d 05 h 30 min | ja | – |
| gcwcolorinput-1 | 420 | Kompakt: Vorschau, Farbraum HSV, drei Schieber | Vorschau orange, Segment HEX/RGB/HSV, 3 Schieber 30°/87 %/90 % mit Zurück | ja | – |
| gcwfileinput-1 | 442 | Vor dem Laden / nach dem Laden | Knopf „Datei laden“ + „png, jpg“; Karte „cache-foto.jpg 1,8 MB · 3024×4032“, Entfernen | ja | – |
| gcwunitinput-3 | 464 | Bei großer Schrift steht die Einheit unter dem Feld | 12,5 und Auswahl „Meter (m)“ untereinander | ja (Schriftgröße nicht erkennbar) | – |
| gcwcoordinateinput-2 | 486 | Ungültige Länge: Fehlertext am Feld | Format Dezimalgrad, Breite 52,5206, Länge 413,409 rot, Text „zwischen −180° und 180°“ | ja | – |
| gcwkeypad-1 | 1724 | Tastenblock mit Pfeilen, Leerzeichen, Rücktaste | Textfeld „wwaasdd“, 4 Pfeile, Leerzeichen, Rücktaste | ja | – |

### 3.2 Ausgabe und Anzeige

| Datei | Zeile | Unterschrift (kurz) | Zu sehen | Passt? | Maßnahme |
|---|---|---|---|---|---|
| gcwresult-2 | 514 | sections: mehrere Blöcke, Kopierknopf je Block, dazu das Menü | Karte „Koordinate“: 3 Blöcke (DMM, DEG, UTM) mit Kopierknöpfen, Menü Alles kopieren/Als Datei exportieren | ja; Inhalt fast gleich zu gcwcoordinateoutput-1 (C2-10) | – |
| gcwtable-2 | 547 | 26 Zeilen, Filter „2“: „9 von 26 Einträgen“ | Filter „2“, 9 Zeilen B,L,T…Z, Zähler „9 von 26“, Menü Spalte kopieren | ja; 1470 px hoch (C2-13) | Menü neben Tabelle legen oder zuschneiden |
| gcwtable-3 | 547 | 5 Spalten bei 360 dp: waagerecht scrollbar, Kopfzeile scrollt mit | 3 Spalten sichtbar, „B…“ abgeschnitten, Scrollbalken | teilweise: „Kopfzeile scrollt mit“ im Standbild nicht belegt (C2-14) | – |
| gcwtext-1 | 579 | Die sieben Rollen: body, description, hint, mono, bold, link, error | **sechs** Rollen, `hint` fehlt | **nein** (C2-02) | Bild ergänzen oder „sechs“ |
| gcwnotice-1 | 601 | Die fünf Arten info, warning, error, success, tip | 5 Hinweise, Farbe + Symbol | ja; Tipp: „**Neu hier?Du** kannst …“ ohne Leerraum (C2-04) | Bild korrigieren |
| gcwimageview-1 | 623 | Bild mit Werkzeugleiste: Speichern, Teilen, Vollbild, In Tool öffnen | Bild „Stage 2 · 1200×800 px“, 4 runde Symbolknöpfe ohne Text | ja; Symbole ohne Beschriftung (C2-12) | Unterschrift mit Reihenfolge |
| gcwfilelist-1 | 645 | Dateien aus einem Archiv … Hinweis auf verborgene Daten | Bildvorschau karte.jpg, hinweis.txt, final.wav (Play), daten.bin, Info „versteckte Daten“ | ja | – |
| gcwaudioplayer-2 | 667 | Ohne Capability.audioOutput erscheint ein Hinweis | Warnkarte „Auf diesem Gerät ist keine Audioausgabe verfügbar“ | ja (239 px hoch, sehr knapp) | – |
| gcwexportpanel-1 | 689 | QR-Modus mit Speichern und Teilen | Segment Text/QR-Code, QR, Speichern/Teilen | ja; ähnlich sheet-teilen-qr | – |
| gcwcoordinateoutput-1 | 733, 1812 | Ein Block je Koordinatenformat … „In Karte öffnen“ | 3 Formate mit Kopierknopf, Knopf „In Karte öffnen“ | ja; 2× genutzt (C2-10) | zweite Stelle streichen |
| gcwtask-2 | 711 | Fehler in run: kompakte GcwErrorView | Rote Karte „Berechnung fehlgeschlagen“, „Erneut versuchen“ | ja | – |

### 3.3 Rahmen, Overlays, Menüs

| Datei | Zeile | Unterschrift (kurz) | Zu sehen | Passt? | Maßnahme |
|---|---|---|---|---|---|
| gcwerrorview-2 | 755 | compact: false füllt den Bereich | Große Karte, Symbol, „Datei konnte nicht gelesen werden“, Knopf | ja | – |
| gcwsection-1 | 835 | Überschrift mit Linie, Aktion rechts und reine Trennlinie | „Eingabe“ mit Linie, „Ergebnis“ + Kopiersymbol, Ergebniskarte mit eigenem Kopierknopf, `divider` | ja; zwei Kopierknöpfe im selben Block wirken doppelt | Aktion im Beispiel anders wählen |
| gcwsettings-1 | 857 | Eingeklappt mit Kurzfassung, ausgeklappt mit Feldern und „Zurücksetzen“ | „Optionen · Verschiebung 3 · Groß/klein beacht…“; ausgeklappt Stepper, Schalter, Zurücksetzen | ja | – |
| showgcwsheet-2 | 959 | Breit: zentrierter Dialog mit Schließen-Knopf | Dialog „Eintrag umbenennen“, ✕, Feld „Stage 2 · Morse“, Abbrechen/Übernehmen | ja; ✕ plus Abbrechen doppelt | – |
| showgcwconfirm-1 | 988 | Destruktive Rückfrage: Bestätigen in Fehlerfarbe | „Verlauf löschen?“, roter „Löschen“, Abbrechen | ja | – |
| showgcwerrorsnack-1 | 1054 | Ausnahme als Meldung: Farbe, Text, Aktion „Details“ | roter Snack „Ungültige Koordinate: Breite fehlt · Details“ | ja | – |
| gcwmenubutton-2 | 1076 | Breit: Popup-Menü am Knopf | Knopf ⋮, Popup Kopieren, Teilen, Exportieren, Verlauf löschen (rot) | ja; Teilen/Exportieren gleiches Symbol (C2-12) | – |
| gcwclipboardsheet-2 | 1098 | Web ohne Leserecht: Hinweis, App-Einträge nutzbar | Sheet mit Hinweis „Strg+V“, Geräteablage-Zeile, 1 Eintrag | ja | – |
| gcwtoolmenu-2 | 1120 | Breit: Popup, „Tab kopieren“ fehlt | Popup: Favoriten hinzufügen, In neuem Tab öffnen (+), Eingaben zurücksetzen, Handbuch, Lizenzen | ja; „+“ statt Tab-Symbol wie in sheet-mehr (C2-12) | – |
| gcwsharesheet-2 | 1164 | Segment „QR-Code“ auf heller Fläche, Eingaben aus | Teilen-Sheet, QR, Schalter aus | ja; ähnlich zu sheet-teilen-qr-handy (C2-10) | – |
| gcwhistorysheet-2 | 1186 | Web (expanded): Seitenpanel rechts im Tool | Eingabe/Ergebnis links, Panel „Verlauf · Caesar“ rechts mit 2 Einträgen | ja | – |
| gcwbutton-1 | 1214 | Die vier Stile sowie busy und deaktiviert | primary, tonal, outlined, text; busy „Berechne …“; deaktiviert blass | ja; Deaktiviert-Kontrast gering | – |
| gcwiconbutton-1 | 1246 | Standard, filled, tonal, selected, deaktiviert, Tooltip | 6 Knöpfe, Tooltip „Kopieren“ | ja | – |
| gcwactionbar-2 | 1290 | Web: vier Knöpfe im Tool-Kopf, „Verlauf“ gedrückt | Kopf „Caesar“, Teilen, Verlauf (aktiv), Tabs (3), Mehr | ja; Name „Caesar“ statt „Caesar Chiffre“ (C2-11) | – |

### 3.4 Listen, Karten, Kacheln

| Datei | Zeile | Unterschrift (kurz) | Zu sehen | Passt? | Maßnahme |
|---|---|---|---|---|---|
| gcwlistitem-1 | 1318 | Profil „Neu hier“ … darunter ein Suchtreffer „gefunden über“ | Caesar-Zeile mit Beispiel, Stern, Pille; Morsecode-Zeile (Beispiel unten **abgeschnitten**); Treffer „Caes|ar“ hervorgehoben | teilweise: Anschnitt (C2-07), Hervorhebung „Caes“ bei „Caesar“ | Zeile höher setzen |
| gcwgroupedlist-2 | 1349 | Ab 40 Einträgen Buchstabenleiste am Rand (Ausschnitt) | Gruppen A, B, C, Leiste A–Z rechts | ja; 1538 px hoch, wenig Inhalt (C2-13) | auf ~800 px kürzen |
| gcwreorderablelist-1 | 1371 | Karte je Block … mittlere Karte wird gezogen | 3 Karten mit Griff, Segment, mittlere mit Schatten und Rahmen | ja; Inhalt wie start-anpassen-sheet (C2-10) | – |
| gcwsessioncard-1 | 1437 | Tab-Karten mit Titel und ✕ … „Neuer Tab“ | 3 Karten, Titel „Morsec…“, „Koordin…“ abgeschnitten, Karte „Neuer Tab“ | ja; Titel abgeschnitten | breitere Aufnahme |
| gcwtile-2 | 1514 | Untertitel als Nutzungszähler oder „Fortsetzen“ | Kacheln „Caesar · 14×“ (Schloss), „Morsecode · Fortsetzen · Mo“ (Uhr-Symbol) | ja; Uhr-Symbol ersetzt Werkzeugsymbol (C2-11) | – |
| gcwtilegrid-2 | 1536 | Ab 600 dp: so viele Spalten, wie bei minTileWidth passen | 3 Spalten × 2 Zeilen, Kategorien | ja; Namen weichen von `tools-wurzel-handy` ab (C2-11) | – |

### 3.5 Spezial

| Datei | Zeile | Unterschrift (kurz) | Zu sehen | Passt? | Maßnahme |
|---|---|---|---|---|---|
| gcwzoompanel-1 | 1608 | Gezoomter Ausschnitt mit Zoomanzeige und Knöpfen | Landschaft 220 %, Knöpfe −, +, ⟲ rechts | ja | – |
| gcwtouchcanvas-1 | 1630 | Antippbare Siebensegmentanzeige | 2 Ziffern „21“; **linke Segmente der linken Ziffer am Bildrand abgeschnitten** | teilweise (C2-07) | Zeichenfläche mit Rand |
| gcwpainterview-1 | 1658 | Zeichnung im Seitenverhältnis von size, mit Zoomknöpfen, PNG-Export | Spirale, 150 %, −/+/⟲, „Als PNG speichern“ | ja | – |
| gcwpixelgrid-1 | 1680 | Raster als Eingabe, 16 × 10 | Pixelbild 16×10, „Zustand beim Ziehen: an“, Leeren, Größe | ja; Fußtext „GCW-DATA-COLOR“ (Fachbegriff ohne Erklärung) | – |
| gcwboardeditor-1 | 1702 | Sudoku-Brett mit 48-dp-Zellen, markierter Zelle, Ziffernblock im Sheet | 9×9 (Spalte 8–9 abgeschnitten, Scrollbalken), Zelle Z1/S6 markiert, Sheet „Zelle Zeile 1, Spalte 6“ | ja; 1536 px hoch | – |
| gcwelementgrid-1 | 1746 | Ausschnitt des Periodensystems: 18 Spalten, scrollbar, Zoomanzeige | H, Li–Cr farbig, Ti markiert, Scrollbalken, „Titan (Ti) · Ordnungszahl 22“, 100 % | ja; Farbbedeutung ohne Legende | – |
| formulatext-1 | 1768 | Formel mit Zahl, Operator, Variable, unterstrichener Fehlerstelle | `2*x+3*(y- ⟿ )=17` mit roter Wellenlinie, Fehlerkarte „Hinter „−“ fehlt ein Wert“ | ja | – |
| gcwmapview-1 | 1790 | Karte mit schwebenden Knöpfen, Maßstab, Quellenangabe, Punkt-Editor als Sheet | schematische Karte, 2 Marker, 3 Knöpfe, „200 m“, © OpenStreetMap, Sheet „Punkt bearbeiten“ P2 | ja | – |

## 4. Unreferenzierte und fehlende Dateien

Ergebnis (Skript, hell + `.dark`):

| Prüfung | Ergebnis |
|---|---|
| Referenz ohne Datei (`screens/`, `widgets/`, hell) | keine |
| Referenz ohne `.dark`-Datei | keine |
| Unreferenzierte PNG `screens/` | `liste-suche-handy` (+`.dark`), `tool-neu-handy` (+`.dark`) |
| Unreferenzierte PNG `widgets/` | keine (128 von 128 genutzt) |
| Unreferenzierte PNG `proto/` | keine (28 Motive, je hell + dunkel) |
| Rohe `<img>`-Tags in `src/*.md` | 0 |
| Mehrfach genutzte Widget-Bilder | `gcwerrorview-1` 3×, `gcwcoordinateinput-1` 2× (486, 1812), `gcwcoordinateoutput-1` 2× (733, 1812) |

## 5. Befunde

| ID | Schwere | Befund | Vorschlag |
|---|---|---|---|
| C2-01 | mittel | `gcwchoice-3` (56:303): Sheet-Titel „Zeitzone“, Optionen sind Alphabete (Griechisch, Georgisch). Aussage „ab 13 Optionen: Suchfeld“ bleibt richtig, das Bild widerspricht sich selbst. | Bild neu mit Titel „Alphabet“ (hell + dunkel). Quelle in `refactoring/ui/` ist read-only, in `ui-abgleich.md` melden. |
| C2-02 | mittel | `gcwtext-1` (56:579): Unterschrift nennt sieben Rollen inkl. `hint`, das Bild zeigt sechs. | Zeile `hint` ins Bild aufnehmen, sonst Unterschrift auf sechs und `hint` im Text erwähnen. |
| C2-03 | mittel | Zwischenablage-Daten widersprechen sich: Sheet (07:616) listet 14:32 „N 51° …“, 09:08 „Khoor Zruog“, 12.06. „GC8XYZ Mystery …“; im Editor ist „GC8XYZ Mystery“ der Eintrag von 14:32, die Liste darunter hat „Khoor Zruog“ 09:08. | Beide Bilder aus demselben Datensatz neu aufnehmen oder in der Unterschrift „Beispieldaten“ sagen. |
| C2-04 | mittel | `gcwnotice-1` (56:601), Tipp: „**Neu hier?**Du kannst …“ ohne Leerzeichen oder Umbruch. | Rendering im Gerüst korrigieren, Bild neu. |
| C2-05 | mittel | `gcwtextinput-2` (56:176): Chip „readOnly: kopierbar, ohne Einfügen und Löschen“, aber das Feld hat kein Kopier-Symbol. Das Bild belegt die Aussage nicht. | Kopierknopf zeigen oder Chip ändern. |
| C2-06 | niedrig | `zwischenablage-editor-handy`: Nutzertext enthält interne Schlüssel „(max_items)“, „(keep_days)“. | Text im Quelltool kürzen (Meldung an UI-Team); im Handbuch Unterschrift unverändert lassen. |
| C2-07 | mittel | Anschnitte: `gcwtouchcanvas-1` (56:1630) linke Segmente der linken Ziffer abgeschnitten, `gcwlistitem-1` (56:1318) Beispielzeile der 2. Zeile abgeschnitten. Wirkt wie Renderfehler. | Beide neu aufnehmen (Rand, Zeilenhöhe). |
| C2-08 | niedrig | `start-anpassen-sheet-handy` (06:41): Unterschrift nennt „und Länge“, das Bild endet bei „Kategorien“ ohne Längenwahl. | Unterschrift kürzen oder Bild verlängern. |
| C2-09 | mittel | Zwei fertige, unreferenzierte Bilder passen zu Text: `tool-neu-handy` (leerer Tool-Zustand, Profil Neu hier, Leiste Teilen/Verlauf/Tabs/Mehr) und `liste-suche-handy` (Listensuche, „8 von 51“). Kapitel 07 beschreibt Leerzustand und Tipp nur im Text, Kapitel 06 die Suche in der Liste nur mit `suche-*`. | `tool-neu-handy` in 07 (Abschnitt Leerzustand/Tipp) und `liste-suche-handy` in 06 (Abschnitt Liste, Suche) einbinden. Alternativ als unbenutzt aus dem Build nehmen. |
| C2-10 | niedrig | Wiederholungen: `suche-treffer-handy` 3×, `gcwerrorview-1` 3×, `gcwcoordinateinput-1`/`-output-1` je 2× (56). Fast gleiche Aussagen: `gcwresult-2` ↔ `gcwcoordinateoutput-1`, `gcwsharesheet-2` ↔ `sheet-teilen-qr-handy` ↔ `gcwexportpanel-1`, `gcwreorderablelist-1` ↔ `start-anpassen-sheet-handy`, `gcwhistorysheet-1` ↔ `sheet-verlauf-handy`. | Je Aussage ein Bild. In 56 die zweiten Vorkommen (1812, 807, 777) durch Verweis auf den ersten Abschnitt ersetzen (siehe C-02, C-21 im Kollegenbericht). |
| C2-11 | niedrig | Beispieldaten uneinheitlich: Widget-Bilder „Caesar“, „Bacon-Code“, „Alphabetwerte“, Kategorien „Rechner“, „Bilder“; Zielbilder „Caesar Chiffre“, „Bacon Chiffre“, „Buchstabenwerte“, „Formelrechner“, „Bilder und Dateien“. Verlauf-Zeile „GC8XYZ Mystery“ bei Verschiebung 5 sieht unverschlüsselt aus. `menue-erfahren-handy` → `einstellungen-sheet-handy` zeigt plötzlich Profil „Neu hier“. Kachel-Symbole in `symboltabellen-raster-handy` sind Platzhalter. `gcwtile-2` nutzt Uhr-Symbol statt Werkzeugsymbol. | Einmal Namensliste für Beispieldaten festlegen (z. B. die Namen der Zielbilder). In Kapitel 22 Hinweis „schematische Symbole“. |
| C2-12 | niedrig | Symbole mehrdeutig: `gcwmenubutton-2` Teilen und Exportieren gleiches Symbol; `gcwtextinput-3` Ausschneiden gleich Kopieren; `gcwtoolmenu-2` „+“ für „In neuem Tab öffnen“, `sheet-mehr-handy` Tab-Symbol; „Aus Favoriten entfernen“ mit Umriss-Stern; `gcwimageview-1` vier Symbole ohne Text. | In Unterschriften Reihenfolge der Symbole nennen; Symbolwahl an UI-Team melden (`ui-abgleich.md`). |
| C2-13 | niedrig | Lesbarkeit und Größe: `liste-alle-web` 2560×1600 (Text beim Verkleinern etwa 40 %, Leiste/Panel schwer lesbar); Buchstabenleisten in Handybildern ca. 12 px Schrift; viel Leerraum in `tabs-leer-handy` (85 %), `gcwgroupedlist-2` (1538 px), `gcwboardeditor-1` (1536 px), `gcwtable-2` (1470 px); `gcwnumberinput-2` Peilung mit „°“ weit unterhalb des Werts; Deaktiviert-Kontrast in `gcwbutton-1` gering. | Hochformate auf Inhalt zuschneiden (max. ca. 900 px), Web-Bild als 1280-px-Ausschnitt. Lightbox ist vorhanden, Unterschrift „Klicken zum Vergrößern“ genügt. Keine Pflicht für Deaktiviert-Kontrast (bewusst gedimmt). |
| C2-14 | niedrig | Unterschriften behaupten Verhalten, das ein Standbild nicht zeigt: `gcwcodeeditor-1` „Umbruch“, `gcwtable-3` „Kopfzeile scrollt mit“, `gcwunitinput-3` „bei großer Schrift“, `gcwpager`/`gcwtilegrid` Breitenregel. | Unterschrift auf das Sichtbare beschränken, Regel in den Text verschieben. |
| C2-15 | niedrig | Nicht geprüft: 74 `widget`-Bilder (nur Unterschrift gelesen), alle `.dark`-Dateien (nur Existenz). Dunkelkontrast, Rendering der Chips im Dunkelmodus unbekannt. | Stichprobe Dunkel (5 Bilder) durch Maintainer im Browser; Rest bei Neuaufnahmen mitprüfen. |

Zusammenfassung Schwere: hoch 0 · mittel 7 (C2-01, -02, -03, -04, -05, -07, -09) · niedrig 8.
Fehlende Bilder laut Text: keine zusätzlichen zu C-11 des Kollegenberichts (Fehlerdialog, Server, Deeplink, Tab-Übernahme, Varianten). Ergänzung: C2-09.
