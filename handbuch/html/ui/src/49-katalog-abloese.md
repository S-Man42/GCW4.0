# 49 · Katalog: Ablöse der Altklassen

Die Altapp hat 101 Klassen `GCW…`, eine Zusatzklasse und 83 Hilfsfunktionen und -typen in `lib/common_widgets`. Diese Seite sagt, wo jede davon in der Neuentwicklung geblieben ist. Sie hilft beim Umbau eines Tools: Altname suchen, Neuen Baustein nehmen, dessen Katalogseite lesen. Die Parameter-Zuordnung je Klasse steht in `04a-ui-kit-abloese.md`.

Die Art der Ablöse:

| Art | Bedeutung |
|---|---|
| ersetzt | Ein anderer Baustein mit eigener Schnittstelle übernimmt die Aufgabe. |
| zusammengeführt | Mehrere Altklassen mit gleicher Aufgabe werden ein Baustein. |
| aufgeteilt | Eine Altklasse wird mehrere neue Teile. |
| entfällt | Kein Ersatz nötig. |
| bleibt | Fachwidget oder Funktion, die weiter existiert (siehe Seite 48). |

> **Achtung:** Nach der Migration darf eine Tool-View keine Klasse mit Präfix `GCW` und keine Funktion `themeColors()`, `showSnackBar` oder `gcwTextStyle` mehr verwenden. Ein Architekturtest prüft das.

Zwei Regeln für Auswahlen: `GCWTwoOptionsSwitch` wird ein `GcwChoice` mit Enum, wenn es zwei gleichrangige Modi sind (Verschlüsseln/Entschlüsseln), und ein `GcwSwitch` mit `bool`, wenn nur ein Merkmal zugeschaltet wird (mit Leerzeichen). `GCWDropDown` wird bis 4 kurze Werte ein `GcwChoice` (Segmente), bis 12 Werte ein Auswahlfeld, darüber ein Auswahlfeld mit Suche.

## Klassen (101)

