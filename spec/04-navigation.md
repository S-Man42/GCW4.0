# 04 · Navigation, Tabs, Deeplinks, Web

Status: Entwurf (Runde 4) · Datum: 2026-12-01 · Betrifft: U3, P3, P4

## 1. Router und Routen

| ID | Regel | Bezug | Prüfweg |
|---|---|---|---|
| NAV-001 | `go_router` MUSS ausschließlich in `packages/gcw_app/lib/app/` verwendet werden. | P3, ADR-0005 | `imports_test.dart` |
| NAV-002 | Die Routen MÜSSEN lauten: `/`, `/tool/<id>`, `/tool/<id>/<subpath>`, `/group/<id>`, `/settings`, `/about`, `/clipboard`, `/tabs`, `/404`. | P3, ADR-0005 | `router_test.dart` |
| NAV-003 | Ein Teilen-Link MUSS `https://gcwizard.net/tool/<id>?<fieldId>=<wert>` entsprechen. | P3, D10 | `deeplink_test.dart` |
| NAV-004 | Alte Hash-Links `/#/<id>…` MÜSSEN per Redirect auf `/tool/<id>` abgebildet werden. | P3 | `deeplink_test.dart` |
| NAV-005 | Unbekannte IDs und Aliase MÜSSEN über `aliases` aufgelöst werden; erfolglos → `/404` mit Suche. | P3, A-08 | `deeplink_test.dart` |
| NAV-006 | ENTFALLEN (Maintainer 2026-12-02: GC Wizard hat keine vertraulichen Eingabefelder). | Q1 | – |
| NAV-007 | Die Parameter `_tab` und `_resume` sind reserviert; Feld-IDs dürfen nicht mit `_` beginnen. | U3, D16 | `router_test.dart` |

## 2. Tabs und Übergabe

| ID | Regel | Bezug | Prüfweg |
|---|---|---|---|
| NAV-008 | Der aktive Tab MUSS als `_tab` in der URL stehen; eine unbekannte Tab-ID wird ignoriert. | U3, ST-120 | `tabs_test.dart` |
| NAV-009 | „Werte aus Tab … übernehmen“ MUSS nur Felder mit gleicher ID und kompatiblem Typ kopieren; danach darf keine Verbindung bestehen. | U3, Q-05 | `tabs_test.dart` |
| NAV-010 | `_resume` MUSS den letzten Stand ohne Tab laden. | U3, D16 | `router_test.dart` |
| NAV-011 | Ein Tab-Wechsel MUSS das Job-Abonnement kündigen und den Lauf abbrechen (JOB-015); die Eingaben bleiben erhalten. | U3, ADR-0034 | `tabs_test.dart` |
| NAV-019 | Jede Unterseite (`subRoutes`) MUSS als `/tool/<id>/<subpath>` erreichbar sein und den Body des Elterntools wechseln; sie ist kein eigener Server-Endpunkt. Bei Familien ist das dritte Segment stattdessen das Mitglied (EXT-033); Familien haben keine `subRoutes` (EXT-036). | P3, UI TL-67, ADR-0029 | `deeplink_test.dart` |

## 3. Web und App Links

| ID | Regel | Bezug | Prüfweg |
|---|---|---|---|
| NAV-012 | `web/` MUSS versioniert sein; `.gitignore` darf weder `web` noch `/pubspec.lock` enthalten. | P4, ARC-36 | `repo_test.dart` |
| NAV-013 | Die Web-URL-Strategie MUSS Pfad-URLs nutzen; der Host MUSS `/tool/*` auf `index.html` rewriten. | P4 | `web_test.dart`, Betrieb |
| NAV-014 | ENTFALLEN (siehe BUILD-016): Der Web-Build wird als JS erzeugt; Wasm ist optional und ohne Code-Splitting. Der Basis-Pfad ist konfigurierbar. | P4, ARC-2, S-3 | – |
| NAV-015 | Tool-Module MÜSSEN per `deferred` geladen werden; die Importe stehen ausschließlich in `tool_summaries.g.dart` (TOOL-031). | P4, ARC-54 | Web-Build (Teildateien) |
| NAV-016 | CustomBody-Views MÜSSEN über das generierte `packages/gcw_app/lib/tools/generated/custom_views.g.dart` deferred geladen werden; der Start-Bundle enthält keinen Sonder-View-Code. | P4, ADR-0021 | `bundle_report` |
| NAV-017 | Android MUSS `assetlinks.json` und einen `VIEW`-Intent-Filter mit `autoVerify` nutzen; iOS MUSS Associated Domains und `apple-app-site-association` nutzen. | P3 | `app_links_test.dart`, Betrieb |
| NAV-018 | Fehlt die Verifikation auf dem Host, MUSS der Web-Fallback funktionieren; die App darf den Link nicht verschlucken. | P3 | `deeplink_test.dart` |

## 4. Prüfmatrix

| Fall | Erwartung | Prüfweg |
|---|---|---|
| `/tool/rotation_rot13?input=abc` | Tool öffnet, Feld gefüllt | `deeplink_test.dart` |
| `/#/rot13?input=abc` | Redirect, Feld gefüllt | `deeplink_test.dart` |
| unbekannte ID | `/404` mit Suche | `deeplink_test.dart` |
| installierte App + Link | App öffnet Tool | Gerätetest (Runde 6) |
