# Controller Lab — Guida rapida

Italiano | 9 dicembre 2026

**Pacchetto pubblico: 1.1.2. Guida di sviluppo: 1.1.3.** Il download pubblico verificato il 9 dicembre 2026 è la versione 1.1.2. I nuovi selettori nel menu principale e la schermata `INSERT CONTROLLER` appartengono alla versione 1.1.3, non ancora disponibile come pacchetto pubblico qualificato. Qui sotto sono indicate entrambe le posizioni dei menu.

## 1. Installa e apri Controller Lab

1. Installa il pacchetto pubblico dalla [distribuzione ufficiale](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer) tramite il relativo canale Update All, oppure estrai il pacchetto SD-root completo nella radice della scheda SD. Non servono ROM di gioco né SDRAM.
2. Apri **SNAC+LLAPI Enhanced → Utilities → Controller Lab**.
3. Premi `F12` su una tastiera USB per aprire il menu e scegliere il collegamento. Chiudi il menu per osservare gli input.

## 2. Scegli come è collegato il controller

![Schema logico dei collegamenti: USB alla porta USB del MiSTer, LLAPI tramite BlisSTer o GPA Advanced e SNAC tramite un adattatore compatibile a USER I/O.](../assets/connections-it.png)

Schema dei collegamenti, senza piedinatura elettrica. LLAPI e SNAC sono alternative sulla stessa porta USER I/O; USB può essere selezionato separatamente per ciascun giocatore.

| Collegamento | Configurazione e input disponibili |
| --- | --- |
| **USB** | Usa una normale porta USB. Scegli `USB (MiSTer)` per il giocatore e usa `Define joystick buttons` se occorre configurare la mappatura. |
| **BlisSTer** | Usa il collegamento USER I/O dedicato. Seleziona `LLAPI` e `BlisSTer 2P`. Sono disponibili P1 e P2 nativi. |
| **GamerPro Advanced** | Usa il convertitore di livello e il cablaggio USER I/O documentati. Seleziona `LLAPI` e `GPA Adv. 1P`. Usa P1 nativo; P2 può usare USB. |
| **SNAC** | Usa un’interfaccia compatibile su USER I/O. Seleziona `SNAC` e il sistema e adattatore corrispondenti. Scegli `Classic 1P` per un adattatore classico a porta singola; N64 dedicato a quattro porte usa `Ports 1-2` / `Ports 3-4`. |

**Un unico collegamento nativo condiviso:** LLAPI e SNAC non possono funzionare contemporaneamente su USER I/O. USB può funzionare insieme a uno dei due. Un connettore USER I/O con forma USB non è una normale porta USB e una presa per controller con forma HDMI non è una connessione video HDMI.

## 3. Trovare i comandi nella propria versione

| Impostazione | Versione pubblica 1.1.2 | Sviluppo 1.1.3 |
| --- | --- | --- |
| Modalità nativa | `Connections → User port` | `User port mode` nel menu principale |
| Sorgente di input del giocatore | `Controllers → Edit port → Source: User port / MiSTer USB` | `P1 input` / `P2 input` nel menu principale |
| Adattatore e sistema SNAC | In `Connections`; il sistema SNAC è `Protocol` | In `LLAPI / SNAC setup`; usa `SNAC system` |
| Test | `Analog` / `Autofire` / `Rumble` | `Analog calibration` / `Autofire tests` / `Rumble tests` |

## 4. Eseguire i test

1. **Pulsanti:** premi e rilascia ogni direzione e pulsante. Se RAW reagisce ma il nome è errato, controlla la mappatura dei pulsanti.
2. **Stick:** percorri tutta la corsa, poi riportali al centro prima di aprire il menu. Usa `Capture center` e confronta con `Display: Calibrated`. Questa operazione modifica la visualizzazione in Controller Lab.
3. **Autofire:** seleziona il `Raw bit` attivo, `Generator: Hold` e una `Rate` supportata tra 5 e 30 Hz. Rilascia, premi di nuovo e tieni premuto. Al termine torna a `Off`.
4. **Vibrazione:** usa `Test port 1` / `Test port 2` e interrompi le richieste con `Stop both tests`. N64 richiede un Rumble Pak. USB necessita del supporto di MiSTer Main e del dispositivo; la vibrazione SNAC nativa non è implementata.

## Interpretare i risultati

**P2 in grigio:** controlla il numero di porte native o scegli USB per P2. **Nessuna attività USB:** chiudi il menu e verifica la mappatura.

**INSERT CONTROLLER in 1.1.3:** è in attesa di un report LLAPI valido; controlla il cavo e il collegamento. USB mostra un’immagine generica e SNAC passivo il protocollo selezionato. Le immagini non confermano la presenza fisica.

**Limiti delle misure:** gli intervalli dei report non sono la latenza dal pulsante allo schermo. Una richiesta di vibrazione inviata non conferma il movimento del motore. I test normali non richiedono la scrittura del firmware.

## Istruzioni complete e supporto

Il [manuale completo](Controller-Lab-Manual-it.pdf) descrive tutti i menu, i limiti SNAC, la mappatura e la procedura sperimentale del firmware. Per il [supporto](https://ultimatemister.com/contact-us/), indica versione, collegamento, controller e adattatore, impostazioni e allega una foto dell’intera schermata.

Aggiornata il 9 dicembre 2026 all'ultima revisione di sviluppo 1.1.3. Il pacchetto pubblico verificato rimane la versione 1.1.2. I nomi dei menu restano in inglese per corrispondere alla schermata di MiSTer. Le illustrazioni sono indicate come anteprime o simulazioni; la compatibilità dipende dall'esatto controller, adattatore, cavo e firmware.
