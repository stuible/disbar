<p align="right"><a href="../README.md" title="English">EN</a> · <a href="README.es.md" title="Español">ES</a> · DE · <a href="README.pl.md" title="Polski">PL</a> · <a href="README.pt-BR.md" title="Português (Brasil)">PT-BR</a> · <a href="README.zh-Hans.md" title="简体中文">简体</a> · <a href="README.zh-Hant.md" title="繁體中文">繁體</a> · <a href="README.ja.md" title="日本語">日本語</a> · <a href="README.ru.md" title="Русский">РУС</a></p>

<h1 align="center">
  <img src="../Assets/readme-header.svg" alt="Disbar" width="188" height="64">
</h1>

<p align="center">
  Blendet die lästige Live-Aktivität und das Menüleistensymbol für das <strong>Umgehen von Schutzfunktionen für System und Apps</strong> aus. Schluss mit der Bevormundung durch Apple!
</p>

<p align="center">
  <strong><a href="https://github.com/stuible/disbar/releases/latest">Disbar laden</a></strong>
  &nbsp;·&nbsp; <a href="#mit-homebrew-installieren">Mit Homebrew installieren</a>
  &nbsp;·&nbsp; macOS 27.3 und 27.4
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../Assets/screenshots/main-dark.de.png">
    <img src="../Assets/screenshots/main-light.de.png" alt="Das Fenster von Disbar: Disbar ist aktiviert und die Anzeige beim Umgehen von Schutzfunktionen steht auf „Nichts“, sodass weder die Live-Aktivität noch das Menüleistensymbol erscheint." width="500">
  </picture>
</p>

## Funktionen

