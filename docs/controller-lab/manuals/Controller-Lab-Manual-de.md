# Controller Lab — Vollständiges Handbuch

Deutsch | 9. Dezember 2026

Wähle USB, LLAPI oder SNAC, prüfe Tasten und Sticks und erfahre, was die Testergebnisse bedeuten. Beginne mit deiner Anschlussart und führe anschließend die benötigten Tests durch.

**Aktualisiert für die Entwicklungsversion 1.1.3.** Der am 9. Dezember 2026 überprüfte öffentliche Download ist weiterhin **1.1.2**. Die Quellenauswahl im Hauptmenü, die Anzeige `INSERT CONTROLLER` und die überarbeitete N64-Zeichnung in dieser Anleitung gehören zu 1.1.3. Diese Version ist noch nicht als geprüftes öffentliches Paket verfügbar. Wenn du 1.1.2 verwendest, nutze die folgende Tabelle der Menünamen.

## Was ändert sich in 1.1.3?

- **Eingänge im Hauptmenü wählen:** `User port mode`, `P1 input` und `P2 input` machen die Auswahl zwischen USB, LLAPI und SNAC sichtbar.
- **Ausgewählte Quellen auf der Übersicht ablesen:** Die Kopfzeile zeigt den Eingang jedes Spielers und gegebenenfalls den nativen Adapter an.
- **Auf einen LLAPI-Controller warten:** `INSERT CONTROLLER` ersetzt die Zeichnung, solange für einen aktivierten LLAPI-Eingang kein gültiger Bericht vorliegt.
- **Die überarbeitete N64-Zeichnung ansehen:** Ein längerer mittlerer Griff, kürzere Außengriffe und eine achteckige Stickführung machen den Controller leichter erkennbar. Die Tasten- und Achsentests behalten ihre bisherige Bedeutung.

Die neueste Revision verfeinert die N64-Abbildung. Die Saturn-Zeichnungen und das Verhalten der USB-, LLAPI- und SNAC-Tests bleiben unverändert.

## 1. Controller Lab installieren und öffnen

Controller Lab ist ein experimenteller, eigenständiger MiSTer-Core mit zwei Controller-Feldern auf dem Bildschirm. Er benötigt weder ein Spiele-ROM noch SDRAM.

1. Installiere das neueste geprüfte Controller-Lab-Paket aus der [offiziellen Distribution](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer). Das überprüfte öffentliche Paket ist derzeit [1.1.2](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md). Wenn du bereits deren Update-All-Kanal nutzt, aktualisiere diesen Kanal. Für eine manuelle Installation entpackst du das vollständige [Paket 1.1.2 für das SD-Stammverzeichnis](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/1.1.2/Controller_Lab_MiSTer_20261209.zip) in das Stammverzeichnis der MiSTer-SD-Karte und behältst dabei die Ordnerstruktur bei.
2. Öffne **SNAC+LLAPI Enhanced → Utilities → Controller Lab**.
3. Lasse eine normale USB-Tastatur angeschlossen. Drücke `F12`, um das MiSTer-Menü zu öffnen.
4. Wähle unten deine Anschlussart. Schließe das Menü, um die Aktivität der Tasten und Sticks zu beobachten.

Die Core-Datei wird unter `_SNAC+LLAPI Enhanced/_Utilities/` installiert. Durch das Installieren oder Öffnen von Controller Lab wird keine Adapter-Firmware aktualisiert.

## Du verwendest das verfügbare Paket 1.1.2?

Das öffentliche Paket 1.1.2 verwendet die folgenden älteren Menünamen. Die Eingangsauswahl befindet sich unter `Connections` und `Controllers`; die neue Auswahl im Hauptmenü und die Anzeige `INSERT CONTROLLER` erfordern 1.1.3.

| Im Menü der installierten Version 1.1.2 | In dieser Anleitung für 1.1.3 |
| --- | --- |
| `Connections` | `LLAPI / SNAC setup` |
| `Connections → User port` | `User port mode` im Hauptmenü |
| `Controllers → Edit port → Source: User port / MiSTer USB` | `P1 input` / `P2 input` im Hauptmenü, mit `LLAPI` oder `SNAC` und `USB (MiSTer)` |
| `Connections → Protocol` | `SNAC system` |
| `Controllers` | `Controller settings` |
| `Guide` | `Diagram` |
| `Driver` | `LLAPI driver` |
| `Version` | `Driver version` |
| `Polling` | `Polling mode` |
| `ACK` | `ACK mode` |
| `Autofire` | `Autofire tests` |
| `Analog` | `Analog calibration` |
| `Rumble` | `Rumble tests` |
| `Options` | `General options` |
| `Firmware` | `BlisSTer firmware` |

