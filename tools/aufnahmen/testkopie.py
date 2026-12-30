#!/usr/bin/env python3
"""Baut aus dem App-Projekt eine Testkopie mit erfundenen Beispieldaten. Das Projekt selbst bleibt unverändert.

Aufruf: testkopie.py <App-Projekt> <Arbeitsordner>
Bricht ab, wenn eine Stelle im Code nicht mehr passt. Dann den Suchtext unten anpassen.
"""
import json, pathlib, shutil, sys

src, work = map(pathlib.Path, sys.argv[1:3])
copy, shots = work / "app", work / "shots"
shutil.rmtree(copy, ignore_errors=True)
shutil.copytree(src, copy, ignore=shutil.ignore_patterns(".git", "xcuserdata", "*.drawio"))
shots.mkdir(parents=True, exist_ok=True)


def edit(name, old, new):
    path = copy / "GuardianTimer" / name
    text = path.read_text()
    assert text.count(old) == 1, f"{name}: Stelle nicht eindeutig gefunden: {old[:60]}"
    path.write_text(text.replace(old, new))


# Watcher-Ansicht: ein Sender, 17 Minuten ohne Bestätigung bei einem Intervall von 15 Minuten, vier Orte in Berlin
edit("App/AppServices.swift", "        didSetup = true\n", """        didSetup = true
        if ProcessInfo.processInfo.arguments.contains("-demo"), dataManager.subscribedSessionIDs.isEmpty {
            let c = dataManager.context, s = Session(context: c)
            c.assign(s, to: dataManager.sharedStore!)
            s.id = UUID(); s.isActiveBool = true; s.timeoutMinutes = 15
            for (k, p) in [(52.515, 13.39), (52.521, 13.397), (52.519, 13.404), (52.527, 13.411)].enumerated() {
                let i = Item(context: c)
                c.assign(i, to: dataManager.sharedStore!)
                i.id = UUID(); i.deviceName = UserDefaults.standard.string(forKey: "demoName") ?? "Lena"; i.senderInstallationID = "demo"; i.session = s
                i.timestamp = Date(timeIntervalSinceNow: -60 * (17 + 10 * Double(3 - k)))
                i.hasValidLocation = NSNumber(value: !ProcessInfo.processInfo.arguments.contains("-ohneOrt")); i.latitude = NSNumber(value: p.0); i.longitude = NSNumber(value: p.1)
            }
            try! c.save()
            dataManager.subscribedSessionIDs = [s.id!.uuidString]
        }
""")
# iCloud: im Simulator nicht angemeldet, deshalb gilt die Übertragung als erledigt, außer mit "-slow"
edit("Data/CloudTransfer.swift", "private(set) var isDone = false",
     'private(set) var isDone = !ProcessInfo.processInfo.arguments.contains("-slow")')
# Freigabe: fertiger Link und drei Watcher, einer ohne Namen
edit("Data/DataManager+Share.swift", "        if shareStatus == .ready {\n", """        if !ProcessInfo.processInfo.arguments.contains("-echt") {
            struct P: ShareParticipant {
                var role = CKShare.ParticipantRole.publicUser
                var acceptanceStatus = CKShare.ParticipantAcceptanceStatus.accepted
                var nameComponents: PersonNameComponents?
            }
            let people = [P(nameComponents: .init(givenName: "Anna")), P(nameComponents: nil), P(nameComponents: .init(givenName: "Ben"))]
            watcherList = WatcherList(participants: people, checkedAt: Date())
            shareStatus = .ready
            return
        }
        if shareStatus == .ready {
""")
LINK = 'dataManager.currentShare?.url ?? URL(string: "https://example.invalid")'
edit("Features/Sender/SenderDashboardView.swift", "let shareURL = dataManager.currentShare?.url {", f"let shareURL = {LINK} {{")
edit("Features/Sender/WatcherListView.swift", "let url = dataManager.currentShare?.url {", f"let url = {LINK} {{")

# Beschriftungen der App für den UI-Test, damit er bei geänderten Texten weiter funktioniert
texts = {"de": {}, "en": {}}
for f in ("GuardianTimer/Resources/Localizable.xcstrings", "GuardianTimerWidget/Localizable.xcstrings"):
    for key, value in json.loads((copy / f).read_text())["strings"].items():
        for lang in texts:
            unit = value.get("localizations", {}).get(lang, {}).get("stringUnit")
            if unit:
                texts[lang][key] = unit["value"]
(work / "texte.json").write_text(json.dumps(texts, ensure_ascii=False))

test = (pathlib.Path(__file__).parent / "SiteShots.swift").read_text().replace("__ARBEIT__", str(work.resolve()))
(copy / "GuardianTimerUITests/SiteShots.swift").write_text(test)
print("Testkopie:", copy)
