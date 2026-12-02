# 50 · Bildschirme

Diese Seite zeigt jeden Bildschirm des App-Rahmens so, wie ihn die Nutzerin sieht, und erklärt Aufbau und Verhalten. Die Bilder folgen dem klickbaren Prototyp. Wo die Spezifikation vom Prototyp abweicht, zeigen die Bilder die Spezifikation: Tabs entstehen nur auf Wunsch, die Sortierung heißt "A–Z | Häufig | Zuletzt", der Teilen-Link lautet `https://gcwizard.net/tool/<id>?…`.

> **Achtung:** Die Namen, Zähler und Beispiele in den Bildern stammen aus der Auswahl von rund 50 Werkzeugen im Prototyp. Die echte App hat mehrere hundert Werkzeuge. Zahlen wie "51 Einträge" sind daher Beispielwerte. Maßgeblich sind die Regeln in `05-app-rahmen.md`.

Alle Bilder zeigen das Profil "Neu hier", außer wo "Erfahren" dabeisteht. Handy-Bilder sind 390 dp breit, Web-Bilder 1280 × 800 dp. Ausgewählte Bilder gibt es zusätzlich dunkel; die Farben sind in beiden Themes die Tokens aus `02-theme-schrift-sprache.md` §1.

Zwei Begriffe vorab. **Öffnen leer** heißt: Route `/tool/<id>` ohne `_tab` und ohne `_resume`, also Standardwerte und kein Tab. **Fortsetzen** heißt: Route `/tool/<id>?_resume=1`, also der zuletzt gespeicherte Stand, ebenfalls ohne Tab. Ein **Tab** entsteht nur durch "In neuem Tab öffnen" und "Tab kopieren".

Neu erzeugen lassen sich alle Bilder mit `C:\Python314\python.exe ui\doc\spec\tools\render_screen_images.py`. Das Skript liest den Prototyp, wendet die Abweichungen der Spezifikation im Speicher an und fotografiert jeden Zustand mit Chrome. Der Prototyp selbst bleibt unverändert.

**Wie jeder Bildschirm erklärt wird.** Zu jedem Bildschirm gehören drei Teile: das Bild mit Aufbau und Verhalten, die Tabelle "Welche Bausteine stecken darin" (mit Links in den Katalog, Seiten 41 bis 48) und die Tabelle "Was passiert bei …" (Auslöser, Wirkung, Zustand). Für die wichtigsten Seiten kommt eine kommentierte Code-Skizze dazu. Die Skizzen zeigen die Struktur der Seite. Signaturen von Bausteinen und Framework-Klassen sind die der Spezifikation. Klassen der Seiten selbst (zum Beispiel `StartPage`) sind Skizzen: ihre Namen und Parameter legt die Umsetzung fest, nicht die Spezifikation.

