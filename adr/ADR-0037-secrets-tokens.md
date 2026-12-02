# ADR-0037: API-Tokens und geheime Werte

Hinweis: KI-unterstützter Entwurf, nicht reviewt
Status: Vorschlag   Klasse: B   Datum: 2026-12-01
Teilweise ersetzt durch ADR-0042: App-Adapter flutter_secure_storage entfällt bis zum ersten Bedarf.
Nachtrag 2026-12-02 (Maintainer): Diese Einschränkung ist aufgehoben. Der Adapter bleibt; sichere Tokens sind Anforderung ([`anforderungen.md`](../anforderungen.md) §13, STATE-026).
Betrifft: Q1, Q4, U4, P4, P5

## Entscheidung

Wir unterscheiden **zwei Klassen** von Tokens:

| Klasse | Beispiel | Ablage | Darf in die App? |
|---|---|---|---|
| **Öffentlicher Client-Token** | Mapbox `pk.…` für Kartenkacheln | Build-Konfiguration/CI-Secret, **eingeschränkt** (Scopes, URL/Package) | ja, bewusst |
| **Geheimer Wert** | Mapbox `sk.…`, OpenGTIN-API-Key des Nutzers | **OS-Keystore** über `SecretStore`-Adapter | nur zur Laufzeit, nie im Repo |

Regeln:

1. **Kein Geheimnis im Repository, Build-Artefakt, Log, Link, Verlauf oder Bericht.**
2. **Öffentliche Tokens** werden auf das Nötigste beschränkt: Mapbox `styles:read`/`fonts:read`,
   URL-/Bundle-Restriktionen; Google-API-Keys auf Package + SHA-1 + API. Sie sind keine Geheimnisse,
   aber Missbrauch muss teuer/unmöglich sein.
3. **Geheime Werte** liegen hinter `SecretStore` (`read/write/delete`), implementiert mit
   `flutter_secure_storage` (Android Keystore, iOS Keychain, macOS Keychain). Der Kern kennt nur die
   Schnittstelle, nie das Plugin.
4. **Web:** Es gibt keinen OS-Keystore. `flutter_secure_storage` nutzt WebCrypto + `localStorage`;
   das ist **Best Effort**, kein Schutz gegen XSS. Für Web gilt: geheime Werte nur auf ausdrückliche
   Nutzeraktion speichern und im UI kennzeichnen; alternativ nur für die Sitzung halten.
5. **Rotation:** Tokens sind austauschbar; ein kompromittierter öffentlicher Token wird im Anbieter
   rotiert, kein App-Update nötig (Konfiguration).
6. **Sicherung/Export:** `SecretStore`-Werte sind vom Sichern/Laden ausgeschlossen (STATE-024).

## Kontext

Der Bestand hat einen API-Key als Pref (`EAN_DEFAULT_OPENGTIN_APIKEY`) und einen Mapbox-Token im
Build. Beides ist heute weder klassifiziert noch geschützt. Gleichzeitig verlangt Q1 (keine
Geheimnisse in Berichten/Logs) und U4 (Persistenz) eine klare Regel. Der State of the Art ist eindeutig:
**keine Secrets im Client-Code**, öffentliche Tokens restringieren, private Werte in Keystore/Keychain
(OWASP MASVS; Mapbox-Token-Doku; Google-API-Key-Restriktionen).

## Optionen

| Option | Sicherheit | Aufwand | Web | Abhängigkeit |
|---|---|---|---|---|
| 1. Alles in SharedPreferences | schlecht (Klartext) | klein | ja | keine |
| 2. **Öffentlich restringiert + SecretStore (Keystore)** | gut | mittel | Best Effort | `flutter_secure_storage` |
| 3. Eigene Verschlüsselung mit Passphrase | gut, aber Schlüsselverwaltung | hoch | ja | keine/zusätzlich |

## Begründung

Option 2 trennt sauber, was ohnehin öffentlich ist (Kartenkacheln) von echten Geheimnissen
(Nutzer-API-Keys). Sie nutzt die Bordmittel der Plattformen, hält den Kern flutterfrei (nur Interface)
und ist im Web ehrlich als „Best Effort“ dokumentiert. Option 1 ist ein Sicherheitsfehler, Option 3
für ein Hobbyprojekt zu viel Zeremonie.

## Konsequenzen und Risiken

- **Neue Abhängigkeit** `flutter_secure_storage` (Checkliste Q4: aktiv, BSD-3, Android/iOS/Web/macOS;
  Wrapper `SecureSecretStore`).
- **Web-Grenze** muss im UI erklärt werden; keine falsche Sicherheitszusage.
- **Migration:** alter `EAN_DEFAULT_OPENGTIN_APIKEY` wird beim ersten Start in den Keystore verschoben
  und aus den Prefs gelöscht; schlägt das fehl, wird der Wert verworfen (nicht im Klartext behalten).
- **Tests:** Fake-`SecretStore` im Harnisch; echter Adapter nur integrativ (Tag `platform`).

## Umkehrbarkeit / Überprüfen, wenn

Hoch: Der Adapter ist austauschbar. Überprüfen, wenn Web-Nutzer Keys speichern sollen (dann
Server-Proxy statt Client-Key) oder wenn der Anbieter Token-Restriktionen ändert.

## Annahmen

Mapbox/Google bleiben die Karten-/Geocoding-Anbieter (D5). Nutzer dürfen eigene API-Keys hinterlegen.
