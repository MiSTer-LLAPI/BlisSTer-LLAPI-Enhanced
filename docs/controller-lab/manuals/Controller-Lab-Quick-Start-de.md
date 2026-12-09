# Controller Lab — Kurzanleitung

Deutsch | 9. Dezember 2026

**Öffentliches Paket: 1.1.2. Entwicklungsanleitung: 1.1.3.** Der am 9. Dezember 2026 geprüfte öffentliche Download ist Version 1.1.2. Die neue Quellenauswahl im Hauptmenü und die Anzeige `INSERT CONTROLLER` gehören zu 1.1.3. Dafür gibt es noch kein qualifiziertes öffentliches Paket. Unten stehen die Menüpfade beider Versionen.

## 1. Controller Lab installieren und öffnen

1. Installiere das öffentliche Paket aus der [offiziellen Distribution](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer) über deren Update-All-Kanal oder entpacke das vollständige SD-Root-Paket im Stammverzeichnis der SD-Karte. Ein Spiele-ROM oder SDRAM ist nicht nötig.
2. Öffne **SNAC+LLAPI Enhanced → Utilities → Controller Lab**.
3. Öffne mit `F12` auf einer USB-Tastatur das Menü und wähle den Anschluss. Schließe das Menü, um Eingaben zu beobachten.

## 2. Anschlussart des Controllers auswählen

![Logische Anschlussübersicht: USB am MiSTer-USB-Anschluss, LLAPI über BlisSTer oder GPA Advanced und SNAC über einen kompatiblen Adapter an USER I/O.](../assets/connections-de.png)

Anschlussübersicht ohne elektrische Pinbelegung. LLAPI und SNAC nutzen alternativ denselben USER-I/O-Anschluss; USB kann für jeden Spieler unabhängig gewählt werden.

| Anschluss | Einrichtung und verfügbare Eingaben |
| --- | --- |
| **USB** | Nutze einen normalen USB-Anschluss. Wähle `USB (MiSTer)` für den Spieler und bei Bedarf `Define joystick buttons` zur Tastenbelegung. |
| **BlisSTer** | Nutze den vorgesehenen USER-I/O-Anschluss. Wähle `LLAPI` und `BlisSTer 2P`. Native Eingaben für P1 und P2 sind verfügbar. |
| **GamerPro Advanced** | Nutze den dokumentierten Pegelwandler und die passende USER-I/O-Verkabelung. Wähle `LLAPI` und `GPA Adv. 1P`. Nutze P1 nativ; P2 kann USB verwenden. |
| **SNAC** | Nutze eine kompatible Schnittstelle an USER I/O. Wähle `SNAC` sowie das passende System und den Adapter. Für einen klassischen Ein-Port-Adapter gilt `Classic 1P`; eine dedizierte N64-Vier-Port-Verkabelung nutzt `Ports 1-2` / `Ports 3-4`. |

**Eine gemeinsame native Verbindung:** LLAPI und SNAC können nicht gleichzeitig über USER I/O laufen. USB kann parallel zu LLAPI oder SNAC verwendet werden. Ein USER-I/O-Anschluss in USB-Form ist kein normaler USB-Anschluss, und eine Controller-Buchse in HDMI-Form ist kein HDMI-Videoanschluss.

## 3. Bedienelemente in deiner Version finden

| Einstellung | Öffentliche Version 1.1.2 | Entwicklung 1.1.3 |
| --- | --- | --- |
| Nativer Modus | `Connections → User port` | `User port mode` im Hauptmenü |
| Eingabequelle des Spielers | `Controllers → Edit port → Source: User port / MiSTer USB` | `P1 input` / `P2 input` im Hauptmenü |
| Adapter und SNAC-System | Unter `Connections`; das SNAC-System heißt `Protocol` | Unter `LLAPI / SNAC setup`; wähle `SNAC system` |
| Tests | `Analog` / `Autofire` / `Rumble` | `Analog calibration` / `Autofire tests` / `Rumble tests` |

## 4. Tests durchführen

1. **Tasten:** Drücke jede Richtung und Taste und lasse sie wieder los. Reagiert RAW bei falscher Beschriftung, prüfe die Tastenbelegung.
2. **Sticks:** Bewege sie über den gesamten Bereich und zentriere sie vor dem Öffnen des Menüs. Nutze `Capture center` und vergleiche mit `Display: Calibrated`. Dies ändert die Anzeige innerhalb von Controller Lab.
3. **Autofire:** Wähle das aktive `Raw bit`, `Generator: Hold` und eine unterstützte `Rate` zwischen 5 und 30 Hz. Lass los, drücke erneut und halte die Taste. Stelle danach wieder auf `Off`.
4. **Rumble:** Nutze `Test port 1` / `Test port 2` und stoppe die Anforderungen mit `Stop both tests`. N64 benötigt ein Rumble Pak. USB erfordert Unterstützung durch MiSTer Main und das Gerät; natives SNAC-Rumble ist nicht implementiert.

## Ergebnisse verstehen

**P2 ausgegraut:** Prüfe die Anzahl nativer Ports oder wähle USB für P2. **Keine USB-Aktivität:** Schließe das Menü und prüfe die Tastenbelegung.

**INSERT CONTROLLER in 1.1.3:** Ein gültiger LLAPI-Bericht fehlt; prüfe Kabel und Verbindung. USB zeigt ein allgemeines Bild, passives SNAC das gewählte Protokoll. Die Bilder bestätigen keine physische Verbindung.

**Messgrenzen:** Berichtsintervalle sind keine Latenz zwischen Tastendruck und Bildschirm. Eine gesendete Rumble-Anforderung ist keine Rückmeldung vom Motor. Normale Tests erfordern kein Flashen der Firmware.

## Vollständige Anleitung und Support

Das [vollständige Handbuch](Controller-Lab-Manual-de.pdf) erklärt alle Menüs, SNAC-Grenzen, Tastenbelegung und den experimentellen Firmware-Ablauf. Nenne dem [Support](https://ultimatemister.com/contact-us/) Version, Anschluss, Controller und Adapter, Einstellungen und füge ein Foto des gesamten Bildschirms bei.

Am 9. Dezember 2026 für die neueste Entwicklungsversion 1.1.3 aktualisiert. Das überprüfte öffentliche Paket bleibt 1.1.2. Die Menünamen bleiben auf Englisch, damit sie mit dem MiSTer-Bildschirm übereinstimmen. Abbildungen sind als Vorschauen oder Simulationen gekennzeichnet; die Kompatibilität hängt vom genauen Controller, Adapter, Kabel und der Firmware ab.