Wer wissen will, was hinter den Begriffen steckt: [WindowClass](12-tool-modell.md#windowclass) (Fensterklasse), [ToolRegistry](12-tool-modell.md#toolregistry) (Quelle aller Listen), [ToolEntry](12-tool-modell.md#toolentry) (Eintrag einer Zeile), [ToolHost](12-tool-modell.md#toolhost) (Lebenszyklus im Tool) und [ToolLoader](12-tool-modell.md#toolloader) (Laden des Moduls). Die Konzepte dahinter: [Eine UI für App und Web](10-konzepte.md#1-eine-ui-fur-app-und-web), [Profile und Startseite](11-konzepte-rahmen.md#9-profile-neu-hier-und-erfahren-und-die-startseite) und [Werkzeuglisten, Suche, Favoriten](11-konzepte-rahmen.md#10-werkzeuglisten-suche-favoriten).

## 1. Navigation

Die App hat vier Ziele: Start, Tools, Favoriten, Tabs. Welche Form die Navigation hat, entscheidet die Fensterklasse (`WindowClass`): unter 600 dp eine Leiste unten (`compact`), ab 600 dp eine Seitenleiste links (`medium`, `expanded`).

### 1.1 Handy: untere Leiste

![Untere Navigationsleiste mit Zählerkasten](img/screens/nav-handy-leiste.png "Untere Leiste: Das aktive Ziel trägt eine Akzentpille. Bei Tabs steht statt des Symbols ein Kasten mit der Zahl offener Tools.")

**Aufbau:** Vier Ziele, Symbol über Beschriftung. Das aktive Ziel ist fett und hat eine Pille hinter dem Symbol. Der Zählerkasten bei "Tabs" zeigt `TabsController.count`, auch bei 0.

**Verhalten:**
- Tippen auf ein Ziel öffnet dessen Wurzel, auch beim aktiven Ziel. Suchtext, Filter und Sortierung der verlassenen Seite sind danach weg.
- Die Leiste ist auf Start, Suche, Tools, Alle Tools, Kategorie, Gruppe, Favoriten und Tabs sichtbar. Im Tool, auf App-Seiten und auf der Willkommensseite fehlt sie.
- Die Suche hebt "Start" hervor, alle Listen unter "Tools" heben "Tools" hervor.

**Worauf achten:** Der Zähler und die Zahl in der Seitenleiste lesen dieselbe Quelle. Zeige nie zwei verschiedene Zahlen. Farbe allein trägt den Zustand nicht, deshalb gibt es Pille und Fettschrift.

Spezifikation: `05-app-rahmen.md` §1.1 und §1.2.

### 1.2 Web: Seitenleiste

![Seitenleiste im Web](img/screens/nav-web-seitenleiste.png "Seitenleiste mit Logo, vier Zielen, Zähler, Liste der offenen Tools (der angezeigte ist hervorgehoben) und Menü am unteren Rand.")

**Aufbau:** 248 dp breit. Oben Logo und Name, dann die vier Ziele. Das Ziel "Tabs" zeigt die Zahl rechts in der Zeile. Darunter folgt die Überschrift "OFFENE TOOLS" mit einer Zeile je Tab. Ganz unten, fest verankert, steht "Menü".

**Verhalten:**
- Tippen auf eine Tab-Zeile wechselt zu diesem Tab.
- "Menü" öffnet das Hauptmenü-Sheet.
- Die Seitenleiste bleibt auch im Tool sichtbar. Im Tool ist kein Ziel hervorgehoben, nur der angezeigte Tab in der Liste.

**Worauf achten:** Jede Zeile ist mindestens 48 dp hoch. Ein langer Toolname bricht nach höchstens zwei Zeilen um. Die Leiste fehlt nur auf der Willkommensseite.

Spezifikation: `05-app-rahmen.md` §1.3.

### 1.3 Navigation: Bausteine, Abläufe, Code

**Welche Bausteine stecken darin**

| Teil | Baustein oder Klasse | Hinweis |
|---|---|---|
| Rahmen um die Seiten | `AppFrame(location, child)` | wählt nach `WindowClass`: Seitenleiste oder nichts zusätzlich |
| Untere Leiste (`compact`) | Material `NavigationBar` im Rahmen | Zählerkasten aus `TabsController.count` |
| Seitenleiste (`medium`, `expanded`) | Spalte im `AppFrame` mit Logo, Zielen, Liste offener Tools | die Liste liest dieselbe Quelle wie die Karte "Offene Tools" |
| Zeile "Menü" | Zeile in der Seitenleiste, öffnet [showGcwSheet](44-katalog-dialoge.md#showgcwsheet) | Inhalt: [GcwMenuButton](44-katalog-dialoge.md#gcwmenubutton)-Gruppen, siehe Abschnitt 9.1 |
| Hervorgehobenes Ziel | `destinationOf(Uri location)` | `null` im Tool und auf App-Seiten |

**Was passiert bei …**

| Auslöser | Wirkung | Zustand danach |
|---|---|---|
| Tippen auf ein Ziel der Leiste | Wurzel des Ziels öffnet, auch beim aktiven Ziel | Suchtext, Filter, Sortierung der verlassenen Seite sind verworfen |
| Tippen auf eine Zeile unter "OFFENE TOOLS" | Wechsel zu `/tool/<id>?_tab=<tabId>` | `currentId` ist der Tab, der Zähler bleibt |
| Tippen auf "Menü" | Hauptmenü-Sheet öffnet | Seite dahinter unverändert |
| Fensterbreite wechselt über 600 dp | Leiste unten wird Seitenleiste links | Seite bleibt, Zustand der Liste bleibt |
| Ein Tool öffnet | Leiste unten verschwindet, im Web bleibt die Seitenleiste | kein Ziel hervorgehoben |
| Tab wird geöffnet oder geschlossen | Zähler in Leiste und Seitenleiste ändern sich gleichzeitig | beide lesen `TabsController` |

**Code-Skizze des Rahmens** (Signaturen von `AppDestination`, `destinationOf` und `AppFrame` aus `05-app-rahmen.md` §1.3):

```dart
// lib/app/shell.dart
enum AppDestination { start, tools, favorites, tabs }

/// Highlighted destination of a location; null for tool pages and app pages.
AppDestination? destinationOf(Uri location);

/// ShellRoute builder: sidebar on medium/expanded, nothing extra on compact.
class AppFrame extends StatelessWidget {
  const AppFrame({super.key, required this.location, required this.child});
  final Uri location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final windowClass = windowClassOf(context);                 // compact < 600 dp <= medium < 1100 dp <= expanded
    final active = destinationOf(location);                     // which of the four destinations is highlighted
    final tabs = TabsScope.of(context);                         // one source for every counter (06-zustand.md §9)

    return switch (windowClass) {
      // Phone: page on top, bottom bar below. The bar is hidden by the pages that must not show it
      // (tool page, app pages, welcome page): they are not routes of this frame or return no destination.
      WindowClass.compact => Column(children: [
          Expanded(child: child),
          if (active != null) _BottomBar(active: active, tabCount: tabs.count),   // key 'tabs_count' on the counter
        ]),
      // Tablet and web: sidebar stays visible, also inside a tool.
      _ => Row(children: [
          _Sidebar(active: active, openTools: tabs.tabs),          // 248 dp wide, rows >= 48 dp
          Expanded(child: child),
        ]),
    };
  }
}
```

> **Achtung:** Die Seiten und die Leiste hören auf `TabsController` über [TabsScope](12-tool-modell.md#toolhost). Der Rahmen merkt sich keine eigene Zahl. Zwei Zähler, die sich unterscheiden, sind ein Fehler.

## 2. Willkommen

![Willkommensseite hell](img/screens/willkommen-handy.png "Willkommensseite (hell): Logo, Titel, zwei Auswahlkarten, Schalter und Knopf.")

**Aufbau:** Eine zentrierte, scrollbare Spalte (höchstens 480 dp): Logo (84 dp), Titel "Willkommen bei GC Wizard", Untertitel, die Karten "Neu hier" und "Erfahren", die Schalterzeile "Nie wieder anzeigen" und der Knopf "Los geht's".

**Verhalten:**
- Antippen einer Karte wählt sie. Genau eine ist gewählt, abwählen geht nicht.
- "Los geht's" ist der einzige Ausgang. Es setzt das Profil und die Startseitenblöcke dieses Profils und öffnet `/`. Es gibt kein "Überspringen" und keinen Zurück-Pfeil.
- Ist "Nie wieder anzeigen" an, merkt sich die App das dauerhaft. Sonst erscheint die Seite beim nächsten Start wieder.
- Links auf Tools umgehen die Seite.

**Worauf achten:** Die Seite ist eine Route außerhalb des Rahmens, kein Dialog. Es gibt weder Navigationsleiste noch Seitenleiste. Die Karten sind für Screenreader eine Auswahlgruppe mit Zustand "ausgewählt".

Spezifikation: `05-app-rahmen.md` §2.

### 2.1 Willkommen: Bausteine, Abläufe, Code

**Welche Bausteine stecken darin**

| Teil | Baustein | Hinweis |
|---|---|---|
| Karten "Neu hier" und "Erfahren" | [GcwChoiceCard](41-katalog-eingabe.md#gcwchoicecard) | beide teilen das Feld `profile`, genau eine ist gewählt |
| Zeile "Nie wieder anzeigen" | [GcwSwitch](41-katalog-eingabe.md#gcwswitch) | Feld `neverAgain`, Standard aus |
| Knopf "Los geht's" | [GcwButton](45-katalog-aktionen.md#gcwbutton) | einziger Ausgang |
| Modell | `WelcomeModel` (ein `ToolModel` mit zwei Feldern) | die Seite nutzt dasselbe Muster wie ein Tool, aber keinen `ToolHost` |

**Was passiert bei …**

| Auslöser | Wirkung | Zustand danach |
|---|---|---|
| Start der App, `needsWelcome` wahr | Route `/welcome` statt `/` | Profil "Neu hier" vorgewählt |
| Tippen auf eine Karte | `profile` ändert sich, Häkchen und Rahmen wechseln | genau eine Karte gewählt |
| "Los geht's" | setzt Profil und Standard-Blöcke des Profils, öffnet `/` | Sitzung gilt als erledigt |
| "Los geht's" bei "Nie wieder anzeigen" an | zusätzlich `AppMetaRepository.dismissWelcome(forever: true)` | Seite erscheint nie wieder |
| Link `/tool/<id>` beim ersten Start | Willkommensseite wird umgangen | `needsWelcome` bleibt unverändert |

**Code-Skizze** (Signatur von `WelcomeModel` und `WelcomePage` aus `05-app-rahmen.md` §2):

```dart
// lib/app/pages/welcome_page.dart
class WelcomeModel extends ToolModel {
  late final ToolField<Profile> profile;   // default Profile.newcomer
  late final ToolField<bool> neverAgain;   // default false
}
class WelcomePage extends StatefulWidget { const WelcomePage({super.key}); }

// Body of the page (sketch). One centered, scrollable column, at most 480 dp wide.
Widget buildWelcome(BuildContext context, WelcomeModel m) {
  final l = context.l10n;
  return Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: ListView(padding: const EdgeInsets.all(16), children: [
        const AppLogo(size: 84),                               // decorative, round, no semantics label
        Semantics(header: true, child: Text(l.welcomeTitle)),   // the heading is marked as a heading
        Text(l.welcomeSubtitle),
        // Both cards share ONE field: the card tells the field which value it selects.
        GcwChoiceCard<Profile>(field: m.profile, value: Profile.newcomer,
            title: l.welcomeNewcomerTitle, description: l.welcomeNewcomerText),
        GcwChoiceCard<Profile>(field: m.profile, value: Profile.expert,
            title: l.welcomeExpertTitle, description: l.welcomeExpertText),
        GcwSwitch(field: m.neverAgain, label: l.welcomeNeverAgain, helper: l.welcomeNeverAgainHelper),
        // The only exit: no skip, no back arrow.
        GcwButton(
          label: l.welcomeGo,
          style: GcwButtonStyle.primary,
          onPressed: () => finishWelcome(context, m),          // sets profile + home blocks, then go('/')
        ),
      ]),
    ),
  );
}
```

## 3. Startseite

Kopf und Suchfeld sind in beiden Profilen gleich: Logo, Titel "GC Wizard", Menü-Symbol, darunter das Feld "Werkzeug, Code oder Stichwort". Das Feld ist nur eine Schaltfläche in Feldoptik. Tippen öffnet die Suche, die Startseite nimmt selbst keine Eingabe an.

Auf jeder Zeile, Kachel und Karte, die ein Werkzeug darstellt, öffnen langes Drücken und Rechtsklick das Optionen-Sheet (Abschnitt 7.1). Tippen öffnet das Werkzeug leer, ohne Tab. Eine Ausnahme ist die Kachel in "Zuletzt benutzt": Sie setzt fort.

### 3.1 Profil "Neu hier"

![Startseite Neu hier, Handy](img/screens/start-neu-handy.png "Neu hier, Handy: Tipp-Karte, wischbare Reihe 'Beliebte Einstiege', Kategorien als Kacheln.")
![Startseite Neu hier, Web](img/screens/start-neu-web.png "Neu hier, Web: dieselben Teile, rechts die Karte 'Offene Tools'.")

**Aufbau:** Feste Seite, nicht konfigurierbar: Tipp-Karte ("Neu hier?"), "Beliebte Einstiege" und "Kategorien". Die Einstiege sind acht Karten aus `kPopularStarts` mit Toolname und einem Beispiel in Festbreitenschrift. Ist eine ID nicht in der Registry, entfällt ihre Karte. Die Kategorien sind sechs Kacheln mit "N Tools".

**Verhalten:** Die Karten-Reihe läuft auf dem Handy waagerecht bis zum Rand und ist wischbar. Im Web bricht sie um. "Alle ›" bei den Einstiegen öffnet Alle Tools, bei den Kategorien die Tools-Wurzel. Es gibt keinen Knopf "Startseite anpassen".

**Worauf achten:** Die Tipp-Karte lässt sich nicht wegklicken. "N Tools" zählt Werkzeuge mit `placement: catalog` ohne Auswahlseiten, einschließlich aller Untergruppen.

Spezifikation: `05-app-rahmen.md` §3.1 und §3.2.

### 3.2 Profil "Erfahren"

![Startseite Erfahren, Handy](img/screens/start-erfahren-handy.png "Erfahren, Handy: Blöcke 'Zuletzt benutzt' (Liste) und 'Favoriten' (Kacheln).")
![Startseite Erfahren, Web](img/screens/start-erfahren-web.png "Erfahren, Web: links die Blöcke, rechts die Karte 'Offene Tools' mit ✕ je Zeile und 'Alle schließen'.")

**Aufbau:** Die Blöcke aus `SettingsRepository.homeBlocks` in gespeicherter Reihenfolge. Es gibt fünf: `intents`, `recent`, `favs`, `freq`, `cats`, je mit Modus Aus, Liste oder Kacheln. Standard beim ersten Wechsel: Zuletzt benutzt als Liste, Favoriten und Häufig benutzt als Kacheln, die anderen aus. Am Ende steht der Knopf "Startseite anpassen". Im Web (`expanded`) steht rechts die Karte "Offene Tools" (22 em).

**Verhalten:**
- Eine Länge L (3 oder 5) gilt für alle Blöcke. Listen zeigen höchstens L Einträge, Kachelblöcke L + 1, damit zwei Spalten gerade enden. Im Bild stehen bei "Favoriten" vier Kacheln.
- "Zuletzt benutzt" zeigt die Pille "Fortsetzen · <wann>". Tippen darauf setzt fort, Tippen auf die Zeile öffnet leer.
- "Häufig benutzt" ist nach dem Nutzungszähler sortiert und zeigt in Kacheln "<n>×".
- In der Karte "Offene Tools" wechselt Tippen auf die Zeile zum Tab. ✕ schließt ihn ohne Rückfrage. "Alle schließen" schließt alle Tabs ohne Rückfrage.

**Worauf achten:** Ein Block ohne Einträge zeigt Überschrift und Leerkarte, ein Block im Modus "Aus" belegt keinen Platz. Auf `compact` und `medium` entfällt die Karte "Offene Tools"; Tabs erreicht man über das Ziel "Tabs".

Spezifikation: `05-app-rahmen.md` §3.3 und §3.4.

### 3.3 Startseite anpassen

![Sheet Startseite anpassen](img/screens/start-anpassen-sheet-handy.png "Sheet 'Startseite anpassen': eine Karte je Block mit Ziehgriff und drei Segmenten, dann die Länge der Blöcke.")

**Aufbau:** Hilfetext, eine Karte je Block (Ziehgriff 48 dp, Blockname, Segmente Aus, Liste, Kacheln), "Länge der Blöcke" (3 oder 5 Einträge) und der Knopf "Fertig".

**Verhalten:** Jede Änderung wirkt sofort auf die Startseite dahinter und wird sofort gespeichert. Ziehen am Griff verschiebt den Block. Mit Pfeil hoch und Pfeil runter geht es per Tastatur, der Fokus bleibt am Griff. "Fertig" schließt nur das Sheet. Im Web ist es ein Dialog.

**Worauf achten:** Die Seite gibt es nur im Profil "Erfahren". Ein Profilwechsel setzt Blöcke und Länge auf die Standardwerte des neuen Profils zurück. Wurde die Startseite angepasst, fragt die App vorher "Startseite zurücksetzen?".

Spezifikation: `05-app-rahmen.md` §3.5.

### 3.4 Startseite: Bausteine, Abläufe, Code je Profil

**Welche Bausteine stecken darin**

| Teil | Profil | Baustein | Hinweis |
|---|---|---|---|
| Suchfeld in Feldoptik | beide | [GcwSearchField](46-katalog-listen.md#gcwsearchfield) mit `readOnly: true` | Tippen ruft `onTap` und öffnet die Suche, keine Eingabe |
| "Beliebte Einstiege" | Neu hier | [GcwCardRail](46-katalog-listen.md#gcwcardrail) mit `GcwRailCard` | acht Karten aus `kPopularStarts`, Toolname und Beispiel in Festbreite |
| "Kategorien" | Neu hier | [GcwTileGrid](46-katalog-listen.md#gcwtilegrid) mit [GcwTile](46-katalog-listen.md#gcwtile) | Untertitel "N Tools" |
| Tipp-Karte | Neu hier | [GcwNotice](42-katalog-ausgabe.md#gcwnotice) | nicht wegklickbar |
| Block "Zuletzt benutzt" als Liste | Erfahren | [GcwListItem](46-katalog-listen.md#gcwlistitem) mit Pille "Fortsetzen" | `resumeWhen` und `onResume` |
| Block "Favoriten" als Kacheln | Erfahren | [GcwTileGrid](46-katalog-listen.md#gcwtilegrid) | Länge L + 1 |
| Block "Einstiege" | Erfahren | [GcwIntentRow](46-katalog-listen.md#gcwintentrow) | im Kachelmodus durch `GcwTile` ersetzt |
| Spalte "Offene Tools" | Erfahren, `expanded` | [GcwSessionCard](46-katalog-listen.md#gcwsessioncard) oder Zeilen mit ✕ | liest `TabsController.tabs` |
| Sheet "Startseite anpassen" | Erfahren | [showGcwSheet](44-katalog-dialoge.md#showgcwsheet), [GcwReorderableList](46-katalog-listen.md#gcwreorderablelist), [GcwChoice](41-katalog-eingabe.md#gcwchoice) | Segmente Aus, Liste, Kacheln |

**Was passiert bei …**

| Auslöser | Wirkung | Zustand danach |
|---|---|---|
| Tippen auf das Suchfeld | Route `/search` | Startseite bleibt darunter |
| Tippen auf eine Karte, Kachel oder Zeile | `/tool/<id>`, leer, ohne Tab | `tabs.count` unverändert |
| Tippen auf die Pille "Fortsetzen" (nur Erfahren) | `/tool/<id>?_resume=1`, ohne Tab | Tool zeigt den gespeicherten Stand |
| Langes Drücken oder Rechtsklick auf ein Werkzeug | Optionen-Sheet (Abschnitt 5.3) | Seite dahinter unverändert |
| Tippen auf "Alle ›" bei den Einstiegen | `/tools/all` | Sortierung A–Z |
| Tippen auf ✕ in "Offene Tools" | `TabsController.close(tabId)` ohne Rückfrage | Zähler sinkt um 1, nicht leerer Stand im Verlauf |
| Änderung im Sheet "Startseite anpassen" | `SettingsRepository.setHomeBlocks` | Startseite dahinter ändert sich sofort |
| Wechsel des Profils | Rückfrage, wenn angepasst; dann Standardblöcke des neuen Profils | `hasFixedHome` entscheidet über die Seite |

**Code-Skizze: eine Startseite, zwei Profile.** Das Profil entscheidet nur, welche Blöcke gebaut werden. Alle Zeilen öffnen dasselbe leere Tool (D16: Tippen legt keinen Tab an).

```dart
// lib/app/pages/start_page.dart (sketch)
class StartPage extends StatelessWidget {
  const StartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = SettingsScope.of(context);                 // SettingsRepository (06-zustand.md §6)
    final registry = ToolRegistry.instance;                     // entries only, no tool code is loaded

    return ListView(padding: const EdgeInsets.all(16), children: [
      const _StartHeader(),                                     // logo, title, menu icon
      // The field is only a button in field look: readOnly, one tap target, opens /search.
      GcwSearchField(
        query: ValueNotifier(''),                               // never typed into on this page
        hint: context.l10n.startSearchHint,
        readOnly: true,
        onTap: () => context.push('/search'),
      ),
      // Same page, two profiles: fixed home or configurable blocks.
      if (settings.hasFixedHome)
        ..._newcomerBlocks(context, registry)
      else
        for (final block in settings.homeBlocks)                // stored order is display order
          if (block.mode != BlockMode.off) _expertBlock(context, block),
    ]);
  }
}

List<Widget> _newcomerBlocks(BuildContext context, ToolRegistry registry) => [
      const _TipCard(),                                         // "Neu hier?" - cannot be dismissed
      _SectionTitle(context.l10n.startPopular),
      GcwCardRail(
        cards: [
          for (final start in kPopularStarts)                   // eight entries
            if (registry.byIdOrAlias(start.toolId) case final entry?)   // unknown id: the card is skipped
              GcwRailCard(
                title: entry.texts(context.l10n).title,
                snippet: start.example,                         // monospace, one line
                onTap: () => openToolEmpty(context, entry),     // /tool/<id>, no tab
                onLongPress: () => showToolOptionsSheet(context, entry),
                onSecondaryTap: () => showToolOptionsSheet(context, entry),
              ),
        ],
      ),
      _SectionTitle(context.l10n.startCategories),
      GcwTileGrid(children: [
        for (final category in kStartCategories)                // six tiles
          GcwTile(
            icon: category.icon,
            title: category.title(context.l10n),
            subtitle: context.l10n.startToolCount(category.count),   // "N Tools"
            onTap: () => context.push(Routes.category(category.toolCategory))   // /category/category_<snake_case>,
          ),
      ]),
    ];
```

`showToolOptionsSheet(BuildContext context, ToolEntry entry)` und `showCustomizeSheet(BuildContext context)` haben in `05-app-rahmen.md` §3.5 feste Signaturen.

## 4. Suche

### 4.1 Leere Suche

![Suche leer](img/screens/suche-leer-handy.png "Leeres Feld: 'Zuletzt benutzt' mit Pillen und 'Zuletzt gesucht' mit Uhr-Symbol.")

**Aufbau:** Das Feld steht oben, hat den Fokus und trägt rechts ein X. Darunter erscheinen "Zuletzt benutzt" (die drei neuesten Werkzeuge mit Pille "Fortsetzen · <wann>") und "Zuletzt gesucht" (höchstens fünf Begriffe).

**Verhalten:** Enter im Feld speichert den getrimmten, nicht leeren Begriff. Tippen auf einen Begriff trägt ihn ins Feld ein, der Cursor steht am Ende. X und Esc schließen die Suche und zeigen die Startseite. Ist ein Abschnitt leer, entfällt er samt Überschrift.

**Worauf achten:** Der Suchtext ist Ansichtszustand und wird nicht gespeichert, nur die Begriffe aus "Zuletzt gesucht".

Spezifikation: `05-app-rahmen.md` §4 (APP-65 bis APP-68).

### 4.2 Treffer

![Suche mit Treffern im Namen](img/screens/suche-treffer-handy.png "Suche 'code': Der Treffer im Namen ist in Akzentfarbe und fett hervorgehoben.")
![Suche mit Treffern über Stichwort](img/screens/suche-treffer-stichwort-handy.png "Suche 'punkte': Treffer über ein Stichwort oder ein Wort der Beschreibung zeigen 'gefunden über …'.")

**Aufbau:** Der Zähler "N Treffer" und darunter eine flache Karte ohne Gruppen und ohne Bedienleiste. Eine Zeile zeigt Name, Beschreibung, bei Stichwort- oder Beschreibungstreffern die Zeile "gefunden über „<Begriff>“", die Pille (mit gespeichertem Stand) und den Stern. Eine Beispielzeile gibt es nicht.

**Verhalten:**
- Rangfolge: erst Treffer im Namen, dann in einem Stichwort, dann in einem Wort der Beschreibung oder des Beispiels (mindestens drei Zeichen). Innerhalb eines Rangs gilt A–Z.
- Die Suche ignoriert Groß- und Kleinschreibung und Akzente und findet Teilstrings. Sie liefert nur Werkzeuge mit `placement: catalog`.
- Tippen öffnet leer, die Pille setzt fort, langes Drücken und Rechtsklick öffnen das Optionen-Sheet.
- Ohne Treffer steht "Keine Treffer für „<Suchtext>“." in einer Leerkarte.

**Worauf achten:** Die Liste aktualisiert sich nach höchstens 150 ms Pause. Die Trefferzahl wird als Live-Region angesagt.

Spezifikation: `05-app-rahmen.md` §4 (APP-69 bis APP-76).

### 4.3 Suche: Bausteine, Abläufe, Code

**Welche Bausteine stecken darin**

| Teil | Baustein | Hinweis |
|---|---|---|
| Feld mit X | [GcwSearchField](46-katalog-listen.md#gcwsearchfield) (`autofocus`, `onSubmitted`) | Eingabe wird um 150 ms entprellt, Normalisierung in `core/` |
| "Zuletzt benutzt" (leere Suche) | [GcwListItem](46-katalog-listen.md#gcwlistitem) mit Pille | die drei neuesten Werkzeuge |
| "Zuletzt gesucht" | Zeilen mit Uhr-Symbol | höchstens fünf Begriffe aus `SettingsRepository` |
| Treffer | [GcwToolList](46-katalog-listen.md#gcwtoollist) mit `fixedOrder: true`, `foundViaOf`, `highlight` | keine Bedienleiste, keine Gruppen, keine Chips |
| Trefferzahl | Zähler der Liste (`commonSearchHits`) | als Live-Region angesagt |
| Treffer-Quelle | `ToolRegistry.search(query, l)` und die Rangfolge der Seite | lädt keinen Tool-Code |

**Was passiert bei …**

| Auslöser | Wirkung | Zustand danach |
|---|---|---|
| Seite öffnet | Feld hat den Fokus, leerer Suchtext | "Zuletzt benutzt" und "Zuletzt gesucht" sichtbar |
| Tippen im Feld | nach höchstens 150 ms Pause neue Trefferliste | Suchtext nur als Ansichtszustand, nicht gespeichert |
| Enter | der getrimmte, nicht leere Begriff wird in "Zuletzt gesucht" gespeichert | Liste unverändert |
| Tippen auf einen früheren Begriff | Begriff steht im Feld, Cursor am Ende | Treffer erscheinen |
| Tippen auf einen Treffer | `/tool/<id>`, leer, ohne Tab | `tabs.count` unverändert |
| Pille "Fortsetzen" | `/tool/<id>?_resume=1` | Stand wird geladen |
| X im Feld oder Esc | Suche schließt, Startseite erscheint | Feld leer |
| Kein Treffer | Leerkarte "Keine Treffer für „<Suchtext>“." | Zähler zeigt 0 |

**Code-Skizze.** Die Suche trägt keinen eigenen Zustand außer dem Suchtext. Die Rangfolge (Name, Stichwort, Beschreibung) bildet die Seite aus den Einträgen. `foundViaOf` liefert die Zeile "gefunden über …".

```dart
// lib/app/pages/search_page.dart (sketch)
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _query = ValueNotifier<String>('');                     // view state only, never persisted
  @override
  void dispose() { _query.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final registry = ToolRegistry.instance;
    final settings = SettingsScope.of(context);
    return Column(children: [
      GcwSearchField(
        query: _query,
        hint: l.searchHint,
        autofocus: true,
        onSubmitted: settings.addRecentSearch,                   // saves the trimmed, non-empty term
      ),
      Expanded(
        child: ValueListenableBuilder<String>(
          valueListenable: _query,
          builder: (context, text, _) {
            if (text.trim().isEmpty) return const _RecentUsedAndSearched();   // empty search: two sections
            final hits = rankSearch(registry, text, l);          // List<ToolSearchHit>: entry, rank, foundVia
            return GcwToolList(
              entries: [for (final h in hits) h.entry],           // already in relevance order
              fixedOrder: true,                                   // keep the order, no groups, no chips
              highlight: text,                                    // bold accent for the hit in the name
              foundViaOf: (entry) => hits.firstWhere((h) => h.entry == entry).foundVia,
              profile: settings.profile,
              status: toolListStatus(context),                    // favourites, resume, usage counters
              onOpen: (e) => openToolEmpty(context, e),           // no tab
              onResume: (e) => openToolResume(context, e),        // ?_resume=1, no tab
              onOpenInNewTab: (e) => openToolInNewTab(context, e),
              onFavorite: (e, value) => FavoritesScope.of(context).set(e.id, value),
              emptyText: l.searchNoHits(text),
            );
          },
        ),
      ),
    ]);
  }
}
```

## 5. Werkzeuglisten

Alle Listen (Alle Tools, Kategorie, Gruppe, Symboltabellen, Favoriten) benutzen dieselbe Komponente `GcwToolList`. Die Seite liefert nur Einträge und Status. Suchfeld, Chips und Sortierung erscheinen erst, wenn die ungefilterte Liste mindestens 13 Einträge hat. Gruppen mit Buchstaben gibt es nur bei Sortierung A–Z und mindestens 13 Einträgen.

### 5.1 Tools-Wurzel

![Tools-Wurzel](img/screens/tools-wurzel-handy.png "Tools-Wurzel: 'Alle Tools (A–Z)' und je Kategorie eine Zeile mit Zähler.")

**Aufbau:** Titel "Tools" mit "<N> Einträge". Eine Karte mit "Alle Tools (A–Z)", der Abschnitt "Kategorien" und eine Karte mit einer Zeile je Kategorie (Symbol, Name, "N Tools", Chevron). Reihenfolge: Verschlüsselungen und Codes, Koordinaten, Symboltabellen, Wissenschaft und Technik, Bilder und Dateien, Spiele, Allgemeine Codelöser, Verschiedenes, danach "Formelrechner".

**Verhalten:** Tippen öffnet die Kategorieseite. "Formelrechner" hat keine Kategorieseite und keine Zahl. Die Zeile öffnet das Werkzeug `formulasolver` leer, ohne Tab. Die Wurzel hat keinen Zurück-Pfeil.

**Worauf achten:** Die Zähler ergeben zusammen die Zahl bei "Alle Tools". Im Web ist die Spalte höchstens 760 dp breit und zentriert.

Spezifikation: `05-app-rahmen.md` §5.1.

### 5.2 Alle Tools, Handy: die Serie

![Alle Tools A–Z hell](img/screens/liste-alle-handy.png "(a) Alle Tools, A–Z: Suchfeld, Chips, Sortierung, Zähler, Gruppenkarten mit Buchstabenkopf und Buchstabenleiste rechts.")

**Aufbau:** Von oben: Suchfeld "In dieser Liste suchen", Chips "Alle" und "★ Favoriten", Segmente "A–Z", "Häufig", "Zuletzt", Zähler "51 Einträge". Dann je Anfangsbuchstabe eine Gruppenkarte mit angeheftetem Kopf. Ab 40 Einträgen steht rechts eine Buchstabenleiste. Tippen darauf springt zur Gruppe.

**Verhalten:** Ä, Ö und Ü zählen als A, O und U. Einträge ohne lateinischen Anfangsbuchstaben, hier "7-Segment-Anzeige", stehen unter "#" am Ende. Eine Zeile zeigt Name, Beschreibung (bei "Neu hier" bis zu zwei Zeilen), das Beispiel in Festbreite, die Pille und den Stern. Stern und Pille sind eigene 48-dp-Ziele und öffnen das Werkzeug nicht.

**Worauf achten:** Sortierung, Filter und Suchtext gelten nur für diese Ansicht und verfallen beim Verlassen.

![Suche in der Liste](img/screens/liste-suche-handy.png "(b) Suche 'chiffre': Der Zähler zeigt '8 von 51 Einträgen', Treffer im Namen sind hervorgehoben.")

Die Suche in der Liste sucht in Name, Beschreibung und Stichworten. Das Feld bekommt den Akzentrahmen. Der Zähler wechselt zu "M von N Einträgen", sobald Suchtext oder Filter aktiv sind. Hier treffen auch Beschreibungen ("Spaltentausch-Chiffre"), nicht nur Namen.

![Chip Favoriten](img/screens/liste-favoriten-chip-handy.png "(c) Chip '★ Favoriten' aktiv: nur die vier Favoriten, Zähler '4 von 51 Einträgen'.")

Der Chip "★ Favoriten" blendet alle Nicht-Favoriten aus. Auf der Favoritenseite selbst gibt es die Chips nicht.

![Sortierung Häufig](img/screens/liste-haeufig-handy.png "(d) Sortierung 'Häufig': keine Gruppen, nach Nutzungszähler absteigend.")

"Häufig" sortiert nach Nutzungszähler absteigend, bei Gleichstand A–Z. Es gibt keine Gruppenköpfe und keine Buchstabenleiste.

![Sortierung Zuletzt](img/screens/liste-zuletzt-handy.png "(e) Sortierung 'Zuletzt': zuerst die zuletzt benutzten mit 'Fortsetzen · <wann>', danach nie benutzte in A–Z.")

"Zuletzt" sortiert nach dem Zeitpunkt der letzten Benutzung, neueste zuerst. Nie benutzte Werkzeuge folgen am Ende in A–Z. Die Pille zeigt den Zeitausdruck ("vor 2 Std.", "gestern", Wochentag).

**Worauf achten:** Der frühere Chip "↺ Zuletzt" des Prototyps entfällt. Die Sortierung ersetzt ihn (Abweichung 4 in §9 der Spezifikation).

Spezifikation: `05-app-rahmen.md` §5.4 (APP-90 bis APP-102).

### 5.3 Optionen-Sheet (langes Drücken)

![Optionen-Sheet hell](img/screens/liste-optionen-sheet-handy.png "(f) Langes Drücken auf 'Caesar Chiffre': Das Sheet liegt über der Liste.")

**Aufbau:** Der Toolname als Titel und zwei Gruppenkarten. Gruppe 1: "Fortsetzen" (Untertitel "<Vorschau der Eingabe> · <wann>", nur mit gespeichertem Stand), "Leer öffnen", "In neuem Tab öffnen" (Untertitel "Leer", nur wenn das Tool Tabs erlaubt). Gruppe 2: "Zu Favoriten hinzufügen" oder "Aus Favoriten entfernen" und "Info und Handbuch".

**Verhalten:**
- Auslöser: langes Drücken ab 550 ms, Rechtsklick, Kontexttaste. Ein langer Druck löst nach dem Loslassen kein Tippen aus.
- "Fortsetzen" öffnet mit `_resume=1` ohne Tab. "Leer öffnen" öffnet leer ohne Tab. "In neuem Tab öffnen" legt einen neuen leeren Tab an. "Info und Handbuch" öffnet das Info-Sheet. Diese Einträge schließen das Sheet.
- "Favorit" schaltet den Favoriten, lässt das Sheet offen und aktualisiert den Text der Zeile.

**Worauf achten:** Für Gruppen gibt es kein Optionen-Sheet. Screenreader bekommen dieselben Aktionen als benutzerdefinierte Semantik-Aktionen an der Zeile.

Spezifikation: `05-app-rahmen.md` §5.5 (APP-103 bis APP-106).

### 5.4 Alle Tools im Web

![Alle Tools im Web hell](img/screens/liste-alle-web.png "(g) Web: Seitenleiste, Suchfeld, Chips, Sortierung, A–Z-Leiste, Liste in Spalten, Detailpanel rechts.")

**Aufbau:** Links die Seitenleiste. In der Mitte Suchfeld, Chips, Sortierung, eine A–Z-Leiste mit allen Buchstaben und "#", der Zähler und die Gruppenkarten in bis zu drei Spalten. Rechts das Detailpanel (22 em).

**Verhalten:**
- Buchstaben ohne Eintrag sind gedimmt und nicht bedienbar. Klick auf einen Buchstaben springt zur Gruppe. Die A–Z-Leiste steht nur bei Sortierung A–Z.
- Das Detailpanel zeigt beim Überfahren (und beim Tastaturfokus) einer Zeile: Kategorie-Plakette, Stern, Name, Beschreibung, Beispiel und die Knöpfe "Öffnen", "Fortsetzen · <wann>" (nur mit Stand), "In neuem Tab öffnen". Im Bild ist "Buchstabenwerte" überfahren.
- Verlässt die Maus die Liste, bleibt der zuletzt überfahrene Eintrag stehen. Zu Beginn zeigt das Panel den ersten Eintrag.
- Ein Klick auf die Zeile öffnet das Werkzeug direkt, leer und ohne Tab.

**Worauf achten:** Das Panel gibt es nur auf `expanded`, nur bei mindestens 13 Einträgen und nie in der Kategorie "Symboltabellen". Auf `medium` fehlt es.

Spezifikation: `05-app-rahmen.md` §5.4 (APP-96) und §5.5 (APP-107, APP-108).

### 5.7 Werkzeuglisten: Bausteine, Abläufe, Code

**Welche Bausteine stecken darin**

| Teil | Baustein | Hinweis |
|---|---|---|
| Ganze Liste | [GcwToolList](46-katalog-listen.md#gcwtoollist) | eine Komponente für Alle Tools, Kategorie, Gruppe, Favoriten, Symboltabellen |
| Zeile | [GcwListItem](46-katalog-listen.md#gcwlistitem) | Name, Beschreibung, Beispiel, Pille, Stern |
| Suchfeld, Chips, Sortierung | [GcwSearchField](46-katalog-listen.md#gcwsearchfield), [GcwChipBar](46-katalog-listen.md#gcwchipbar), `SegmentedButton` | erst ab 13 Einträgen (`searchMinItems`) |
| Gruppen mit Buchstaben | [GcwGroupedList](46-katalog-listen.md#gcwgroupedlist) | nur A–Z und ab 13 Einträgen, Buchstabenleiste ab 40 |
| Optionen-Sheet | [showGcwSheet](44-katalog-dialoge.md#showgcwsheet) | Titel = Toolname, zwei Gruppenkarten |
| Symbolraster | [GcwTileGrid](46-katalog-listen.md#gcwtilegrid) | wenn `glyphOf` für alle Einträge gesetzt ist |
| Einträge | `ToolRegistry.byCategory`, `membersOf`, `tools` | liefern [ToolEntry](12-tool-modell.md#toolentry), laden keinen Tool-Code |

**Was passiert bei …**

| Auslöser | Wirkung | Zustand danach |
|---|---|---|
| Tippen auf eine Zeile | `onOpen`: `/tool/<id>`, leer | kein Tab, Position der Liste bleibt beim Zurück |
| Tippen auf die Pille | `onResume`: `/tool/<id>?_resume=1` | kein Tab |
| Tippen auf den Stern | `onFavorite(entry, !isFavorite)`, Hinweis "Zu Favoriten hinzugefügt" | Zeile zeigt gefüllten Stern, Tool wird nicht geöffnet |
| Langes Drücken, Rechtsklick, Kontexttaste | Optionen-Sheet (`tool_list_sheet`) | Sheet schließt bei allen Einträgen außer "Favorit" |
| "In neuem Tab öffnen" im Sheet | `TabsController.open(toolId)`, dann `/tool/<id>?_tab=<tabId>` | Zähler +1; bei Grenze Hinweis, keine Navigation |
| Wechsel der Sortierung | Liste baut neu, Gruppenköpfe nur bei A–Z | Wert nur als Ansichtszustand |
| Überfahren einer Zeile (Web, `expanded`) | Detailpanel zeigt den Eintrag | beim Verlassen bleibt der letzte Eintrag stehen |
| Eintrag lädt (Hover, Fokus, Web) | Modul wird vorgeladen | nur Favoriten und zuletzt benutzte im Leerlauf |

**Code-Skizze: eine Seite liefert Einträge und Status.** Alle Listen unterscheiden sich nur im Umfang der Einträge und in wenigen Schaltern. Die Seite ist dünn.

```dart
// lib/app/pages/tool_list_pages.dart (sketch). Signature of GcwToolList: 04-ui-kit.md §8.8
class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key, required this.categoryId});
  final String categoryId;                                       // e.g. category_cryptography

  @override
  Widget build(BuildContext context) {
    final registry = ToolRegistry.instance;
    // Members of a selection page (group or category), in the declared order. Unknown ids are skipped.
    final entries = registry.membersOf(categoryId).toList();
    final isSymbolTables = categoryId == 'category_symbol_tables';

    return GcwToolList(
      entries: entries,                                           // scope is applied, NOT sorted
      profile: SettingsScope.of(context).profile,                 // newcomer: 2-line text + example, expert: 1 line
      status: toolListStatus(context),                            // isFavorite, resume, usageCount, lastUsedAt
      onOpen: (e) => openToolEmpty(context, e),                   // leaves no tab behind
      onResume: (e) => openToolResume(context, e),
      onOpenInNewTab: (e) => openToolInNewTab(context, e),
      onFavorite: (e, value) => FavoritesScope.of(context).set(e.id, value),
      onInfo: (e) => showGcwToolInfo(context, e),                 // null would hide "Info und Handbuch"
      // A glyph for every entry switches on the List | Grid toggle (symbol tables).
      glyphOf: isSymbolTables ? (e) => symbolGlyphOf(e.id) : null,
      detailPanel: !isSymbolTables,                               // no detail panel in "Symboltabellen"
      categoryLabelOf: (e) => categoryName(context.l10n, e.category),
    );
  }
}

// Favourites: same widget, other scope and without chips
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final favs = FavoritesScope.of(context);
    return GcwToolList(
      entries: favs.entries,                                      // resolved with byIdOrAlias (old favourites keep working)
      showFilterChips: false,                                     // the page itself is the filter
      emptyText: context.l10n.commonFavoritesEmpty,
      profile: SettingsScope.of(context).profile,
      status: toolListStatus(context),
      onOpen: (e) => openToolEmpty(context, e),
      onResume: (e) => openToolResume(context, e),
      onOpenInNewTab: (e) => openToolInNewTab(context, e),
      onFavorite: (e, value) => favs.set(e.id, value),            // the row leaves the list immediately
    );
  }
}
```

> **Tipp:** Die Tests suchen Listen über Schlüssel: `tool_list`, `tool_row:<id>`, `resume_pill:<id>`, `tool_list_fav:<id>`, `tool_list_sheet_newtab`. Die vollständige Liste steht bei [GcwToolList](46-katalog-listen.md#gcwtoollist) (UI-381).

### 5.5 Favoriten

![Favoritenseite](img/screens/favoriten-handy.png "(h) Favoriten: dieselbe Liste, gefiltert. Keine Chips, kein Zurück-Pfeil.")

**Aufbau:** Titel "Favoriten", eine Karte mit den Favoriten. Bei weniger als 13 Einträgen gibt es keine Bedienleiste.

**Verhalten:** Der Stern entfernt den Favoriten, zeigt "Aus Favoriten entfernt" und nimmt die Zeile sofort aus der Liste. Ohne Favoriten steht dort "Noch keine Favoriten. Tippe bei einem Tool auf den Stern.". Es gibt keine eigene Reihenfolge und kein Ziehen.

**Worauf achten:** Favoriten sind dieselbe `GcwToolList`, kein eigener Widget-Typ.

Spezifikation: `05-app-rahmen.md` §5.3.

### 5.6 Symboltabellen

![Symboltabellen als Raster](img/screens/symboltabellen-raster-handy.png "Symboltabellen im Raster: quadratische Kacheln mit Zeichen und Namen, Zähler 'Einträge'.")

**Aufbau:** Eine Umschaltung "Liste | Raster" (Standard Raster). Das Raster zeigt Kacheln (Radius 16 dp) mit dem Zeichen der Tabelle und dem Namen: 3 Spalten auf dem Handy, im Web so viele wie bei mindestens 8 em Breite passen.

**Verhalten:** Tippen öffnet das Werkzeug leer. Fehlt das Zeichen in `tools/symbol_tables.csv`, zeigt die Kachel "◇". In dieser Kategorie gibt es auf `expanded` kein Detailpanel.

Spezifikation: `05-app-rahmen.md` §5.2 (APP-84, APP-85).

## 6. Tool-Seite

### 6.1 Handy

![Tool-Seite Caesar, hell](img/screens/tool-caesar-handy.png "Caesar auf dem Handy: Kopf mit Titel, Chevron und Stern; Segmente; Eingabe mit Einfügen- und Löschen-Knopf; zugeklappte Einstellungen; Ergebniskarte; Aktionsleiste unten.")
![Tool-Seite Caesar mit offenen Einstellungen](img/screens/tool-caesar-einstellungen-handy.png "Die Einstellungen sind aufgeklappt: Alphabet und Verschiebung.")

**Aufbau:**
- *Kopf:* Zurück-Pfeil, Toolname (fett, bis zu zwei Zeilen) mit Chevron, rechts der Stern. Tippen auf Titel oder Chevron öffnet das Info-Sheet.
- *Inhalt:* Segmente für den Modus, das Eingabefeld mit Einfügen- und Löschen-Knopf (je 48 dp), die einklappbare Karte "Einstellungen" mit Kurzfassung in der Kopfzeile ("Deutsch · 3") und die Ergebniskarte mit Kopierknopf.
- *Aktionsleiste unten:* "Teilen", "Verlauf", "Tabs" (mit Zählerkasten), "Mehr". Kein Ziel entfällt.

**Verhalten:**
- Der Stern schaltet den Favoriten (gefüllt und in Akzentfarbe, wenn er einer ist) und zeigt "Zu Favoriten hinzugefügt" oder "Aus Favoriten entfernt".
- Der Kopierknopf kopiert das Ergebnis. Die Einstellungen klappen per Tippen auf die Kopfzeile auf und zu.
- Zurück führt zur Seite, von der das Tool geöffnet wurde, mit unveränderter Listenposition. Gibt es keinen Rückschritt (Link, Neuladen), führt er zur Startseite.
- "Tabs" öffnet die Tabs-Seite. Das Tool legt dabei keinen Tab an.

**Worauf achten:** Die Navigationsleiste fehlt im Tool. Beim Laden des Moduls zeigt der Rahmen sofort den Kopf und einen Fortschrittsbalken. "Teilen", "Verlauf" und "Mehr" sind dann deaktiviert. Trägt das Tool die Marke BETA, steht sie neben dem Titel.

Spezifikation: `05-app-rahmen.md` §6.1, §6.2 und §6.8.

### 6.2 Tipp-Karte im Profil "Neu hier"

![Tool-Seite mit Tipp-Karte](img/screens/tool-neu-handy.png "Neu hier, leere Eingabe: Die Tipp-Karte steht über dem Tool, das Ergebnis zeigt einen Platzhalter.")

**Verhalten:** Die Karte erscheint, solange alle Eingaben auf den Standardwerten stehen (`ToolModel.isPristine`). Sie verschwindet bei der ersten Eingabe und kommt nach "Eingaben zurücksetzen" wieder. Im Profil "Erfahren" erscheint sie nie.

Spezifikation: `05-app-rahmen.md` §6.7.

### 6.3 Web

![Tool-Seite Caesar im Web](img/screens/tool-caesar-web.png "Caesar im Web: zweispaltig, vier Knöpfe und Stern im Kopf, rechts das Verlauf-Panel.")

**Aufbau:** Seitenleiste links. Der Kopf zeigt Zurück-Pfeil, Titel mit Chevron und darunter klein die Kategorie, dann die Knöpfe "Teilen", "Verlauf", "Tabs (3)", "Mehr" und den Stern. Eingabe und Ergebnis stehen nebeneinander. Rechts steht das Verlauf-Panel (352 dp).

**Verhalten:** Der Knopf "Verlauf" ist ein Umschalter und im Bild gedrückt (Tonfläche). Das Panel ist beim Betreten jedes Tools geschlossen. Auf `medium` öffnet "Verlauf" einen Dialog statt eines Panels.

**Worauf achten:** Handy und Web unterscheiden sich nur im Rahmen: Aktionsleiste unten oder im Kopf, Sheet oder Dialog, Verlauf als Sheet oder Panel. Das Tool selbst baut man einmal.

Spezifikation: `05-app-rahmen.md` §6.1 (APP-110) und §6.2 (APP-116, APP-118).

### 6.4 Tool-Seite: Bausteine, Abläufe, Code

**Welche Bausteine stecken darin**

| Teil | Baustein oder Klasse | Hinweis |
|---|---|---|
| Rahmen um das Tool | `ToolScaffold(definition, model, child)` | wird vom [ToolLoader](12-tool-modell.md#toolloader) als `frameBuilder` an den Host gegeben |
| Lebenszyklus des Tools | [ToolHost](12-tool-modell.md#toolhost) | erzeugt das Modell, stellt Stand wieder her, speichert entprellt, Fehlergrenze |
| Inhalt `FormBody` | [ToolPage](12-tool-modell.md#toolpage) | `compact`: eine Spalte, sonst zwei Spalten; Slots `tool_input`, `tool_options`, `tool_output` |
| Inhalt `CustomBody` | `body.builder(context, model)` | das Tool besitzt die Fläche |
| Aktionsleiste | [GcwActionBar](45-katalog-aktionen.md#gcwactionbar) | Teilen, Verlauf, Tabs (n), Mehr; unten oder im Kopf |
| Angeheftete Ergebniszeile | `PinnedResultBar` | nur `compact`, nur beim Tippen, nur mit `resultSummary` |
| Teilen, Verlauf, Mehr, Info | [GcwShareSheet](44-katalog-dialoge.md#gcwsharesheet), [GcwHistorySheet](44-katalog-dialoge.md#gcwhistorysheet), [GcwToolMenu](44-katalog-dialoge.md#gcwtoolmenu), [GcwToolInfoSheet](44-katalog-dialoge.md#gcwtoolinfosheet) | Details in Abschnitt 7 |
| Fehler und Laden | [GcwErrorView](42-katalog-ausgabe.md#gcwerrorview) | "Erneut versuchen" bei Ladefehler |
| Fähigkeit fehlt | Hinweiskarte statt Inhalt | gesteuert durch `requires`, siehe [Capability](12-tool-modell.md#capability) |

**Was passiert bei …**

| Auslöser | Wirkung | Zustand danach |
|---|---|---|
| Öffnen von `/tool/<id>` | Kopf und Fortschrittsbalken sofort, Modul lädt | "Teilen", "Verlauf", "Mehr" deaktiviert bis zum Laden |
| Modul ist geladen | `ToolHost` baut das Modell, `ToolPage` baut den Körper | Felder zeigen Standardwerte, Link-Werte oder den gespeicherten Stand |
| Laden scheitert | `GcwErrorView` mit "Erneut versuchen" | Rahmen, Navigation und andere Tools bleiben nutzbar |
| Tippen in ein Feld | Feld benachrichtigt das Modell, Ergebnis rechnet neu | nach 400 ms Pause: `last` wird gespeichert |
| Tippen auf den Stern | Favorit wird umgeschaltet | Hinweis "Zu Favoriten hinzugefügt" oder "Aus Favoriten entfernt" |
| Tippen auf "Teilen" | Teilen-Sheet mit Link aus `ToolLink.encode` | Link enthält nur Felder, die teilbar, nicht vertraulich und nicht auf dem Standardwert sind |
| App geht in den Hintergrund | `paused`/`hidden`/`detached`: sofort speichern | keine Änderung der letzten 400 ms geht verloren |
| Zurück | `ToolHost.dispose` speichert; ohne Tab entsteht bei Änderung ein Verlaufseintrag `leave` | Liste an der alten Position |
| Zurück im Tab | kein Verlaufseintrag, Stand bleibt im Tab | Tab bleibt offen |
| "Eingaben zurücksetzen" im Mehr-Sheet | Stand wird im Verlauf gesichert, alle Felder auf Standard | Tipp-Karte erscheint wieder (`isPristine`) |

**Code-Skizze: Rahmen und Aktionsleiste.** Die Aktionsleiste gehört dem `ToolScaffold`, nie der Tool-View. Die Signatur von `GcwActionBar` ist die aus `04-ui-kit.md` §7.4, `ToolHost` und `frameBuilder` stammen aus `03-framework.md` §9.1.

```dart
// lib/app/tool_scaffold.dart (sketch). The loader hands this in as ToolHost.frameBuilder (FW-156):
//   ToolHost(definition: d, initial: initial, resume: resume, tabId: tabId, extra: extra,
//       frameBuilder: (context, model, content) =>
//           ToolScaffold(definition: d, model: model, tabId: tabId, child: content));
class ToolScaffold<M extends ToolModel> extends StatelessWidget {
  const ToolScaffold({super.key, required this.definition, required this.model, this.tabId, required this.child});
  final ToolDefinition<M> definition;
  final M model;
  final String? tabId;                       // null: tool runs without a tab
  final Widget child;                        // ToolPage (FormBody) or the CustomBody view

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final tabs = TabsScope.of(context);
    final compact = windowClassOf(context) == WindowClass.compact;

    final bar = GcwActionBar(
      tabCount: tabs.count,                  // 0 is shown as "0": a tool can run without a tab
      onShare: () => showGcwSheet<void>(
        context: context,
        title: l.commonShare,
        builder: (context, sheet) => GcwShareSheet(
          // ToolLink.encode builds /tool/<id>?<field>=<value>; the web base turns it into the https address.
          linkOf: ({required bool withInputs}) => shareUri(definition, model, withInputs: withInputs),
          textOf: () => '${model.preview} → ${resultText(model)}',
          onCopyLink: () => copyShareLink(context, definition, model),
          onShare: (text) => ShareScope.of(context).share(text),
          canShare: PlatformCapabilitiesScope.of(context).supports(Capability.share),
        ),
      ),
      onHistory: () => showToolHistory(context, definition),
      onTabs: () => context.push('/tabs'),   // the tool does not create a tab by this
      onMore: () => showGcwSheet<void>(
        context: context,
        title: l.commonMore,
        builder: (context, sheet) => GcwToolMenu(definition: definition, model: model, tabId: tabId),
      ),
    );

    return Scaffold(
      appBar: ToolHeader(definition: definition, model: model),   // back arrow, title + chevron, star, BETA mark
      // compact: bar below the content; wider: the bar is part of the header, not of the body
      body: child,
      bottomNavigationBar: compact ? bar : null,
      // The keyboard must not shrink the body: ToolPage reads the raw view insets for PinnedResultBar (FW-119).
      resizeToAvoidBottomInset: false,
    );
  }
}
```

> **Achtung:** Vor dem Laden des Moduls kennt der Rahmen nur den `ToolEntry` (Titel aus `entry.texts`, ohne Tool-Code). Alles, was ein Modell braucht (Teilen, Zurücksetzen), steht erst im `frameBuilder`, also nach dem Laden. Deshalb sind diese Knöpfe vorher deaktiviert.

## 7. Sheets

Auf `compact` sind Sheets Bottom Sheets mit Griff, sonst Dialoge (36 rem, höchstens 92 % der Breite) mit X.

### 7.1 Info

![Info-Sheet](img/screens/sheet-info-handy.png "Info: Kategorie-Plakette, Beschreibung, Beispiel, 'Handbuch öffnen' und 'Lizenzen'.")

Das Sheet trägt den Toolnamen als Titel. Es zeigt die Plakette, die Beschreibung (ohne Beschreibung "Keine Beschreibung."), das Beispiel in einem Festbreitenkasten und eine Gruppenkarte. Zeilen ohne Ziel entfallen: "Handbuch öffnen" bei Tools ohne Handbuch, "Lizenzen" bei Tools ohne Quellenangaben. "Handbuch öffnen" öffnet `https://blog.gcwizard.net/manual/<sprache>/search/<normalisierter Titel>` im Browser (`en`, `de` oder `nl`, sonst `en`). "Lizenzen" öffnet `/tool/<id>/licenses`. Das Sheet öffnet sich aus dem Tool-Kopf und aus "Info und Handbuch" im Optionen-Sheet. Das Beispiel steht in beiden Profilen.

Spezifikation: `05-app-rahmen.md` §6.5.

### 7.2 Teilen

![Teilen als QR-Code](img/screens/sheet-teilen-qr-handy.png "Teilen, Segment 'QR-Code' (Standard beim ersten Öffnen), Schalter 'Eingaben mitsenden'.")
![Teilen als Link](img/screens/sheet-teilen-link-handy.png "Teilen, Segment 'Link': Die Adresse steht vollständig in einem Kasten.")

**Aufbau:** Segmente "Link", "QR-Code", "Text", darunter die Schalterzeile "Eingaben mitsenden" und die Knöpfe "Link kopieren" (umrandet) und "Teilen …" (primär).

**Verhalten:**
- Der Link lautet `https://gcwizard.net/tool/<id>?<feld>=<wert>…` und wird nie abgekürzt. Er enthält nur Felder, die teilbar, nicht vertraulich und nicht auf dem Standardwert sind. `_tab` und `_resume` stehen nie darin.
- Ist "Eingaben mitsenden" aus, entfällt `?…` in Link und QR-Code. Die letzte Wahl bleibt gespeichert. Hat das Tool kein Feldmodell, ist der Schalter sichtbar und ausgegraut.
- Das Segment "Text" zeigt "<Eingabe> → <Ergebnis>".
- "Link kopieren" zeigt "Link kopiert". "Teilen …" öffnet den System-Dialog (im Web die Web-Share-API). Fehlt die Fähigkeit `share`, ist der Knopf deaktiviert und nennt den Grund.

**Worauf achten:** Ist die Adresse länger als 8 000 Zeichen oder passt sie nicht in einen QR-Code, zeigt das Sheet einen Hinweis statt des Codes und bietet den Link ohne Eingaben an. Der QR-Code im Bild ist ein Muster, kein echter Code.

Spezifikation: `05-app-rahmen.md` §6.4.

### 7.3 Verlauf

![Verlauf-Sheet](img/screens/sheet-verlauf-handy.png "Verlauf · Caesar Chiffre: Zeilen mit Eingabe, Zeitpunkt und Kurzangabe, Knopf 'Verlauf löschen'.")

Der Titel lautet "Verlauf · <Toolname>". Eine Zeile zeigt die erste Eingabezeile in Festbreite (höchstens 28 Zeichen), darunter klein den Zeitpunkt und gegebenenfalls eine Kurzangabe ("Verschiebung 3"). Tippen sichert zuerst den aktuellen Stand (`beforeRestore`), stellt dann die Eingaben des Eintrags wieder her und zeigt "Eingabe wiederhergestellt". Das Sheet schließt, das Panel im Web bleibt offen. "Verlauf löschen" löscht ohne Rückfrage nur den Verlauf dieses Tools. Der letzte Stand ("Fortsetzen") bleibt erhalten. Ohne Einträge steht "Noch kein Verlauf. Er füllt sich, wenn du ein Tool mit Eingaben verlässt." und der Löschknopf fehlt.

Spezifikation: `05-app-rahmen.md` §6.3.

### 7.4 Mehr

![Mehr-Sheet](img/screens/sheet-mehr-handy.png "Mehr: vier Gruppenkarten (Favorit; Tabs und Zurücksetzen; Handbuch und Lizenzen; tool-eigene Einträge).")

Die Einträge stehen in vier Gruppen in fester Reihenfolge. Nicht verfügbare Einträge entfallen, sie sind nicht ausgegraut.
1. Favorit hinzufügen oder entfernen.
2. "In neuem Tab öffnen" (Untertitel "Leer", legt einen leeren Tab an und ersetzt die aktuelle Seite), "Tab kopieren" (Untertitel "Mit Eingaben", nur wenn das Tool in einem Tab läuft, lässt die aktuelle Seite stehen) und "Eingaben zurücksetzen".
3. "Handbuch" und "Lizenzen".
4. Tool-eigene Einträge aus `ToolDefinition.menuItems`, im Bild "Alphabete verwalten". Ein Eintrag mit `enabled == false` ist deaktiviert und erklärt den Grund.

"Eingaben zurücksetzen" sichert den Stand im Verlauf, setzt alle Felder auf die Standardwerte, schließt das Sheet und zeigt "Eingaben zurückgesetzt". Es fragt nicht nach.

**Worauf achten:** Ist die Tab-Obergrenze (Standard 20) erreicht, legt weder "In neuem Tab öffnen" noch "Tab kopieren" einen Tab an. Es erscheint der Hinweis "Maximal <n> Tabs. Schließe einen Tab.".

Spezifikation: `05-app-rahmen.md` §6.6 und §7.2.

### 7.5 Sheets: Bausteine, Abläufe, Code

**Welche Bausteine stecken darin**

| Sheet | Baustein | Daten kommen aus |
|---|---|---|
| Alle Sheets (Rahmen) | [showGcwSheet](44-katalog-dialoge.md#showgcwsheet) | Bottom Sheet auf `compact`, sonst Dialog |
| Info | [GcwToolInfoSheet](44-katalog-dialoge.md#gcwtoolinfosheet), [GcwLicenseList](46-katalog-listen.md#gcwlicenselist) | `ToolEntry.texts`, `ToolDefinition.licenses` |
| Teilen | [GcwShareSheet](44-katalog-dialoge.md#gcwsharesheet), `GcwChoice` für Link, QR-Code, Text | `ToolLink.encode`, `ClipboardService`, `ShareAdapter` |
| Verlauf | [GcwHistorySheet](44-katalog-dialoge.md#gcwhistorysheet) (`.panel` im Web) | `HistoryRepository` |
| Mehr | [GcwToolMenu](44-katalog-dialoge.md#gcwtoolmenu) mit [GcwMenuButton](44-katalog-dialoge.md#gcwmenubutton)-Gruppen | `ToolDefinition.menuItems`, `allowTabs`, `showHelp`, `TabsController` |
| Rückfragen | [showGcwConfirm](44-katalog-dialoge.md#showgcwconfirm) | z. B. Profilwechsel |
| Hinweise | [showGcwSnack](44-katalog-dialoge.md#showgcwsnack), [showGcwErrorSnack](44-katalog-dialoge.md#showgcwerrorsnack) | Texte der Aktion |

**Was passiert bei …**

| Auslöser | Wirkung | Zustand danach |
|---|---|---|
| "Link kopieren" | Link wird kopiert und in die App-Zwischenablage gelegt | Hinweis "Link kopiert" |
| "Teilen …" ohne `Capability.share` | Knopf bleibt deaktiviert mit Grund | Sheet bleibt offen |
| Schalter "Eingaben mitsenden" aus | `ToolLink.encode(..., withInputs: false)`: keine Query | letzte Wahl bleibt gespeichert |
| Tippen auf einen Verlaufseintrag | aktueller Stand wird gesichert (`beforeRestore`), dann Wiederherstellung | Hinweis "Eingabe wiederhergestellt", Sheet schließt |
| "Verlauf löschen" | nur der Verlauf dieses Tools wird gelöscht, ohne Rückfrage | `last` ("Fortsetzen") bleibt |
| "In neuem Tab öffnen" im Mehr-Sheet | `TabsController.open(id, snapshot:, sensitive:)` und `pushReplacement` auf `/tool/<id>?_tab=<tabId>` | Zähler +1, aktuelle Seite ersetzt |
| "Tab kopieren" | `TabsController.copy(tabId)`, die Seite bleibt stehen | Hinweis "Tab kopiert", Zähler +1 |
| Tab-Grenze erreicht | `open` oder `copy` liefert `null` | Hinweis "Maximal <n> Tabs. Schließe einen Tab.", keine Navigation |
| "Eingaben zurücksetzen" | Stand in den Verlauf, `model.reset()` | Hinweis "Eingaben zurückgesetzt", ohne Rückfrage |
| Tool-eigener Eintrag | `ToolMenuItem.onSelected(context, model)` | Fehler als `AppException` erscheinen im Fehler-Snack |

**Code-Skizze: ein Tool-eigener Menüeintrag und das Teilen-Sheet.** Menüeinträge deklariert die Definition, nie die View. `ToolMenuItem` hat die Signatur aus `03-framework.md` §4.3.

```dart
// In the ToolDefinition: the item appears first in the "Mehr" sheet, group 4 (tool-specific)
menuItems: [
  ToolMenuItem<AlphabetValuesModel>(
    label: (l) => l.toolAlphabetValuesManageAlphabets,        // String Function(AppLocalizations)
    icon: Icons.tune,
    // Errors are reported as AppException; the frame shows them through showGcwErrorSnack.
    onSelected: (context, model) async {
      await showGcwSheet<void>(
        context: context,
        title: context.l10n.toolAlphabetValuesManageAlphabets,
        builder: (context, sheet) => AlphabetManager(model: model, onDone: sheet.close),
      );
    },
    enabled: (model) => model.input.value.isNotEmpty,         // null = always enabled; false shows the reason
  ),
],
```

```dart
// A confirmation before a destructive step (signature: UI-254, returns false on dismiss)
final ok = await showGcwConfirm(
  context: context,
  title: context.l10n.homeResetTitle,                         // "Startseite zurücksetzen?"
  message: context.l10n.homeResetMessage,
  destructive: true,                                          // error colour, default focus on "Cancel"
);
if (ok) settings.setHomeBlocks(SettingsRepository.defaultBlocks);
```

## 8. Tabs

Tabs sind eine **Funktion auf Wunsch**. Ein Tab entsteht nur durch "In neuem Tab öffnen" und "Tab kopieren". Er verschwindet nur durch Schließen. Tippen auf ein Werkzeug, "Fortsetzen" und Links legen keinen Tab an, und das Verlassen eines Tools schließt keinen.

### 8.1 Tabs-Seite

![Tabs-Seite mit drei Karten](img/screens/tabs-handy.png "Tabs: Kartenraster mit Eingabe und Ergebnisvorschau, aktueller Tab mit Akzentrahmen, 'Neuer Tab' am Ende.")

**Aufbau:** Titel "<n> offene Tools" (Plural: "1 offenes Tool") und, wenn n > 0, der Knopf "Alle schließen". Ein Raster mit 2 Spalten auf dem Handy, im Web so viele wie bei mindestens 240 dp passen. Jede Karte hat: Kopf mit Toolname (eine Zeile) und ✕ (48 dp); Zeile 1 mit der Eingabe ("Leer", wenn leer); Zeile 2 mit der Ergebnisvorschau in Festbreite ("–", wenn keine vorliegt); den Knopf "Kopie". Der Tab, dessen Tool gerade offen ist, trägt einen 2-dp-Akzentrahmen. Am Ende steht die gestrichelte Karte "Neuer Tab".

**Verhalten:**
- Tippen auf die Karte wechselt zu diesem Tab.
- ✕ schließt ohne Rückfrage. Ein nicht leerer Stand landet im Verlauf. Wird der angezeigte Tab geschlossen, zeigt die App die Tabs-Seite.
- "Kopie" legt direkt hinter dem Original einen Tab mit demselben Stand an, zeigt "Tab kopiert" und bleibt auf der Seite.
- "Alle schließen" schließt alle Tabs ohne Rückfrage, zeigt "Alle Tools geschlossen" und setzt den Zähler auf 0.
- "Neuer Tab" öffnet die Tools-Wurzel und legt noch keinen Tab an.
- Beim Neustart stellt die App die Tab-Liste wieder her, öffnet aber die Startseite. Tabs werden nie automatisch geschlossen.

**Worauf achten:** Vertrauliche Werte erscheinen nie in der Vorschau. Navigationsleiste, Seitenleiste und Karte "Offene Tools" lesen dieselbe Liste. Die Tests suchen Karten über die Schlüssel `tab_card:<tabId>`, `tab_close:<tabId>` und `tabs_close_all`, nie über Texte.

Spezifikation: `05-app-rahmen.md` §7.1 und §7.2.

### 8.2 Leere Tabs-Seite

![Tabs-Seite leer](img/screens/tabs-leer-handy.png "Ohne Tabs: Leerkarte und Knopf 'Zu den Tools'.")

Ohne Tabs steht "Keine offenen Tools." und der primäre Knopf "Zu den Tools". Der Zähler zeigt 0, ein Knopf "Alle schließen" fehlt. Das ist der Normalfall bei neuen Nutzern, denn Tabs gibt es nur auf Wunsch.

Spezifikation: `05-app-rahmen.md` §7.1 (APP-153).

### 8.3 Tabs: Bausteine, Abläufe, Code

**Welche Bausteine stecken darin**

| Teil | Baustein | Hinweis |
|---|---|---|
| Tab-Karte | [GcwSessionCard](46-katalog-listen.md#gcwsessioncard) | setzt die Schlüssel `tab_card`, `tab_close`, `tab_copy` selbst |
| Kartenraster | [GcwTileGrid](46-katalog-listen.md#gcwtilegrid) | 2 Spalten auf dem Handy, im Web ab 240 dp je Karte |
| "Alle schließen" | [GcwButton](45-katalog-aktionen.md#gcwbutton) mit `tabs_close_all` | nur bei n > 0 |
| Leerzustand | [GcwNotice](42-katalog-ausgabe.md#gcwnotice) und [GcwButton](45-katalog-aktionen.md#gcwbutton) | "Keine offenen Tools." und "Zu den Tools" |
| Zustand | `TabsController` (`open`, `copy`, `close`, `closeAll`, `focus`) | `ChangeNotifier`, eine Quelle für alle Zähler |

**Was passiert bei …**

| Auslöser | Wirkung | Zustand danach |
|---|---|---|
| Tippen auf eine Karte | `focus` setzt `currentId`, Route `/tool/<id>?_tab=<tabId>` | Tool zeigt den Stand des Tabs |
| ✕ auf einer Karte | `close(tabId)`: Host wird zuerst geleert, Tab entfernt, nicht leerer Stand wird Verlauf `tabClosed` | Zähler −1; war es der angezeigte Tab, zeigt die App die Tabs-Seite |
| "Kopie" | `copy(tabId)` legt einen Tab direkt hinter dem Original an | Hinweis "Tab kopiert", Zähler +1, Seite bleibt |
| "Alle schließen" | `closeAll()`, eine Benachrichtigung | Hinweis "Alle Tools geschlossen", Zähler 0 |
| "Neuer Tab" | Tools-Wurzel öffnet, es entsteht noch kein Tab | Tab entsteht erst durch "In neuem Tab öffnen" |
| Neustart der App | Tab-Liste wird wiederhergestellt, Startseite öffnet | vertrauliche Werte fehlen, Karte weist darauf hin |
| Tab-Grenze (Standard 20) | `open`/`copy` liefern `null` | Hinweis, nichts wird verdrängt |

**Code-Skizze der Seite.** Die Seite reicht nur `tabId` durch, die Karte setzt ihre Schlüssel selbst. Die Funktionen `focusTab` und `closeAllTabs` haben in `05-app-rahmen.md` §7.2 feste Signaturen.

```dart
// lib/app/pages/tabs_page.dart (sketch)
// void focusTab(BuildContext context, TabEntry t, {bool replace = false});
// void closeAllTabs(BuildContext context);       // no confirmation, snack "Alle Tools geschlossen"
class TabsPage extends StatelessWidget {
  const TabsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final tabs = TabsScope.of(context);               // TabsController: tabs, count, currentId, close, copy, closeAll

    // No tabs is the normal case for new users: an empty card and one way out.
    if (tabs.count == 0) {
      return Column(children: [
        GcwNotice(text: l.tabsEmpty),                 // "Keine offenen Tools."
        GcwButton(
          label: l.tabsToTools,
          style: GcwButtonStyle.primary,
          onPressed: () => context.go('/tools'),
        ),
      ]);
    }

    return ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [
        Expanded(child: Text(l.tabsTitle(tabs.count))),                   // ARB plural: "1 offenes Tool"
        GcwButton(
          key: const ValueKey('tabs_close_all'),
          label: l.tabsCloseAll,
          style: GcwButtonStyle.outlined,
          onPressed: () => closeAllTabs(context),
        ),
      ]),
      GcwTileGrid(
        compactColumns: 2,
        minTileWidth: 240,
        children: [
          for (final t in tabs.tabs)                                      // same order as TabsController.tabs
            GcwSessionCard(
              tabId: t.id,                                                // keys tab_card:<id>, tab_close:<id>, tab_copy:<id>
              title: toolTitle(context, t.toolId),                        // one line, ellipsis
              previewLines: [
                t.preview.isEmpty ? l.tabsEmptyInput : t.preview,         // line 1: input ("Leer")
                t.resultPreview.isEmpty ? '–' : t.resultPreview,          // line 2: result, monospace; never a secret
              ],
              current: t.id == tabs.currentId,                            // 2 dp accent border
              onTap: () => focusTab(context, t),
              onClose: () => tabs.close(t.id),                            // no confirmation
              onCopy: () => copyTab(context, tabs, t),                    // null from tabs.copy: show the limit hint
            ),
          const _NewTabCard(),                                            // dashed card, opens /tools, creates no tab
        ],
      ),
    ]);
  }
}
```

> **Achtung:** Die Tab-Seite berechnet keine Zahl. Titel, Zähler in Leiste und Seitenleiste und die Spalte "Offene Tools" lesen alle `TabsController`. Der Konzepttest `T-TAB-19` prüft, dass `tabs_count` nach jedem `open`, `copy` und `close` den Wert `tabs.count` zeigt (siehe [Testen](70-testen.md#8-konzepttests)).

## 9. Menü und Einstellungen

### 9.1 Hauptmenü

![Hauptmenü Neu hier](img/screens/menue-neu-handy.png "Hauptmenü, Profil 'Neu hier': erste Zeile ist der Schalter 'Experten-Modus'.")
![Hauptmenü Erfahren](img/screens/menue-erfahren-handy.png "Hauptmenü, Profil 'Erfahren': erste Zeile ist 'Startseite anpassen'.")

**Aufbau:** Titel "GC Wizard", zwei Gruppenkarten. Gruppe 1: erste Zeile je Profil (Schalter "Experten-Modus" oder "Startseite anpassen"), "Einstellungen" (Untertitel "Profil und Schrift"), "Sichern und Laden". Gruppe 2: "Handbuch", "Changelog", "Über GC Wizard", "Mithelfen".

**Verhalten:** Das Menü öffnet sich über das Menü-Symbol auf Start und Suche und über "Menü" in der Seitenleiste. Der Schalter "Experten-Modus" wechselt zum Profil "Erfahren", das Sheet bleibt offen und die Zeile wird zu "Startseite anpassen". Jeder andere Eintrag schließt das Sheet und öffnet sein Ziel.

**Worauf achten:** Einen Schalter zurück zu "Neu hier" gibt es im Menü nicht. Dafür dient das Segment "Profil" in den Einstellungen. Ein Profilwechsel setzt die Startseite zurück und fragt vorher, wenn sie angepasst war.

Spezifikation: `05-app-rahmen.md` §8.1 und §3.5.

### 9.2 Einstellungen

![Einstellungen-Sheet](img/screens/einstellungen-sheet-handy.png "Einstellungen: Segment Profil, Segment Schriftgröße, Gruppenkarte 'Weitere Einstellungen'.")

**Aufbau:** Titel "Einstellungen". Zeile "Profil" (Neu hier | Erfahren) mit Hilfetext, Zeile "Schriftgröße" (Klein | Mittel | Groß) und die Gruppenkarte "Weitere Einstellungen" mit "Allgemein", "Koordinaten", "Werkzeuge" und "Zwischenablage".

**Verhalten:** Die Schriftgröße wirkt sofort auf die ganze App. Jede Zeile in "Weitere Einstellungen" schließt das Sheet und öffnet ihre App-Seite (`settings_general`, `settings_coordinates`, `settings_tools`, `clipboard_editor`). Auf `compact` ist das Sheet ein Bottom Sheet, sonst ein Dialog.

**Worauf achten:** Sprache und Helligkeit stehen in `settings_general`, nicht hier. App-Seiten haben Zurück-Pfeil und Titel, aber keine Aktionsleiste, keinen Stern und keine Tipp-Karte.

Spezifikation: `05-app-rahmen.md` §8.2 und §8.3.

### 9.3 Menü und Einstellungen: Bausteine, Abläufe, Code

**Welche Bausteine stecken darin**

| Teil | Baustein | Hinweis |
|---|---|---|
| Hauptmenü und Einstellungen | [showGcwSheet](44-katalog-dialoge.md#showgcwsheet) | Bottom Sheet auf `compact`, sonst Dialog |
| Zeilen mit Symbol, Titel, Untertitel | [GcwMenuButton](44-katalog-dialoge.md#gcwmenubutton) in Gruppenkarten, [GcwCard](43-katalog-struktur.md#gcwcard) | Reihenfolge fest, nicht verfügbare Einträge entfallen |
| Schalter "Experten-Modus" | [GcwSwitch](41-katalog-eingabe.md#gcwswitch) | nur im Profil "Neu hier" |
| Segmente "Profil" und "Schriftgröße" | [GcwChoice](41-katalog-eingabe.md#gcwchoice) (`style: segmented`) | Felder mit Enum |
| App-Seiten | `ToolDefinition` mit `placement: appMenu`, `CustomBody(reason: 'app page')`, `allowTabs: false` | `settings_general`, `settings_coordinates`, `settings_tools`, `clipboard_editor` und weitere |

**Was passiert bei …**

| Auslöser | Wirkung | Zustand danach |
|---|---|---|
| Tippen auf das Menü-Symbol | Hauptmenü-Sheet | erste Zeile je nach Profil |
| Schalter "Experten-Modus" | Profil wechselt zu "Erfahren", Startseite wird zurückgesetzt, Rückfrage bei angepasster Startseite | Sheet bleibt offen, Zeile wird zu "Startseite anpassen" |
| Segment "Schriftgröße" | `SettingsRepository` speichert die Stufe | die ganze App ändert sich sofort |
| Segment "Profil" (Einstellungen) | wie Profilwechsel, in beide Richtungen | Standardblöcke des neuen Profils |
| Zeile "Allgemein" | Sheet schließt, Route `/tool/settings_general` | App-Seite mit Zurück-Pfeil, ohne Aktionsleiste |

**Code-Skizze einer App-Seite.** App-Seiten sind Definitionen wie Tools, nur ohne Katalog, ohne Tabs und ohne Aktionsleiste. Dasselbe Muster gilt für `settings_*`, `licenses` und `mainmenu_*`.

```dart
// lib/app/pages/settings_general.dart (sketch)
final settingsGeneralPage = ToolDefinition<EmptyModel>(
  id: 'settings_general',
  category: ToolCategory.misc,
  kind: ToolKind.custom,
  placement: ToolPlacement.appMenu,           // reachable from the menu or by link, not listed in the catalogue
  allowTabs: false,                           // no "In neuem Tab öffnen", no "Tab kopieren"
  texts: (l) => ToolTexts(title: l.settingsGeneralTitle, description: l.settingsGeneralDescription),
  createModel: EmptyModel.new,                // pages without fields use EmptyModel
  body: CustomBody<EmptyModel>(
    reason: 'app page',                       // mandatory and non-empty
    builder: (context, _) {
      final settings = SettingsScope.of(context);
      return ListView(padding: const EdgeInsets.all(16), children: [
        // Language and brightness live here, not in the settings sheet.
        GcwSection(title: context.l10n.settingsLanguage, children: [LanguagePicker(settings: settings)]),
        GcwSection(title: context.l10n.settingsBrightness, children: [BrightnessPicker(settings: settings)]),
      ]);
    },
  ),
);
```

## 10. Zwischenablage

### 10.1 Sheet

![Zwischenablage-Sheet](img/screens/zwischenablage-sheet-handy.png "Sheet 'Zwischenablage' über einem Eingabefeld: 'Aus der Geräte-Zwischenablage', darunter die App-Einträge mit Datum.")

**Aufbau:** Titel "Zwischenablage" mit den Aktionen "Bearbeiten…" und "Alle löschen". Zeile 1 ist immer "Aus der Geräte-Zwischenablage" (56 dp). Darunter stehen die Einträge der App, neueste zuerst. Jeder Eintrag zeigt Datum und Uhrzeit, darunter eine Vorschau von bis zu zwei Zeilen, einen Knopf zum Aufklappen des Volltexts und einen Löschen-Knopf (je 48 dp).

**Verhalten:**
- Tippen auf einen Eintrag gibt den Text zurück und schiebt den Eintrag nach vorn. Die Systemzwischenablage ändert sich dabei nicht.
- "Bearbeiten…" schließt das Sheet und öffnet `/tool/clipboard_editor`. "Alle löschen" ist zerstörerisch und fragt vorher nach.
- Ist die Systemzwischenablage leer, erscheint ein Hinweis. Im Web ohne Leserecht zeigt das Sheet die App-Einträge trotzdem und rät zu Strg+V.

**Worauf achten:** Das Sheet ist auf `compact` hoch, sonst ein Dialog. Der Dienst `ClipboardService` kennt kein Flutter. Die Ansicht greift über `ClipboardScope.of(context)` zu.

Spezifikation: `04-ui-kit.md` §6.6 (UI-270 bis UI-280).

### 10.2 Zwischenablage-Editor

![Zwischenablage-Editor](img/screens/zwischenablage-editor-handy.png "Editor `clipboard_editor`: Hinweis auf die Obergrenzen, geöffneter Eintrag mit 'Speichern' und 'Abbrechen', übrige Einträge mit Löschen.")

**Aufbau:** Eine App-Seite mit Zurück-Pfeil. Oben der Hinweis auf `max_items` und `keep_days` (Standard 10 Einträge und 7 Tage), dann der geöffnete Eintrag in einem mehrzeiligen Feld mit "Speichern" und "Abbrechen", dann die übrigen Einträge mit Datum, Vorschau und Löschen, am Ende "Alle löschen".

**Verhalten:** Antippen eines Eintrags öffnet den vollen Text zum Bearbeiten. Ein Eintrag hat höchstens 20 KB. "Alle löschen" fragt vorher nach. Erreichbar ist die Seite über das Sheet, die Einstellungen und den Link `/tool/clipboard_editor`.

**Worauf achten:** Die Seite hat keinen Registry-Eintrag aus der Altapp und erscheint nicht in Listen, Suche und Tabs.

Spezifikation: `05-app-rahmen.md` §8.3 (APP-175).

### 10.3 Zwischenablage: Bausteine, Abläufe, Code

**Welche Bausteine stecken darin**

| Teil | Baustein oder Klasse | Hinweis |
|---|---|---|
| Sheet | [GcwClipboardSheet](44-katalog-dialoge.md#gcwclipboardsheet), geöffnet mit `showGcwClipboardSheet(BuildContext context, {int maxVisible = 20, bool allowDevice = true})` | liefert `Future<String?>` |
| Einfügen-Knopf am Feld | [GcwPasteButton](45-katalog-aktionen.md#gcwpastebutton) | in `GcwTextInput` eingebaut |
| Kopieren | [GcwResult](42-katalog-ausgabe.md#gcwresult), `PinnedResultBar`, [GcwTable](42-katalog-ausgabe.md#gcwtable) | schreiben in System- und App-Zwischenablage |
| Dienst | `ClipboardService` (kennt kein Flutter), Zugriff über `ClipboardScope.of(context)` | Fake im Test: `FakeClipboardService` |
| Editor | App-Seite `clipboard_editor` (`linkOnly`) | `GcwTextInput`, `GcwButton`, `showGcwConfirm` |

**Was passiert bei …**

| Auslöser | Wirkung | Zustand danach |
|---|---|---|
| Kopieren eines Ergebnisses | Text geht in die Systemzwischenablage und als Eintrag in die App-Zwischenablage | vertrauliche Werte und `copyText: ''` gelangen nicht in die App-Zwischenablage |
| Einfügen-Knopf, keine App-Einträge | fügt direkt den Text der Systemzwischenablage ein | kein Sheet |
| Einfügen-Knopf, mit Einträgen | Sheet öffnet | Auswahl gibt den Text ans Feld zurück |
| Tippen auf einen Eintrag im Sheet | Text zurück an das Feld, Eintrag rückt nach vorn | Systemzwischenablage unverändert |
| "Alle löschen" | Rückfrage (zerstörerisch), dann alle Einträge löschen | Liste leer |
| Lesen im Web ohne Recht | Sheet zeigt App-Einträge und rät zu Strg+V | kein Fehler |

**Code-Skizze: Sheet am Eingabefeld.** `GcwTextInput` ruft das Sheet selbst. Wer ein eigenes Feld baut, nutzt dieselbe Funktion:

```dart
// Signature (04-ui-kit.md §6.6): Future<String?> showGcwClipboardSheet(BuildContext context, {int maxVisible = 20, bool allowDevice = true});
// null means the user dismissed the sheet without choosing anything.
final text = await showGcwClipboardSheet(context);
if (text != null) {
  field.value = text;                 // the field notifies the model, the result recalculates
}
```