## 2. Anschlussart des Controllers auswählen

Die erste Menügruppe heißt USB / LLAPI / SNAC. User port mode wählt die native Verbindung aus; P1 input und P2 input bestimmen die Quelle für das jeweilige Controller-Feld. USB bleibt für beide Spieler unabhängig verfügbar.

**Eine gemeinsame native Verbindung:** LLAPI und SNAC können nicht gleichzeitig über USER I/O laufen. USB kann parallel zu LLAPI oder SNAC verwendet werden. Ein USER-I/O-Anschluss in USB-Form ist kein normaler USB-Anschluss, und eine Controller-Buchse in HDMI-Form ist kein HDMI-Videoanschluss.

![Logische Anschlussübersicht: USB am MiSTer-USB-Anschluss, LLAPI über BlisSTer oder GPA Advanced und SNAC über einen kompatiblen Adapter an USER I/O.](../assets/connections-de.png)

Anschlussübersicht ohne elektrische Pinbelegung. LLAPI und SNAC nutzen alternativ denselben USER-I/O-Anschluss; USB kann für jeden Spieler unabhängig gewählt werden.

## USB-Controller oder USB-Adapter

1. Verbinde deinen USB-Controller oder Adapter mit einem normalen MiSTer-USB-Anschluss oder USB-Hub.
2. Stelle `P1 input` oder `P2 input` auf `USB (MiSTer)`.
3. Konfiguriere bei Bedarf die logischen Bedienelemente mit `Define joystick buttons` in MiSTer.
4. Schließe das Menü und drücke jede Taste.

USB zeigt immer ein generisches Gamepad. Controller Lab empfängt die von MiSTer zugeordneten Eingabewerte. Daher kann es weder das USB-Modell erkennen noch bestätigen, ob ein unbetätigter USB-Controller angeschlossen ist. Die Beobachtung der USB-Eingaben pausiert, solange das Menü geöffnet ist.

## LLAPI mit BlisSTer

1. Verbinde BlisSTer gemäß seiner Hardware-Anleitung mit dem dafür vorgesehenen MiSTer-USER-I/O-Anschluss. Schließe den Controller mit dem passenden BlisSTer-Controllerkabel an.
2. Wähle `User port mode: LLAPI` und stelle die benötigten Eingänge `P1 input` und/oder `P2 input` auf `LLAPI`.
3. Öffne `LLAPI / SNAC setup` und wähle `LLAPI adapter: BlisSTer 2P`.
4. Beginne mit `Diagram: Auto` und den Standardeinstellungen für Enhanced 1.2. Schließe das Menü und prüfe die erkannte Controller-Familie und die Eingabeaktivität.

BlisSTer stellt zwei native LLAPI-Anschlüsse bereit. Du kannst auch einen LLAPI-Eingang und einen USB-Eingang verwenden.

## LLAPI mit GamerPro Advanced