- **Wähle aus, was macOS anzeigt,** wenn eine App Schutzfunktionen umgeht: nichts, ein kleines Menüleistensymbol oder die Live-Aktivität (auf unterstützten MacBook Pro-Modellen in der Dynamic Island).
- **Vertrauenswürdige Apps:** Die Anzeige erscheint auf Wunsch nur bei Apps, denen du nicht vertraust. Deine gewohnten Apps stören dich dann nicht mehr. Neuen Apps kann Disbar auch automatisch vertrauen.
- **Dabei bleibt es:** Disbar entfernt das Menüleistensymbol, wenn macOS es nach einem Neustart, dem Ruhezustand oder dem Entsperren zurückbringt, meist bevor du es siehst. Das klappt auch, wenn du Disbar das Umgehen von Schutzfunktionen nicht erlaubst ([#25](https://github.com/stuible/disbar/issues/25)).

## Laden und installieren

**[Neueste Version laden (`Disbar.dmg`)](https://github.com/stuible/disbar/releases/latest)** (ab macOS 27.3, Apple Silicon).

1. **Installieren:** Öffne das DMG und bewege **Disbar** in den Ordner **Programme**.
2. **Öffne Disbar** und klicke auf dem Willkommensbildschirm auf **Fortfahren**.
3. **Zugriff erlauben:** Klicke neben jeder Einstellungsdatei auf **Erlauben …** und dann im geöffneten Fenster auf **Erlauben**. Falls macOS nach Daten anderer Apps fragt, klicke auf **Erlauben**. Festplattenvollzugriff ist nicht nötig.
   - **Umgehen von Schutzfunktionen für System und Apps (empfohlen):** Damit kann Disbar bestätigen, dass das Menüleistensymbol verschwunden ist, und es sofort wieder entfernen, falls es zurückkommt. Ohne diese Erlaubnis blendet Disbar das Symbol weiterhin anhand des macOS-Protokolls aus, kann das aber nicht auf dem Bildschirm prüfen. Klicke auf **Einstellungen öffnen …**, füge Disbar mit **+** hinzu, klicke auf **Schutzfunktionen des Systems umgehen**, dann neben jedem Eintrag auf **OK** und auf **Umgehen der Schutzfunktionen für System und Apps erlauben**.
4. Klicke auf **Fortfahren** und **wähle aus, was du sehen möchtest:** **Nichts**, **Menüleistensymbol** oder **Live-Aktivität**. Beim Symbol und bei der Live-Aktivität kannst du unter **Anzeigen für** zwischen **Alle Apps** und **Nicht vertrauenswürdige Apps** wählen. Klicke dann auf **Fertig**.

Disbar ändert nur zwei Einstellungsdateien von macOS: die Menüleistenliste des Kontrollzentrums (`~/Library/Group Containers/group.com.apple.controlcenter/Library/Preferences`) und die Liste der Apps mit ausgeblendeter Live-Aktivität (`~/Library/Preferences/com.apple.universalaccess.plist`). Es verlassen keine Daten deinen Mac.

### Disbar verwenden

- **Anzeige beim Umgehen von Schutzfunktionen:** was macOS anzeigt, während eine App Schutzfunktionen umgeht.
  - **Nichts:** Disbar blendet sowohl die Live-Aktivität als auch das Menüleistensymbol aus, das macOS an ihrer Stelle anzeigt.
  - **Menüleistensymbol:** Live-Aktivitäten bleiben ausgeblendet, nur das kleine Menüleistensymbol erscheint.
  - **Live-Aktivität:** die Live-Aktivität, so wie macOS sie anzeigt.
- **Anzeigen für:** **Alle Apps** oder nur **Nicht vertrauenswürdige Apps**. Bei der zweiten Option zeigt die Liste **Vertrauenswürdige Apps** jede App, die Schutzfunktionen umgeht, die zuletzt verwendeten zuerst. Schalte eine App ein, um ihr zu vertrauen. Vertrauenswürdige Apps lösen nie eine Anzeige aus. **Neuen Apps automatisch vertrauen** legt fest, ob auch Apps vertraut wird, die Disbar noch nicht kennt. Mit **+** fügst du eine App hinzu und vertraust ihr. Bei **Live-Aktivität** entfernst du mit **−** eine App aus der Liste.

### Problemlösung

- **Sieh dir die Statusmeldung** oben im Disbar-Fenster an. Dort steht, was Disbar bestätigt hat oder worum du dich kümmern solltest. Wenn du direkt etwas tun kannst, erscheint unter der Meldung eine Taste.
- **Der Zugriff fehlt oder wurde entzogen:** Wähle **Disbar › Zugriffsrechte …**, um den Schritt für den Zugriff wieder zu öffnen, und klicke erneut auf **Erlauben …**.
- **Das Symbol ist nach einem Neustart wieder da oder Disbar „kann nicht bestätigen“, ob es ausgeblendet ist:** Prüfe, ob für Disbar das Umgehen von Schutzfunktionen für System und Apps erlaubt ist. Selbst dann kann macOS manchmal nicht melden, ob das Symbol sichtbar ist. Disbar zeigt in diesem Fall ein Fragezeichen und versucht erneut, das Symbol auszublenden, wenn es laut Protokoll vor Kurzem erschienen ist. Ohne diese Erlaubnis entfernt Disbar das Symbol nach der Anmeldung, dem Ruhezustand und Neustarts von MenuBarAgent anhand des macOS-Protokolls, kann den Bildschirm aber nicht prüfen.

### Deinstallieren

Öffne Disbar und wähle **Disbar › Disbar deinstallieren …**. Disbar stellt die Einstellungen für Menüleiste und Live-Aktivitäten wieder her, die es vor den Änderungen gesichert hat, entfernt sich aus den Anmeldeobjekten und bewegt sich in den Papierkorb. Danach kannst du den Zugriff unter **Systemeinstellungen › Datenschutz & Sicherheit** entfernen.

## Warum?

Ab macOS 27.3 lösen Apps, denen das **Umgehen von Schutzfunktionen für System und Apps** erlaubt ist (in früheren macOS-Versionen _Bedienungshilfen_), eine dauerhafte Live-Aktivität aus, auf unterstützten MacBook Pro-Modellen in der Dynamic Island. Die einen finden diesen Auswuchs der Bedienoberfläche unschön, die anderen eine Zumutung. Selbst wenn du die Live-Aktivität für jede App in den Systemeinstellungen ausschaltest, ersetzt macOS sie durch ein dauerhaftes Menüleistensymbol, das zu `AXVisualSupportAgent` gehört und sich mit den normalen macOS-Einstellungen nicht ausblenden lässt.

> [!NOTE]
> Hey Apple! Bitte [sherlockt](https://en.wikipedia.org/wiki/Sherlock_(software)#Sherlocked_as_a_term) diese App! (Also: Baut die Funktion in macOS ein und macht Disbar überflüssig.)

### So funktioniert Disbar

Disbar ändert für dich zwei macOS-Einstellungen: Die eine blendet die Live-Aktivität aus, die andere entfernt das Ersatzsymbol aus der Menüleiste. Solche Einstellungen könntest du auch selbst ändern, wenn macOS Schalter dafür hätte. Disbar läuft unauffällig im Hintergrund und ändert sie erneut, wenn macOS die Anzeige wieder einschaltet, zum Beispiel nach einem Neustart oder wenn eine weitere App Schutzfunktionen umgeht.

**Warum das sicher ist**

- Der Systemintegritätsschutz (SIP) bleibt aktiviert. Disbar ändert keine Systemdateien und installiert nichts außerhalb der eigenen App.
- Disbar ändert nur die Einstellungen für diese beiden Anzeigen. Fokus, Uhr, Mitteilungszentrale und Live-Aktivitäten anderer Apps funktionieren weiter wie gewohnt.
- Disbar sichert zuerst die ursprünglichen Einstellungen. **Disbar › Disbar deinstallieren …** stellt sie wieder her.
- In den Systemeinstellungen siehst du weiterhin, welche Apps Schutzfunktionen umgehen dürfen. Du kannst es dort also jederzeit prüfen.

**Was Disbar braucht**

- macOS 27.3 oder neuer auf einem Mac mit Apple Silicon.
- Zugriff auf zwei Speicherorte für Einstellungen. Bei der Einrichtung wählst du beide einzeln aus, und macOS gibt Disbar nur auf diese Zugriff. Festplattenvollzugriff ist nicht nötig.
- Optional: „Umgehen von Schutzfunktionen für System und Apps“ für Disbar selbst, damit es die Menüleiste sehen und bestätigen kann, dass das Symbol verschwunden ist.

<details>
<summary><strong>Die Details für Nerds</strong></summary>

- **Live-Aktivität ausblenden:** Disbar ruft `_AXAPIUsageSetLiveActivityHiddenForClient` in `/usr/lib/libAccessibility.dylib` für jede App auf, die macOS als Client für das Umgehen von Schutzfunktionen führt: für alle Apps oder nur für vertrauenswürdige. Bei **Live-Aktivität** für **Alle Apps** macht Disbar nur seine eigenen Änderungen rückgängig. Solange etwas ausgeblendet ist, beobachtet Disbar die macOS-Liste der Apps, die Schutzfunktionen umgehen, neue Event-Taps und das öffentliche Unified Log (Ereignisse von `MenuBarAgent` zu Live-Aktivitäten), um neue Apps innerhalb von ein bis zwei Sekunden zu erkennen. Zur Sicherheit prüft es zusätzlich alle 15 Sekunden.
- **Menüleistensymbol für nicht vertrauenswürdige Apps:** Live-Aktivitäten bleiben für alle Apps ausgeblendet, und Disbar zeigt das Menüleistensymbol nur wieder an, während eine nicht vertrauenswürdige App Schutzfunktionen umgeht.
- **Ersatzsymbol in der Menüleiste ausblenden:** Disbar schaltet mit `CFPreferences` das Statusobjekt von `AXVisualSupportAgent` aus, sowohl in den benutzerweiten als auch in den Mac-spezifischen Einstellungen. In der Liste `trackedApplications` des Kontrollzentrums ändert Disbar nur `isAllowed` bei einem vorhandenen Eintrag und lässt dessen übrige Einstellungen unverändert. `MenuBarAgent` ignoriert diese Einstellung, wenn es ein neues Symbol erstellt, etwa nach dem Ruhezustand, dem Entsperren und der Anmeldung. Es beachtet nur einen danach vorgenommenen Wechsel von erlaubt zu nicht erlaubt und behandelt ihn so, als hätte der Benutzer das Symbol entfernt. Deshalb ist kein Bewegen mit gedrückter ⌘-Taste nötig. Solange es kein Symbol gibt, lässt Disbar den Eintrag also erlaubt und markiert ihn als nicht erlaubt, sobald das Unified Log zeigt, dass `MenuBarAgent` eines erstellt, meist bevor es gezeichnet wird. Ist bereits ein Symbol sichtbar, markiert Disbar es kurz als erlaubt und dann wieder als nicht erlaubt. Wenn du Disbar beendest, bleibt der Eintrag nicht erlaubt. Darf Disbar Schutzfunktionen umgehen, prüft es die Menüleiste direkt (Bedienungshilfen). Andernfalls beobachtet es im Unified Log die Szenen-Ereignisse der Statusobjekte von `MenuBarAgent` und wertet es als Bestätigung, wenn die Szenen des Symbols nach dem Wechsel abgemeldet werden. Das ist ein starker Hinweis, aber kein Blick auf den Bildschirm. Deshalb steht im Fenster, dass Disbar es „nicht bestätigen“ kann.
- **Zugriff auf nur zwei Speicherorte:** Beide sind durch macOS geschützt. Wenn du sie in einem Öffnen-Dialog in Disbar auswählst, erhält Disbar nur auf diese Datei oder diesen Ordner Zugriff. Für den Ordner des Kontrollzentrums kommt die macOS-Erlaubnis für Daten anderer Apps hinzu. macOS merkt sich beides, und Disbar behält zusätzlich je ein „Security-Scoped Bookmark“. Die Mac-spezifischen Einstellungen von AXVisualSupportAgent brauchen keine Erlaubnis.
- **Alles andere funktioniert weiter:** Fokus, Live-Aktivitäten anderer Apps und das Öffnen der Mitteilungszentrale über die Uhr funktionieren wie gewohnt.
- **SIP bleibt aktiviert:** Disbar ändert nie Systemdateien und verlangt nicht, dass du den Systemintegritätsschutz deaktivierst.

</details>

## Mit Homebrew installieren

```bash
brew trust stuible/tap   # neuere Homebrew-Versionen fragen einmal, ob du Taps von Drittanbietern vertraust
brew install --cask stuible/tap/disbar
```

Öffne Disbar dann im Ordner „Programme“ und folge der Einrichtung oben. Disbar aktualisiert sich selbst, `brew upgrade` ist also nicht nötig. Mit `brew uninstall --cask disbar` entfernst du es.

## Disbar ohne Fenster öffnen

**Bei der Anmeldung öffnen** startet Disbar bereits im Hintergrund. Wenn du Disbar anders startest, etwa mit einem Skript oder einem anderen Launcher, verwende jedes Mal diesen Befehl:

```bash
open -gn -a Disbar --args --background
```

Läuft Disbar bereits, lässt der Befehl das Fenster unverändert. Um das Fenster zu sehen, öffne Disbar wie gewohnt.

Falls du den früheren Befehl verwendet hast, ergänze `-gn` in deinem Skript. `-g` hält Disbar im Hintergrund und `-n` sorgt dafür, dass macOS `--background` an einen neuen Prozess übergibt. Dieser Prozess beendet sich, wenn Disbar bereits läuft. Ohne `-n` kann macOS das Argument verwerfen und das Fenster öffnen.

## Hilf mit, Disbar zu übersetzen

Füge deine Sprache hinzu oder verbessere eine vorhandene mit einem Pull Request. Der gesamte Text steht in einer Datei, und du brauchst kein Xcode. **[So übersetzt du Disbar (auf Englisch)](../Localization/README.md)**

## Aus dem Quellcode bauen (für Entwickler)

### Voraussetzungen

- **macOS 27.3 oder neuer** (Apple Silicon)
- **Xcode 27.3 oder neuer**, mit `xcode-select` ausgewählt. Die Command Line Tools allein können weder den SwiftUI-Code noch die Übersetzungen von Disbar kompilieren.
  - `build.sh` lädt beim ersten Ausführen [Sparkle](https://sparkle-project.org) (für automatische Updates) in den Ordner `Vendor/`.
  - `build.sh` kompiliert das Icon-Composer-Paket für macOS 27 (`Assets/AppIcon.icon`) und die Übersetzungen (`Localization/Localizable.xcstrings`) in die App.

### Lokal bauen und ausführen

```bash
git clone https://github.com/stuible/disbar.git
cd disbar
chmod +x build.sh
./build.sh
```

Kopiere die fertige App nach `/Applications` und öffne sie:

```bash
rm -rf /Applications/Disbar.app
ditto build/Disbar.app /Applications/Disbar.app
open /Applications/Disbar.app
```

### Codesignatur und dauerhafte Zugriffsrechte

`build.sh` sucht in deinem Schlüsselbund automatisch in dieser Reihenfolge nach einer Signaturidentität (oder du gibst sie mit `SIGN_IDENTITY="Your Cert" ./build.sh` selbst an):

1. `Developer ID Application:` signiert mit `--options runtime --timestamp` (bereit für die Notarisierung).
2. `Apple Development:` erhält die Erlaubnis **Umgehen von Schutzfunktionen für System und Apps** über lokale Builds hinweg.
3. Ad hoc (`-`): Ausweichlösung, wenn kein Zertifikat installiert ist (macOS verlangt die Erlaubnis nach jedem Build erneut).

macOS knüpft den Dateizugriff und die Erlaubnis zum Umgehen von Schutzfunktionen an die Signaturidentität und die Bundle-ID von Disbar. Um die Einrichtung von Grund auf zu testen, ohne die Zugriffsrechte einer installierten Kopie zu berühren, kopiere den Build in einen Pfad, der `/build/` enthält (von überall sonst bietet Disbar an, sich in den Ordner „Programme“ zu bewegen), gib ihm einen anderen `CFBundleIdentifier` und signiere ihn erneut ad hoc. Ad hoc signierte Kopien blenden das Menüleistensymbol langsamer aus und ein als ein signierter Build in /Applications. Prüfe die Geschwindigkeit deshalb mit einem signierten Build.

### Einen Release-Build manuell notarisieren

Wenn du ein Zertifikat vom Typ `Developer ID Application` und ein eingerichtetes Schlüsselbundprofil für `notarytool` hast:

```bash
./build.sh
ditto -c -k --sequesterRsrc --keepParent build/Disbar.app /tmp/Disbar-notary.zip
xcrun notarytool submit /tmp/Disbar-notary.zip --keychain-profile "YOUR_PROFILE" --wait
xcrun stapler staple build/Disbar.app
spctl --assess --type execute --verbose=4 build/Disbar.app
```

## Danksagung

- **Ausblenden des Menüleistensymbols:** Die Einstellung `NSStatusItem VisibleCC Item-0` hat [u/JBMLHHT](https://www.reddit.com/user/JBMLHHT/) in [diesem Beitrag auf r/MacOSBeta](https://www.reddit.com/r/MacOSBeta/comments/1yalagn/) gefunden, einen aktualisierten Befehl hat [@itspdfu geteilt](https://x.com/itspdfu/status/2127992406125498643). Das Skript für die Liste `trackedApplications` des Kontrollzentrums stammt aus dem Beitrag zu macOS 27.3 RC auf [r/MacOSBeta](https://www.reddit.com/r/MacOSBeta/).
- **Zugriff ohne Festplattenvollzugriff:** [NoLive (`syscl/NoLive`)](https://github.com/syscl/NoLive) von [@syscl](https://github.com/syscl) hat gezeigt, dass sich der Zugriff für einzelne Dateien erlauben lässt. [@Ein-Tim](https://github.com/Ein-Tim) hat uns darauf hingewiesen, und [@adinklotz](https://github.com/adinklotz) hat in [#11](https://github.com/stuible/disbar/issues/11) um weniger weitreichende Zugriffsrechte gebeten.
- **Erkennen neuer Live-Aktivitäten:** Die Idee, das Unified Log zu nutzen, ist von [Dimble (`fif7y/dimble`)](https://github.com/fif7y/dimble) inspiriert.
- **Automatische Updates:** [Sparkle](https://sparkle-project.org).

## Lizenz

[MIT](../LICENSE)