| Alt | Neu | Art |
|---|---|---|
| `GCWTextField` | `GcwTextInput` | zusammengeführt |
| `GCWCodeTextField` | `GcwCodeEditor` | ersetzt |
| `GCWIntegerListTextField` | `GcwTextInput` (`integerList`) | zusammengeführt |
| `GCWStringlistEditor` | `GcwListEditor.strings` | zusammengeführt |
| `GCWKeyValueEditor` | `GcwListEditor.keyValue` | zusammengeführt |
| `GCWKeyValueInput` | (intern in `GcwListEditor`) | entfällt |
| `GCWKeyValueItem` | (intern in `GcwListEditor`) | entfällt |
| `GCWFormulaListEditor` | `GcwListEditor` + Formelrechner-Widget (`09-tools.md`) | aufgeteilt |
| `GCWIntegerTextField` | `GcwNumberInput` | zusammengeführt |
| `GCWDoubleTextField` | `GcwNumberInput.decimal` | zusammengeführt |
| `GCWIntegerSpinner` | `GcwNumberInput` (`auto` = Stepper) | zusammengeführt |
| `GCWDoubleSpinner` | `GcwNumberInput.decimal` | zusammengeführt |
| `GCWDropDownSpinner` | `GcwChoice` | ersetzt |
| `GCWPageSpinner` | `GcwPager` | ersetzt |
| `GCWABCSpinner` | `GcwChoice.letter` | zusammengeführt |
| `GCWSlider` | `GcwNumberInput` (`slider`) | zusammengeführt |
| `GCWDistance` | `GcwUnitInput` (`Length`) | zusammengeführt |
| `GCWLetterValueRelation` | `GcwChoice<int>` / `GcwNumberInput` | ersetzt |
| `GCWUnitInput` | `GcwUnitInput` | ersetzt |
| `GCWUnits` | `GcwUnitInput` (`prefix`) | zusammengeführt |
| `GCWDropDown` | `GcwChoice` | zusammengeführt |
| `GCWABCDropDown` | `GcwChoice.letter` | zusammengeführt |
| `GCWSignDropDown` | `GcwChoice<int>` | zusammengeführt |
| `GCWAlphabetDropDown` | `GcwAlphabetChoice` | ersetzt |
| `GCWLanguagesAlphabetDropDown` | `GcwAlphabetChoice` | zusammengeführt |
| `GCWAlphabetModificationDropDown` | `GcwChoice<AlphabetModificationMode>` | zusammengeführt |
| `GCWUnitDropDown` | `GcwUnitInput.unitOnly` | zusammengeführt |
| `GCWUnitPrefixDropDown` | `GcwUnitInput` (`prefix`) | zusammengeführt |
| `GCWTwoOptionsSwitch` | `GcwChoice` (Segmente) oder `GcwSwitch` (Regel: Abschnitt 1 dieser Datei) | ersetzt |
| `GCWThreeOptionsSwitch` | `GcwChoice` | zusammengeführt |
| `GCWOnOffSwitch` | `GcwSwitch` | ersetzt |
| `GCWSwitch` | `GcwSwitch` | zusammengeführt |
| `GCWCheckBox` | `GcwSwitch` (`checkbox`) | zusammengeführt |
| `GCWDatePicker` | `GcwDateTimeInput` | zusammengeführt |
| `GCWCustomDatePicker` | `GcwDateTimeInput` (`calendar`) | zusammengeführt |
| `GCWDateTimePicker` | `GcwDateTimeInput` | ersetzt |
| `GCWColorPicker` | `GcwColorInput` | zusammengeführt |
| `GCWColors` | `GcwColorInput` | zusammengeführt |
| `GCWOpenFile` | `GcwFileInput` | ersetzt |
| `GCWDefaultOutput` | `GcwResult` | zusammengeführt |
| `GCWOutput` | `GcwResult` | ersetzt |
| `GCWMultipleOutput` | `GcwResult.sections` | zusammengeführt |
| `GCWOutputText` | `GcwResult` (`text`) | zusammengeführt |
| `GCWColumnedMultilineOutput` | `GcwTable` | ersetzt |
| `GCWFilesOutput` | `GcwFileList` | ersetzt |
| `GCWText` | `GcwText` (`role`) | ersetzt |
| `GCWTextViewer` | `GcwResult` ("Alles anzeigen"-Sheet) | zusammengeführt |
| `GCWTextExport` | `GcwExportPanel` | ersetzt |
| `GCWImageView` | `GcwImageView` | ersetzt |
| `GCWImageViewFullScreen` | `GcwImageView` (Vollbild) | zusammengeführt |
| `GCWGallery` | `GcwImageView` (`images`) | zusammengeführt |
| `GCWSoundPlayer` | `GcwAudioPlayer` | ersetzt |
| `GCWTextDivider` | `GcwSection` | ersetzt |
| `GCWDivider` | `GcwSection.divider` | zusammengeführt |
| `GCWExpandableTextDivider` | `GcwSettings` | ersetzt |
| `GCWToolBar` | `GcwFieldRow` | ersetzt |
| `GCWSelection` | – | entfällt |
| `GCWWebStatefulWidget` | – (`ToolField` + `ToolLink`, `03-framework.md`) | entfällt |
| `GCWDialogButton` | – (`GcwSheetAction`) | entfällt |
| `GCWPopupMenu` | `GcwMenuButton` | ersetzt |
| `GCWAsyncExecuter` | `GcwTask` | ersetzt |
| `GCWClipboardEditor` | Editor-Seite `clipboard_editor` (D13) + `ClipboardService` (04-ui-kit.md 6.6) | aufgeteilt |
| `GCWButton` | `GcwButton` | ersetzt |
| `GCWSubmitButton` | `GcwButton.submit` | zusammengeführt |
| `GCWIconButton` | `GcwIconButton` | ersetzt |
| `GCWPasteButton` | `GcwPasteButton` | ersetzt |
| `GCWPainterContainer` | `GcwZoomPanel` | ersetzt |
| `GCWMapView` | `GcwMapView` (Fachwidget, `09-tools.md`) | bleibt |
| `GCWMapViewScalebar` | Teil von `GcwMapView` (`09-tools.md`) | bleibt |
| `GCWTool` | `ToolDefinition` + `ToolHost` + `ToolPage` (`03-framework.md`, `05-app-rahmen.md`) | ersetzt |
| `GCWToolList` | `GcwToolList` (nutzt `GcwGroupedList`, `GcwListItem`, `GcwSearchField`, `GcwChipBar`) | ersetzt |
| `GCWTabMenu` | App-Rahmen (`05-app-rahmen.md`) + `GcwSessionCard` + `GcwChipBar` | aufgeteilt |
| `GCWTextSelectionControls` | – (`gcwTextContextMenuBuilder`, 04-ui-kit.md 1.12) | entfällt |
| `GCWBearingTextInputFormatter` | `GcwTextInput` (`bearing`) | ersetzt |
| `GCWDoubleTextInputFormatter` | (intern in `GcwNumberInput.decimal`) | ersetzt |
| `GCWIntegerTextInputFormatter` | (intern in `GcwNumberInput`) | ersetzt |
| `GCWMinutesSecondsTextInputFormatter` | `GcwTextInput` (`minutesSeconds`) | ersetzt |
| `GCWOnly01AndDotInputFormatter` | `GcwTextInput` (`binaryDot`) | ersetzt |
| `GCWOnly01AndSpaceInputFormatter` | `GcwTextInput` (`binarySpace`) | ersetzt |
| `GCWOnlyDigitsAndCommaInputFormatter` | `GcwTextInput` (`digitsAndComma`) | ersetzt |
| `GCWOnlyDigitsAndSpaceInputFormatter` | `GcwTextInput` (`digitsAndSpace`) | ersetzt |
| `GCWOnlyHexDigitsAndSpaceInputFormatter` | `GcwTextInput` (`hexSpace`) | ersetzt |
| `GCWMaskTextInputFormatter` | `GcwTextInput` (`mask`) | ersetzt |
| `GCWCoords` | `GcwCoordinateInput` | ersetzt |
| `GCWAngle` | `GcwNumberInput.decimal` (`suffix: '°'`) | ersetzt |
| `GCWBearing` | `GcwNumberInput.decimal` / `GcwTextInput` (`bearing`) | ersetzt |
| `GCWCoordsFormatSelector` | `GcwCoordinateInput` (+ `GcwChoice`) | zusammengeführt |
| `GCWCoordsPasteButton` | `GcwPasteButton` (in `GcwCoordinateInput`) | zusammengeführt |
| `GCWCoordsOutput` | `GcwCoordinateOutput` | ersetzt |
| `GCWCoordsOutputFormat` | `GcwCoordinateOutput` | zusammengeführt |
| `GCWCoordsOutputFormatDistance` | Fachwidget (`09-tools.md`), nutzt `GcwUnitInput`, `GcwChoice` | bleibt |
| `GCWCoordsOutputFormatDistanceArea` | Fachwidget (`09-tools.md`) | bleibt |
| `GCWSymbolContainer` | Fachwidget `SymbolGrid`/`SymbolPainters` (`09-tools.md`), nutzt `GcwZoomPanel` | bleibt |
| `GCWSymbolTableDecryption` | Fachwidget `SymbolTableView` (`09-tools.md`) | bleibt |
| `GCWSymbolTableEncryption` | Fachwidget `SymbolTableView` (`09-tools.md`) | bleibt |
| `GCWSymbolTableSymbolMatrix` | Fachwidget `SymbolGrid` (`09-tools.md`) | bleibt |
| `GCWSymbolTableTextToSymbols` | Fachwidget `SymbolTableView` (`09-tools.md`) | bleibt |
| `GCWSymbolTableZoomButtons` | `GcwZoomPanel` (`showControls`) | ersetzt |
| `GCWizardScript` | Fachwidget (`09-tools.md`), nutzt `GcwCodeEditor` | bleibt |
| `GCWizardScriptHelp` | Fachwidget (`09-tools.md`) | bleibt |
| `GCWIPAddress` | Fachwidget (`09-tools.md`), nutzt `GcwTextInput` | bleibt |