1. Verwende den dokumentierten [LLAPI-Pegelwandler](https://ultimatemister.com/product/gamerpro-level-shifter/) und die passende Verkabelung zwischen GPA und dem dafür vorgesehenen USER-I/O-Anschluss von MiSTer.
2. Wähle `User port mode: LLAPI` und `P1 input: LLAPI`.
3. Wähle unter `LLAPI / SNAC setup` die Einstellung `LLAPI adapter: GPA Adv. 1P`.
4. Verwende P1 für den nativen Controller. Wenn du zusätzlich einen USB-Controller benötigst, wähle `P2 input: USB (MiSTer)`.

GPA verwendet hier einen nativen LLAPI-Anschluss. Ein nativer P2 wird ausgegraut, weil dieser Anschluss nicht verfügbar ist. Der Enhanced-Modus verwendet für diese Verbindung Extended ACK. Den normalen USB-Modus von GPA testest du anhand der USB-Anleitung oben.

## Natives SNAC

1. Verbinde die passende SNAC-Schnittstelle und den Controller-Adapter gemäß dessen Verdrahtungsanleitung mit USER I/O.
2. Wähle `User port mode: SNAC` und stelle den gewünschten Spielereingang auf `SNAC`.
3. Öffne `LLAPI / SNAC setup`. Wähle die passenden Einstellungen für `SNAC system` und `Adapter`.
4. Wähle für einen klassischen Adapter mit einem Anschluss `Classic 1P`. Bei dedizierter N64-Verkabelung mit vier Anschlüssen wählst du die gewünschte `N64 bank`: `Ports 1-2` oder `Ports 3-4`.
5. Schließe das Menü und teste die Bedienelemente.

Die verfügbaren Leser decken NES/Famicom, SNES, Mega Drive mit 3/6 Tasten, Master System, PC Engine mit 2/6 Tasten, Saturn Digital/3D, Atari 2600/7800, PlayStation und Nintendo 64 ab. Prüfe die Verkabelung und Anschlussgrenzen in der [Protokoll- und Adaptertabelle](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/SNAC.md); ein verfügbares Profil ist keine Zertifizierung sämtlicher physischer Adapter.

Natives SNAC ist experimentell. Diese Version bietet weder natives SNAC-Rumble noch Speicherkarten-/Pak-Operationen, Positionstests für Lightguns, Multitap-Operationen oder einen SNAC8-Modus mit acht Signalen. Protokolle außerhalb der Tabelle, darunter GameCube und Dreamcast, sind in diesem Core nicht als SNAC-Optionen verfügbar.

## 3. Die benötigte Einstellung finden

| Menü | Verwendungszweck |
| --- | --- |
| `LLAPI / SNAC setup` | Adaptertyp, SNAC-System, Verkabelung und N64-Anschlussgruppe. |
| `Controller settings` | `Edit port` auswählen, den Anschluss aktivieren, seine Darstellung wählen und LLAPI-Treiber oder Tastenzuordnung einstellen. |
| `Autofire tests` | Ein rohes Tastenbit, den Generatormodus und die Testfrequenz auswählen. |
| `Analog calibration` | Stick-Mittelstellungen erfassen und die angezeigte Totzone, Achsenumkehr oder Stick-Reihenfolge anpassen. |
| `Rumble tests` | Einen kurzen Vibrationstest anfordern oder beide Tests stoppen. |
| `General options` | Eingaben aktivieren, Verhalten nativer Eingaben bei geöffnetem Menü, LLAPI-Testsynchronisation und Zurücksetzen der Statistik. |
| `BlisSTer firmware` | Das Firmware-Paket des Begleitprogramms prüfen und dessen gesonderten, kontrollierten Aktualisierungsvorgang aufrufen. |

Mit `Edit port` wechselst du den Spieler, dessen Detaileinstellungen du bearbeitest. Wähle USB, LLAPI oder SNAC über `P1 input` und `P2 input` im Hauptmenü.

![Controller-Lab-Menü 1.1.3 mit der Quellenauswahl für USB, LLAPI und SNAC](../assets/menu.png)

Aus den Menüdefinitionen von Version 1.1.3 erzeugte Vorschau über simulierten Controller-Daten; kein Foto echter Hardware.

## 4. Die Controller-Anzeige verstehen

Jedes Feld zeigt die ausgewählte Quelle, die Controller-Abbildung, die Tastenaktivität, Analogwerte und Testergebnisse. Gedrückte Bedienelemente leuchten auf, wenn die ausgewählte Zuordnung eine dokumentierte Belegung enthält. Die RAW-Leiste zeigt die Eingabebits auch dann an, wenn die Bezeichnung einer physischen Taste unbekannt ist.

- **LLAPI:** Auto folgt der vom Adapter gemeldeten Controller-Familie. Die Kabelbeschreibung nennt eine kompatible Familie; das passive Kabel identifiziert sich nicht selbst.
- **USB:** die Abbildung stellt die logischen Gamepad-Bedienelemente von MiSTer dar.
- **SNAC:** die Abbildung folgt dem gewählten Protokoll. Eine Abbildung allein bestätigt nicht, dass ein passiver Controller angeschlossen ist.
- **Ausgegrauter P2:** die ausgewählte native Konfiguration stellt nur einen nutzbaren Anschluss bereit. Mit `P2 input: USB (MiSTer)` wird dieser logische USB-Eingang verfügbar.

**Zeitwerte beschreiben Eingabeberichte.** LLAPI-Intervalle und Berichtsalter beschreiben die Kommunikation mit dem Adapter. USB-Intervalle beschreiben beobachtete Änderungen der logischen Eingabewerte von MiSTer. Sie messen weder die Latenz zwischen Tastendruck und Bildschirmanzeige noch die USB-Abfragerate.

![Simulierte Übersicht von Controller Lab 1.1.3 mit der überarbeiteten N64-Abbildung und gültigen LLAPI-Berichten für beide Spieler.](../assets/dashboard.png)

Synthetische RTL-Simulation der neuesten Revision 1.1.3: Beide LLAPI-Eingänge haben gültige Berichte und zeigen die überarbeitete N64-Zeichnung. Dies ist eine Vorschau und kein Test auf einem physischen MiSTer.

## Was bedeutet INSERT CONTROLLER?

In Version 1.1.3 blendet ein aktivierter LLAPI-Eingang ohne gültigen Controller-Bericht die vorherige Controller-Abbildung aus und zeigt `INSERT CONTROLLER` an. Sobald wieder gültige Berichte eintreffen, erscheint die erkannte Abbildung erneut.

Das bedeutet, dass der Core auf einen gültigen LLAPI-Bericht wartet. Ein lockeres Kabel, eine unterbrochene Verbindung oder ein abgezogener Controller können diesen Zustand verursachen. Bewusst deaktivierte Eingänge, Umschaltvorgänge, pausierte Tests und nicht verfügbare Anschlüsse haben eigene Zustände. USB und passives SNAC verwenden dies nicht zur Erkennung einer physischen Verbindung.

![LLAPI-Spieler 1 wartet auf einen Controller-Bericht; die vorherige Abbildung wurde entfernt](../assets/unplug.png)

Simulierter Wartezustand in Version 1.1.3: Die alte Abbildung verschwindet, während P1 auf einen gültigen LLAPI-Bericht wartet.

## Die überarbeitete N64-Zeichnung verstehen

Die N64-Abbildung hat jetzt ein schmaleres Gehäuse, einen längeren mittleren Griff und kürzere Außengriffe. Der Stick besitzt eine achteckige Führung und eine kleine graue Kappe. Die kleine Anzeige `Z` steht für den rückseitigen Trigger.

Die Abbildung behält alle vierzehn definierten Tastenfunktionen und die vorhandenen Achsen `ST-X` / `ST-Y` bei. Die überarbeiteten Proportionen ändern weder die Tastenbelegung noch die Kalibrierung oder die Kompatibilität. Die Saturn-Zeichnungen bleiben unverändert.

![Aus dem Quellcode erzeugte Grafikvorschau des überarbeiteten N64-Controllers neben dem unveränderten Saturn-Digital-Controller.](../assets/n64.png)

Aus dem Quellcode von 1.1.3 erzeugte Grafikvorschau: links der überarbeitete N64, rechts der unveränderte Saturn Digital. Weder ein Foto noch eine Aufnahme von einem physischen MiSTer.

## 5. Tasten, Sticks, Autofire und Rumble testen

## Tasten und Richtungen

Drücke jede Richtung und jede Taste einzeln und probiere anschließend Kombinationen aus. Prüfe, ob die entsprechende Anzeige beim Drücken aktiviert und beim Loslassen wieder gelöscht wird. Wenn eine Taste ein RAW-Bit ändert, die Bezeichnung aber nicht stimmt, prüfe zuerst die Zuordnung, bevor du von einem defekten Controller ausgehst.

Bei LLAPI sind `Diagram`, `Button map` und `LLAPI driver` getrennte Einstellungen. Eine passende Abbildung belegt keine korrekte Firmware-Zuordnung. Wähle eine 3.x- oder 4.x-Zuordnung nur, wenn du weißt, dass sie zum Adapter passt; `Unknown` behält die Rohanzeigen für unklare Belegungen bei. Eine Änderung der Zuordnung flasht keine Firmware.

## Analogsticks und Kalibrierung

1. Bewege jeden Stick langsam durch seinen gesamten Bereich und lasse ihn anschließend in die Mittelstellung zurückkehren. Beobachte die Rohwerte und den Wertebereich.
2. Lasse die Sticks in der Mittelstellung, **bevor du das Menü öffnest**, insbesondere bei USB.
3. Öffne `Analog calibration` und verwende `Capture center` für den richtigen Spieler.
4. Wähle `Display: Calibrated`. Beginne mit einer kleinen `Deadzone`; verfügbar sind 0, 2, 4, 8 und 16.
5. Verwende `Invert X`, `Invert Y` oder `Swap sticks` nur bei Bedarf. Schließe das Menü und vergleiche die Ergebnisse.

USB erfasst die zuletzt beobachteten Stick-Werte vor dem Öffnen des Menüs. Die Kalibrierung verändert die angezeigten X/Y-Werte der Sticks innerhalb von Controller Lab; sie kalibriert weder den Adapter noch andere Cores. Die Rohwerte bleiben verfügbar.

## Autofire

1. Beobachte die RAW-Aktivität und ermittle das Tastenbit, das du testen möchtest.
2. Wähle unter `Autofire tests` dieses `Raw bit` und stelle `Generator: Hold` ein.
3. Wähle `Rate`: 5, 10, 15, 20 oder 30 Hz.
4. Lasse die Taste los und drücke sie anschließend erneut und halte sie gedrückt. Vergleiche Roheingabe, erzeugte Ausgabe und Impulszähler.
5. Stelle den Generator nach Abschluss auf `Off`.

Nach dem Aktivieren des Tests, einer Einstellungsänderung oder dem erneuten Verbinden ist ein erneutes Loslassen und Drücken erforderlich. Dies ist ein sichtbares Labortestsignal; es schreibt keine Turbo-Einstellung in den Controller und aktiviert kein Autofire in einem anderen Core.

## Rumble

Öffne `Rumble tests` und verwende `Test port 1` oder `Test port 2`. Mit `Stop both tests` stoppst du die Testanforderungen des Cores. Manuelle Tests verwenden auf der Host-Seite ein kurzes Zeitfenster von etwa 250 ms.

- **LLAPI:** die automatische Option `LLAPI auto PSX-N64` ist standardmäßig eingeschaltet und fordert einen kurzen Test an, nachdem eine stabile unterstützte Kennung empfangen wurde. N64 benötigt ein Rumble Pak.
- **USB:** wähle `USB motors: Both`, `Large` oder `Small`. MiSTer Main, seine Rumble-Option und das angeschlossene Gerät müssen die Anforderung unterstützen.
- **SNAC:** natives Rumble ist in dieser Version nicht implementiert.

Eine angezeigte Anforderung oder ein Sendestatus bestätigt keine tatsächliche Motorbewegung. `Duration byte` und `Level byte` sind Firmware-Parameterwerte und keine kalibrierten physikalischen Einheiten.

## 6. Erweiterte LLAPI-Optionen

Behalte für eine erste Prüfung die Standardeinstellungen **Enhanced 1.2 / Immediate / Extended ACK / Auto** bei. Ändere immer nur eine Option, wenn du das Verhalten vergleichen möchtest.

- `Legacy + Josh` bewahrt den ursprünglichen LLAPI-Transport und Joshs Rumble-Ansteuerung.
- `Enhanced 1.2` ist der beibehaltene Enhanced-Treiber; `Enhanced 1.3 EXP` ist eine separate experimentelle Transportoption.
- Die Treiberauswahl ist unabhängig von der Adapter-Firmware. Legacy bedeutet nicht Firmware 3.x, und Enhanced bedeutet nicht Firmware 4.x.
- `LLAPI sync` wählt eine Synchronisationsquelle für Tests. Dadurch wird weder die Videoausgabe auf 50 Hz umgestellt noch ein 15-kHz-CRT-Modus erzeugt.
- `User port OSD` legt fest, ob native Tests bei geöffnetem Menü weiterlaufen oder pausieren. Die USB-Beobachtung hat eine eigene Menüpause.

Verwende `Clear statistics`, um nach Prüfung der Konfiguration eine neue Messung zu beginnen. Der Profilkatalog und die Abbildungen beschreiben verfügbare Testreferenzen; sie sind keine Liste physisch zertifizierter Controller.

## 7. BlisSTer-Firmware: Paketprüfung

Für normale Controller-Tests musst du den Firmware-Bereich nicht öffnen. Das optionale Firmware-Begleitprogramm ist **ausschließlich für BlisSTer** bestimmt; die Programmierung der GPA-Firmware ist nicht enthalten.

Wenn das vollständige Paket installiert ist, findest du das Installationsprogramm des Begleitprogramms unter **Scripts → llapi_tool_firmware_install**. Das Hilfsprogramm startet im Modus `CHECK-ONLY`. Das Öffnen des Cores, das Aktivieren des Firmware-Modus oder die Auswahl von `Check package` flasht den Adapter nicht.

Das dokumentierte Paket enthält das Firmware-Abbild `3.0.034.1`; daraus lässt sich nicht ableiten, welche Version bereits auf deinem Adapter installiert ist. Die tatsächliche Programmierung ist ein gesonderter experimenteller Vorgang mit ausdrücklich freigeschaltetem Hilfsprogramm und RESET-Bestätigungen. Die Validierung des Flash-Vorgangs auf echter Hardware steht noch aus. Lies die [ausführliche Anleitung zum Firmware-Begleitprogramm](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/firmware/README.md), bevor du eine Aktualisierung in Betracht ziehst.

## Fehlerbehebung

| Beobachtung | Was du prüfen solltest |
| --- | --- |
| Keine Tastenaktivität | Prüfe P1/P2 input, die Adaptereinstellung und das Kabel. Prüfe bei USB die MiSTer-Zuordnung und schließe das Menü. |
| P2 ist ausgegraut | Prüfe die Anzahl verfügbarer nativer Anschlüsse. GPA und Konfigurationen mit Classic 1P verwenden P1. Wähle bei Bedarf USB für P2. |
| Die Abbildung stimmt, aber die Bezeichnungen sind falsch | Prüfe die LLAPI-Tastenzuordnung. Nutze die RAW-Aktivität, um die eintreffende Eingabe zu identifizieren. |
| INSERT CONTROLLER bleibt sichtbar | Prüfe den Sitz des Controller-Steckers, das richtige Kabel, den Adaptermodus und die USER-I/O-Verbindung. Die Meldung bedeutet, dass kein gültiger LLAPI-Bericht eingetroffen ist. |
| Die SNAC-Abbildung bleibt ohne Controller sichtbar | Sie stellt das ausgewählte Protokoll dar. Passives SNAC kann die Anwesenheit eines Controllers nicht zuverlässig ableiten. |
| USB-Sticks reagieren im Menü nicht | Schließe das Menü. Bringe die Sticks in die Mittelstellung, bevor du es zur Erfassung der Mittelstellung erneut öffnest. |
| Autofire startet nicht | Wähle das aktive Rohbit, aktiviere Hold und lasse die Taste anschließend los, bevor du sie erneut drückst. |
| Rumble wird angefordert, aber es erfolgt keine Vibration | Prüfe je nach Anschluss Geräteunterstützung, Zubehör, Stromversorgung und USB-Rumble-Einstellungen. Eine Anforderung ist keine Motorrückmeldung; natives SNAC-Rumble ist nicht verfügbar. |
| Die Menüs sehen anders aus | Prüfe die auf dem Bildschirm angezeigte Controller-Lab-Version. Diese Anleitung beschreibt Version 1.1.3. |

## Downloads und Referenzanleitungen

- [Offizielle Controller-Lab-Distribution und Versionsinformationen](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer)
- [Vollständige Referenz für Controller Lab 1.1.3](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/README.md)
- [Adapter und Grenzen der nativen Spieleranzahl](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/ADAPTERS.md)
- [Abdeckung von Controllern, Kabeln und Profilen](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/CABLE_PROFILE_COVERAGE.md)
- [SNAC-Tutorials und Support](https://ultimatemister.com/tutorials/snac/)
- [Einrichtungsanleitung für DaemonBite USB](https://ultimatemister.com/how-to-use-daemonbite-usb-controller-adapters-on-mister-fpga/)
- [Hinweise zur neuesten Revision 1.1.3 und zu den N64-Änderungen](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/REVISION-1.1.3.md)
- [Versionshinweise und Installationspakete zur öffentlichen Version 1.1.2](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md)

## Brauchst du Hilfe bei einem Test?

[Kontaktiere den Ultimate-MiSTer-Support](https://ultimatemister.com/contact-us/) und gib die Controller-Lab-Version, Anschlussart, Adapter- und Controller-Modell, das Kabel sowie die ausgewählten P1/P2-Eingänge an. Füge ein Foto des vollständigen Bildschirms hinzu. Nenne bei einem LLAPI-Zuordnungsproblem auch den gewählten Treiber, die ID-Tabelle und die Tastenzuordnung. Beschreibe, was du gedrückt hast und was angezeigt wurde.

---

Am 9. Dezember 2026 für die neueste Entwicklungsversion 1.1.3 aktualisiert. Das überprüfte öffentliche Paket bleibt 1.1.2. Die Menünamen bleiben auf Englisch, damit sie mit dem MiSTer-Bildschirm übereinstimmen. Abbildungen sind als Vorschauen oder Simulationen gekennzeichnet; die Kompatibilität hängt vom genauen Controller, Adapter, Kabel und der Firmware ab.
