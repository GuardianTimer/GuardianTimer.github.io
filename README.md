# GuardianTimer.github.io
Online Docs for the iOS App Guardian Timer

Statische Website, Deutsch und Englisch. Kein Generator, keine Skripte, keine externen Dienste: Die HTML-Dateien werden direkt bearbeitet.

| Seite | Deutsch | Englisch |
| --- | --- | --- |
| Startseite | `index.html` | `en/index.html` |
| Doku | `doku.html` | `en/guide.html` |
| Datenschutz | `datenschutz.html` | `en/privacy.html` |
| Impressum und Kontakt | `impressum.html` | `en/contact.html` |

- Gestaltung: `css/site.css`, hell und dunkel nach Systemeinstellung
- Bilder: `img/de`, `img/en` (WebP)
- Adresse: https://guardiantimer.github.io, Repository `GuardianTimer/GuardianTimer.github.io`
- Verweise und Bilder sind relativ. Nur `canonical` und `hreflang` im Kopf jeder Seite nennen die volle Adresse. Sie muss beim Umzug angepasst werden.
- Die App verlinkt unter „Einstellungen“ auf `doku.html`, `datenschutz.html`, `en/guide.html` und `en/privacy.html`. Diese Dateinamen nicht ändern.

## Lokal ansehen

`index.html` im Browser öffnen, oder im Ordner starten:

```bash
python3 -m http.server 8765 --bind 127.0.0.1
```

Danach http://localhost:8765 aufrufen.

## Vor dem Veröffentlichen

Alle gelb markierten Platzhalter ersetzen. Offen ist nur noch das Datum der Datenschutzerklärung. Diese Suche darf nichts mehr finden:

```bash
grep -rnE "PLATZHALTER|PLACEHOLDER" --include="*.html" .
```

## Bilder neu aufnehmen

```bash
tools/aufnahmen/aufnahmen.sh ../GuardianTimer
```

Das Skript kopiert das App-Projekt in einen Arbeitsordner, füllt die Kopie mit erfundenen Beispieldaten, nimmt in zwei eigenen Simulatoren alle Bilder auf und löscht die Simulatoren wieder. Das App-Projekt bleibt unverändert. Nötig sind Xcode, eine Simulator-Laufzeit (Vorgabe iOS 18.6, sonst `RUNTIME=…`) und Python mit Pillow.

Bricht `testkopie.py` ab, hat sich die betreffende Stelle im App-Code geändert. Den Suchtext dort anpassen.