Zusätzlich bleibt `GCWSymbolTableTool` als Basisklasse der Symboltabellen-Tools.

## Hilfsfunktionen und Hilfstypen (H1 bis H83)

| Nr. | Alt | Neu | Art |
|---|---|---|---|
| H1 | `showSnackBar` | `showGcwMessage` | ersetzt |
| H2 | `showGCWDialog` | `showGcwSheet` | ersetzt |
| H3 | `showGCWAlertDialog` | `showGcwConfirm` | ersetzt |
| H4 | `showDeleteAlertDialog` | `showGcwConfirm(destructive: true)` | zusammengeführt |
| H5 | `showExportedFileDialog` | `showGcwMessage` mit Aktion | ersetzt |
| H6 | `insertIntoGCWClipboard` | `ClipboardService.copy`/`remember` (04-ui-kit.md 6.6), von `GcwResult` aufgerufen | bleibt |
| H7 | `iconedGCWPopupMenuItem` | `GcwMenuItem(icon:)` | zusammengeführt |
| H8 | `GCWPopupMenuItem` | `GcwMenuItem` | ersetzt |
| H9 | `GCWDropDownMenuItem` | – (`values` + `labelOf` + `subtitleOf`) | entfällt |
| H10 | `GCWTouchCanvas` | `GcwTouchCanvas` | bleibt |
| H11 | `GCWAsyncExecuterParameters` | – (`GcwTask.run`) | entfällt |
| H12 | `GCWImageViewData` | `GcwImage` | ersetzt |
| H13 | `GCWUnitsValue` | – (zwei Felder `unit`, `prefix`) | entfällt |
| H14 | `showOpenFileDialog` | – (`GcwFileInput`) | entfällt |
| H15 | `openFileExplorer` | Adapterfunktion `platform/files` | bleibt |
| H16 | `gcwTextStyle` | `TextTheme.bodyMedium` / `GcwText(role: body)` | ersetzt |
| H17 | `gcwMonotypeTextStyle` | `GcwTextRole.mono` | ersetzt |
| H18 | `gcwDescriptionTextStyle` | `GcwTextRole.description` | ersetzt |
| H19 | `gcwDialogTextStyle` | – | entfällt |
| H20 | `gcwHyperlinkTextStyle` | `GcwTextRole.link` | ersetzt |
| H21 | `gcwBoldTextStyle` | `GcwTextRole.bold` | ersetzt |
| H22 | `gcwBetaStyle` | Beta-Plakette im Tool-Kopf (`05-app-rahmen.md`) | ersetzt |
| H23 | `fontSizeSmall` | – (`TextTheme.bodySmall`) | entfällt |
| H24 | `defaultFontSize` | – (`FontSizeLevel`, `02-theme-schrift-sprache.md`) | entfällt |
| H25 | `maxScreenWidth` | – (`MediaQuery.sizeOf`, `windowClassOf`) | entfällt |
| H26 | `maxScreenHeight` | – (`MediaQuery.sizeOf`) | entfällt |
| H27 | `themeColors()` | `ColorScheme` + `GcwTokens` | ersetzt |
| H28 | `ROUNDED_BORDER_RADIUS` | `GcwMetrics.fieldRadius` / `cardRadius` | ersetzt |
| H29 | `buildTheme` | `buildTheme` (neu, `02-theme-schrift-sprache.md`) | bleibt |
| H30 | `openInTextViewer` | `GcwResult` ("Alles anzeigen") | ersetzt |
| H31 | `openInFullScreen` | `GcwImageView` (Vollbild) | ersetzt |
| H32 | `GCWImageViewButtons` (Enum) | `GcwImageAction` (positives Set `GcwImageView.actions`) | ersetzt |
| H33 | `GCWImageViewOpenInTools` (Enum) | `GcwOpenInTarget(toolId, label)` (`GcwImageView.openIn`) | ersetzt |
| H34 | `GCWSwitchPosition` (Enum) | – (`GcwChoice` mit Enum-Werten) | entfällt |
| H35 | `GCWCodeTextFieldLineNumberStyle` | – (`GcwCodeEditor`, Farben aus Theme) | entfällt |
| H36 | `DateTimePickerConfig` | `GcwDateTimeInput.parts` (`Set<GcwDatePart>`) | ersetzt |
| H37 | `TimeZone` (eigene Zeitzonenliste) | Fachdaten in `core/time/time_zones.dart` (reines Dart, D9); Auswahl über `GcwDateTimeInput.zoneField` | bleibt |
| H38 | `OpenFileType` | `GcwFileInput.types` | ersetzt |
| H39 | `PlayerState` | interner Zustand von `GcwAudioPlayer` | ersetzt |
| H40 | `OffsetValue` (typedef) | – | entfällt |
| H41 | `TextExportMode` | Formatwahl in `GcwExportPanel` (`GcwChoice`) | ersetzt |
| H42 | `PossibleExportMode` | `GcwExportPanel` (Liste der Formate) | ersetzt |
| H43 | `IconButtonSize` | `GcwIconButtonStyle` | ersetzt |
| H44 | `ClipboardItem` | `ClipboardEntry` (04-ui-kit.md 6.6) | ersetzt |
| H45 | `KeyValueEditorControl` | – (Zustand liegt in `ToolField<List<GcwKeyValue>>`) | entfällt |
| H46 | `SpinnerOverflowType` | `GcwNumberInput.overflow` (`clamp`/`wrap`) | ersetzt |
| H47 | `SpinnerLayout` | – (`style: auto`, 04-ui-kit.md 1.9) | entfällt |
| H48 | `CodeHighlightingLanguage` | `GcwCodeLanguage` | ersetzt |
| H49 | `buildSubOrSuperscriptedRichTextIfNecessary` | `GcwText.script(text)` (Tief-/Hochstellung) | ersetzt |
| H50 | `buildUrl` | `GcwText(role: link, onTap:)` | ersetzt |
| H51 | `canCopy` | – (`gcwTextContextMenuBuilder`, 04-ui-kit.md 1.12) | entfällt |
| H52 | `canCut` | – | entfällt |
| H53 | `canPaste` | – | entfällt |
| H54 | `canSelectAll` | – | entfällt |
| H55 | `className` | – (`longId` entfällt, `03-framework.md`) | entfällt |
| H56 | `colorToHexString` | `GcwColorInput` / `logic/` (Hex-Umrechnung in `colors`-Logik) | zusammengeführt |
| H57 | `colorValue` | `GcwColorInput` / `logic/` | zusammengeführt |
| H58 | `deepLinkURL` | `ToolLink.encode` (`03-framework.md`) | ersetzt |
| H59 | `deepLinkUriWithParameter` | `ToolLink.encode` | ersetzt |
| H60 | `deeplinkToolId` | Alias-Regel `id_prefix + id` (A15, `03-framework.md`) | ersetzt |
| H61 | `downloadFileAsync` | `platform/files` (Download) und `GcwFileInput` (URL-Quelle) | aufgeteilt |
| H62 | `getAlphabetName` | `context.alphabetName(a)` (Datenbeschriftungen, D21), `GcwAlphabetChoice` | ersetzt |
| H63 | `getAndValidateUri` | Adapterfunktion `platform/files` (Schema `http`/`https`) | bleibt |
| H64 | `getLanguage` | – (`GcwCodeLanguage`) | entfällt |
| H65 | `handleCopy` | – (`gcwTextContextMenuBuilder`, 04-ui-kit.md 1.12) | entfällt |
| H66 | `handleCut` | – | entfällt |
| H67 | `handleSelectAll1` | – | entfällt |
| H68 | `hexStringToColor` | `GcwColorInput` / `logic/` | zusammengeführt |
| H69 | `imageContent` | `GcwImageView` (Vorschau im Export-Hinweis) | ersetzt |
| H70 | `input2Image` | `logic/`-Funktion der Zeichentools (`09-tools.md`, `GcwPainterView`), Rückgabe `Uint8List` | bleibt |
| H71 | `languageISOCodeToI18nLanguageName` | Sprachnamen aus der Locale-Liste (`02-theme-schrift-sprache.md`, D1), `GcwChoice` | ersetzt |
| H72 | `newValueEditingValue` | – (`inputType`-Filter) | entfällt |
| H73 | `onPasteMenuButtonPressed` | `GcwPasteButton` + `GcwClipboardSheet` | ersetzt |
| H74 | `onPopupMenuPressed` | `GcwMenuButton` | ersetzt |
| H75 | `printErrorMessage` | `errorMessage(l10n, e)` (`07-fehler.md`), `GcwErrorView` | ersetzt |
| H76 | `saveByteDataToFile` | `GcwExportPanel` / `FileAdapter.save` (`platform/files`) | ersetzt |
| H77 | `saveStringToFile` | wie H76 | ersetzt |
| H78 | `selectedText` | – | entfällt |
| H79 | `subscriptedTextForRichText` | `GcwText.script` | ersetzt |
| H80 | `superscriptedTextForRichText` | `GcwText.script` | ersetzt |
| H81 | `textControllerDoBackSpace` | `GcwKeyPad` (Fachwidget, `09-tools.md`); Einfügen/Löschen am Cursor über den Helfer der Eingabe (04-ui-kit.md 1.12) | ersetzt |
| H82 | `textControllerInsertText` | wie H81 | ersetzt |
| H83 | `toKeyValueJson` | `GcwListEditor.keyValue` (JSON durch das `keyValues`-Feld, C1) | zusammengeführt |
