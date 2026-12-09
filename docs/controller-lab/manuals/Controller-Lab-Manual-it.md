# Controller Lab — Manuale completo

Italiano | 9 dicembre 2026

Scegli USB, LLAPI o SNAC, controlla pulsanti e stick e impara a interpretare i risultati. Inizia dal tipo di collegamento, poi esegui i test che ti servono.

**Aggiornata alla revisione di sviluppo 1.1.3.** Il download pubblico verificato il 9 dicembre 2026 è ancora la versione **1.1.2**. I selettori delle sorgenti nel menu principale, la schermata `INSERT CONTROLLER` e il disegno N64 rivisto mostrati in questa guida appartengono alla versione 1.1.3, che non è ancora disponibile come pacchetto pubblico qualificato. Se usi la versione 1.1.2, consulta la tabella dei nomi dei menu qui sotto.

## Cosa cambia nella versione 1.1.3?

- **Scegli gli input dal menu principale:** `User port mode`, `P1 input` e `P2 input` rendono visibile la selezione di USB, LLAPI e SNAC.
- **Leggi le sorgenti selezionate sulla schermata:** l'intestazione identifica l'input di ogni giocatore e, quando pertinente, l'adattatore nativo.
- **Attendi un controller LLAPI:** `INSERT CONTROLLER` sostituisce il disegno quando un input LLAPI abilitato non riceve un report valido.
- **Scopri il disegno N64 rivisto:** l'impugnatura centrale più lunga, quelle esterne più corte e la guida ottagonale dello stick rendono il controller più riconoscibile. I test dei pulsanti e degli assi mantengono lo stesso significato.

L'ultima revisione perfeziona l'illustrazione N64. I disegni Saturn e il comportamento dei test USB, LLAPI e SNAC rimangono invariati.

## 1. Installa e apri Controller Lab

Controller Lab è un core MiSTer sperimentale e autonomo con due riquadri per i controller sullo schermo. Non richiede una ROM di gioco né SDRAM.

1. Installa l'ultimo pacchetto Controller Lab qualificato dalla [distribuzione ufficiale](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer). Il pacchetto pubblico verificato è attualmente la versione [1.1.2](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md). Se usi già il relativo canale Update All, aggiorna quel canale. Per l'installazione manuale, estrai il [pacchetto completo 1.1.2 per la directory principale della SD](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/1.1.2/Controller_Lab_MiSTer_20261209.zip) nella directory principale della scheda SD di MiSTer, mantenendo la struttura delle cartelle.
2. Apri **SNAC+LLAPI Enhanced → Utilities → Controller Lab**.
3. Tieni collegata una normale tastiera USB. Premi `F12` per aprire il menu di MiSTer.
4. Scegli il collegamento indicato qui sotto. Chiudi il menu per osservare l'attività di pulsanti e stick.

Il file del core viene installato in `_SNAC+LLAPI Enhanced/_Utilities/`. Installare o aprire Controller Lab non aggiorna il firmware dell'adattatore.

## Stai usando il pacchetto 1.1.2 disponibile?

Il pacchetto pubblico 1.1.2 usa i precedenti nomi dei menu riportati qui sotto. Le sorgenti di input si selezionano all'interno di `Connections` e `Controllers`; i nuovi selettori del menu principale e la schermata `INSERT CONTROLLER` richiedono la versione 1.1.3.

| Nel menu della versione 1.1.2 installata | In questa guida alla versione 1.1.3 |
| --- | --- |
| `Connections` | `LLAPI / SNAC setup` |
| `Connections → User port` | `User port mode` nel menu principale |
| `Controllers → Edit port → Source: User port / MiSTer USB` | `P1 input` / `P2 input` nel menu principale, con `LLAPI` o `SNAC` e `USB (MiSTer)` |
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

## 2. Scegli come è collegato il controller

Il primo gruppo del menu è USB / LLAPI / SNAC. User port mode seleziona il collegamento nativo; P1 input e P2 input selezionano la sorgente di ciascun riquadro sullo schermo. USB rimane disponibile in modo indipendente per entrambi i giocatori.

**Un unico collegamento nativo condiviso:** LLAPI e SNAC non possono funzionare contemporaneamente su USER I/O. USB può funzionare insieme a uno dei due. Un connettore USER I/O con forma USB non è una normale porta USB e una presa per controller con forma HDMI non è una connessione video HDMI.

![Schema logico dei collegamenti: USB alla porta USB del MiSTer, LLAPI tramite BlisSTer o GPA Advanced e SNAC tramite un adattatore compatibile a USER I/O.](../assets/connections-it.png)

Schema dei collegamenti, senza piedinatura elettrica. LLAPI e SNAC sono alternative sulla stessa porta USER I/O; USB può essere selezionato separatamente per ciascun giocatore.

## Controller USB o adattatore USB

1. Collega il controller o l'adattatore USB a una normale porta USB o a un hub di MiSTer.
2. Imposta `P1 input` o `P2 input` su `USB (MiSTer)`.
3. Se necessario, usa `Define joystick buttons` in MiSTer per configurare i comandi logici.
4. Chiudi il menu e premi ciascun pulsante.

USB mostra sempre un gamepad generico. Controller Lab riceve i valori degli input già mappati da MiSTer, quindi non può identificare il modello USB né confermare se un controller USB inattivo è collegato. L'osservazione degli input USB viene sospesa mentre il menu è aperto.

## LLAPI con BlisSTer

1. Collega BlisSTer alla connessione USER I/O dedicata di MiSTer, seguendo la relativa guida hardware. Collega il controller usando il cavo BlisSTer adatto.
2. Imposta `User port mode: LLAPI` e gli input necessari, `P1 input` e/o `P2 input`, su `LLAPI`.
3. Apri `LLAPI / SNAC setup` e seleziona `LLAPI adapter: BlisSTer 2P`.
4. Inizia con `Diagram: Auto` e le impostazioni predefinite di Enhanced 1.2. Chiudi il menu e controlla la famiglia rilevata e l'attività degli input.

BlisSTer offre due porte LLAPI native. Puoi anche usare una sorgente LLAPI e una sorgente USB.

## LLAPI con GamerPro Advanced

1. Usa il [convertitore di livello LLAPI](https://ultimatemister.com/product/gamerpro-level-shifter/) documentato e il cablaggio corrispondente tra GPA e la connessione USER I/O dedicata di MiSTer.
2. Imposta `User port mode: LLAPI` e `P1 input: LLAPI`.
3. In `LLAPI / SNAC setup`, scegli `LLAPI adapter: GPA Adv. 1P`.
4. Usa P1 per il controller nativo. Se ti serve anche un controller USB, imposta `P2 input: USB (MiSTer)`.

In questa configurazione GPA utilizza una sola porta LLAPI nativa. P2 nativo appare in grigio perché la porta non è disponibile. La modalità Enhanced usa Extended ACK per questo collegamento. Per provare GPA nella normale modalità USB, segui le istruzioni USB riportate sopra.

## SNAC nativo

1. Collega l'interfaccia SNAC e l'adattatore per controller corretti a USER I/O, seguendo la guida di cablaggio dell'adattatore.
2. Imposta `User port mode: SNAC` e l'input del giocatore desiderato su `SNAC`.
3. Apri `LLAPI / SNAC setup`. Scegli i valori corrispondenti di `SNAC system` e `Adapter`.
4. Per un adattatore classico a porta singola, scegli `Classic 1P`. Per il cablaggio N64 dedicato a quattro porte, scegli il gruppo richiesto in `N64 bank`: `Ports 1-2` oppure `Ports 3-4`.
5. Chiudi il menu e prova i comandi.

Le opzioni di lettura comprendono NES/Famicom, SNES, Mega Drive a 3/6 pulsanti, Master System, PC Engine a 2/6 pulsanti, Saturn Digital/3D, Atari 2600/7800, PlayStation e Nintendo 64. Consulta la [tabella dei protocolli e degli adattatori](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/SNAC.md) per verificare cablaggio e limiti delle porte; la disponibilità di un profilo non certifica ogni adattatore fisico.

SNAC nativo è sperimentale. Questa versione non offre rumble SNAC nativo, operazioni su memory card/Pak, test di posizione per pistole ottiche, operazioni multitap o modalità SNAC8 a otto segnali. I protocolli non presenti nella tabella, inclusi GameCube e Dreamcast, non sono opzioni SNAC di questo core.

## 3. Trova l'impostazione che ti serve

| Menu | A cosa serve |
| --- | --- |
| `LLAPI / SNAC setup` | Tipo di adattatore, sistema SNAC, cablaggio e gruppo di porte N64. |
| `Controller settings` | Scegliere `Edit port`, abilitare la porta, selezionare la relativa illustrazione e regolare il driver LLAPI o la mappatura dei pulsanti. |
| `Autofire tests` | Scegliere il bit grezzo di un pulsante, la modalità del generatore e la frequenza del test. |
| `Analog calibration` | Acquisire il centro degli stick e regolare zona morta, inversione o ordine degli stick visualizzati. |
| `Rumble tests` | Richiedere un breve test di vibrazione o arrestare entrambi i test. |
| `General options` | Abilitazione degli input, comportamento nativo con il menu aperto, sincronizzazione dei test LLAPI e azzeramento delle statistiche. |
| `BlisSTer firmware` | Controllare il pacchetto firmware del programma ausiliario e accedere alla procedura separata di aggiornamento controllato. |

`Edit port` cambia il giocatore di cui stai modificando le impostazioni dettagliate. Seleziona USB, LLAPI o SNAC usando `P1 input` e `P2 input` nel menu principale.

![Menu di Controller Lab 1.1.3 con le impostazioni delle sorgenti USB, LLAPI e SNAC](../assets/menu.png)

Anteprima del menu generata dalle definizioni della versione 1.1.3 su dati simulati del controller; non è una fotografia dell'hardware.

## 4. Interpreta la schermata del controller

Ogni pannello mostra la sorgente selezionata, l'illustrazione del controller, l'attività dei pulsanti, i valori analogici e i risultati dei test. I comandi premuti si illuminano quando la mappatura selezionata contiene un'assegnazione documentata. La barra RAW mantiene visibili i bit di input quando l'etichetta del pulsante fisico è sconosciuta.

- **LLAPI:** Auto segue la famiglia del controller comunicata dall'adattatore. La descrizione del cavo indica una famiglia compatibile; il cavo passivo non si identifica autonomamente.
- **USB:** l'immagine rappresenta i comandi logici del gamepad di MiSTer.
- **SNAC:** l'immagine segue il protocollo selezionato. L'immagine da sola non conferma che un controller passivo sia collegato.
- **P2 in grigio:** la configurazione nativa selezionata offre una sola porta utilizzabile. Selezionando `P2 input: USB (MiSTer)` si rende disponibile quel canale USB logico.

**I valori temporali descrivono i report di input.** Gli intervalli e l'età dei report LLAPI descrivono la comunicazione con l'adattatore. Gli intervalli USB descrivono le variazioni osservate nei valori degli input logici di MiSTer. Non sono misure della latenza dal pulsante allo schermo né della frequenza di polling USB.

![Schermata simulata di Controller Lab 1.1.3 con l'illustrazione N64 rivista e report LLAPI validi per entrambi i giocatori.](../assets/dashboard.png)

Simulazione RTL con dati sintetici dell'ultima revisione 1.1.3: entrambi i canali LLAPI ricevono report validi e mostrano il disegno N64 rivisto. È un'anteprima, non un test su un MiSTer fisico.

## Cosa significa INSERT CONTROLLER?

Nella versione 1.1.3, un canale LLAPI abilitato che non riceve un report valido del controller nasconde l'immagine precedente e visualizza `INSERT CONTROLLER`. Quando ricominciano ad arrivare report validi, l'illustrazione rilevata riappare.

Il messaggio indica che il core attende un report LLAPI valido. Un cavo allentato, un collegamento interrotto o un controller scollegato possono produrre questo stato. La disabilitazione intenzionale, il cambio di modalità, i test sospesi e le porte non disponibili hanno stati propri. USB e SNAC passivo non usano questo messaggio come rilevatore del collegamento fisico.

![Giocatore LLAPI 1 in attesa di un report del controller, con l'immagine precedente rimossa](../assets/unplug.png)

Stato di attesa simulato della versione 1.1.3: la vecchia illustrazione scompare mentre P1 attende un report LLAPI valido.

## Come leggere il disegno N64 rivisto

L'illustrazione N64 ora ha un corpo più stretto, un'impugnatura centrale più lunga e impugnature esterne più corte. Lo stick ha una guida ottagonale e un piccolo cappuccio grigio. Il piccolo indicatore `Z` rappresenta il grilletto posteriore.

L'illustrazione mantiene tutti i quattordici ruoli canonici dei pulsanti e gli assi `ST-X` / `ST-Y` esistenti. Le nuove proporzioni non cambiano mappatura dei pulsanti, calibrazione o compatibilità. I disegni Saturn rimangono invariati.

![Anteprima grafica ricavata dal sorgente del controller N64 rivisto accanto al controller Saturn Digital invariato.](../assets/n64.png)

Anteprima grafica generata dal sorgente 1.1.3: N64 rivisto a sinistra e Saturn Digital invariato a destra. Non è una fotografia né una cattura da un MiSTer fisico.

## 5. Prova pulsanti, stick, autofire e rumble

## Pulsanti e direzioni

Premi ogni direzione e pulsante separatamente, poi prova alcune combinazioni. Controlla che l'indicatore corrispondente si attivi e si spenga al rilascio. Se un pulsante modifica un bit RAW ma l'etichetta è sbagliata, verifica la mappatura prima di considerare guasto il controller.

Per LLAPI, `Diagram`, `Button map` e `LLAPI driver` sono impostazioni separate. Un'immagine corretta non garantisce una mappatura firmware corretta. Scegli una mappatura 3.x o 4.x solo se sai che corrisponde all'adattatore; `Unknown` mantiene gli indicatori grezzi per le assegnazioni incerte. Cambiare la mappatura non riscrive il firmware.

## Stick analogici e calibrazione

1. Muovi lentamente ogni stick lungo tutta la sua corsa, poi lascialo tornare al centro. Osserva i valori grezzi e l'intervallo.
2. Lascia gli stick centrati **prima di aprire il menu**, soprattutto con USB.
3. Apri `Analog calibration` e usa `Capture center` per il giocatore corretto.
4. Scegli `Display: Calibrated`. Inizia con un valore ridotto di `Deadzone`; i valori disponibili sono 0, 2, 4, 8 e 16.
5. Usa `Invert X`, `Invert Y` o `Swap sticks` solo se necessario. Chiudi il menu e confronta i risultati.

USB acquisisce gli ultimi valori degli stick osservati prima dell'apertura del menu. La calibrazione modifica i valori X/Y degli stick visualizzati in Controller Lab; non calibra l'adattatore o altri core. I valori grezzi rimangono disponibili.

## Autofire

1. Osserva l'attività RAW e identifica il bit del pulsante che vuoi provare.
2. In `Autofire tests`, scegli quel `Raw bit` e imposta `Generator: Hold`.
3. Seleziona `Rate`: 5, 10, 15, 20 o 30 Hz.
4. Rilascia il pulsante, poi premilo di nuovo e tienilo premuto. Confronta l'input grezzo, l'uscita generata e i contatori degli impulsi.
5. Al termine, imposta il generatore su `Off`.

Devi rilasciare e premere nuovamente il pulsante dopo aver abilitato il test, cambiato le impostazioni o ristabilito il collegamento. Si tratta di un segnale di test visibile nel laboratorio; non scrive un'impostazione turbo nel controller e non abilita l'autofire in un altro core.

## Vibrazione (rumble)

Apri `Rumble tests` e usa `Test port 1` o `Test port 2`. Usa `Stop both tests` per arrestare le richieste di test del core. Le prove manuali usano una breve finestra gestita dall'host, di circa 250 ms.

- **LLAPI:** l'opzione automatica `LLAPI auto PSX-N64` è attiva per impostazione predefinita e richiede un solo breve test dopo la ricezione di un'identità supportata e stabile. N64 richiede un Rumble Pak.
- **USB:** scegli `USB motors: Both`, `Large` o `Small`. MiSTer Main, la sua opzione rumble e il dispositivo collegato devono supportare la richiesta.
- **SNAC:** il rumble nativo non è implementato in questa versione.

La visualizzazione di una richiesta o di uno stato di invio non conferma il movimento fisico dei motori. `Duration byte` e `Level byte` sono valori dei parametri firmware, non unità fisiche calibrate.

## 6. Opzioni LLAPI avanzate

Per una prima verifica, mantieni le impostazioni predefinite **Enhanced 1.2 / Immediate / Extended ACK / Auto**. Quando confronti il comportamento, modifica un'opzione alla volta.

- `Legacy + Josh` conserva il trasporto LLAPI originale e il percorso rumble di Josh.
- `Enhanced 1.2` è il driver Enhanced conservato; `Enhanced 1.3 EXP` è un'opzione di trasporto sperimentale separata.
- La scelta del driver è indipendente dal firmware dell'adattatore. Legacy non significa firmware 3.x ed Enhanced non significa firmware 4.x.
- `LLAPI sync` seleziona una sorgente di sincronizzazione dei test. Non imposta l'uscita video a 50 Hz e non crea una modalità CRT a 15 kHz.
- `User port OSD` determina se i test nativi continuano o vengono sospesi mentre il menu è aperto. L'osservazione USB ha una propria pausa durante il menu.

Usa `Clear statistics` per iniziare una nuova misurazione dopo aver verificato la configurazione. Il catalogo dei profili e le illustrazioni descrivono i riferimenti di test disponibili; non sono un elenco di controller certificati con prove fisiche.

## 7. Firmware BlisSTer: verifica del pacchetto

I normali test dei controller non richiedono l'apertura della sezione firmware. Il programma ausiliario opzionale per il firmware è **riservato a BlisSTer**; non include la programmazione del firmware GPA.

Una volta installato il pacchetto completo, il programma di installazione del componente ausiliario si trova in **Scripts → llapi_tool_firmware_install**. Il programma ausiliario si avvia in modalità `CHECK-ONLY`. Aprire il core, entrare nella modalità firmware o scegliere `Check package` non riscrive il firmware dell'adattatore.

Il pacchetto documentato contiene l'immagine firmware `3.0.034.1`; non determina la versione già installata sull'adattatore. La programmazione effettiva è una procedura sperimentale separata, con un programma ausiliario esplicitamente abilitato e conferme RESET. La convalida della programmazione su hardware fisico è ancora in sospeso. Consulta la [guida dettagliata del programma ausiliario per il firmware](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/firmware/README.md) prima di valutare un aggiornamento.

## Risoluzione dei problemi

| Cosa vedi | Cosa controllare |
| --- | --- |
| Nessuna attività dei pulsanti | Controlla P1/P2 input, l'impostazione dell'adattatore e il cavo. Per USB, verifica la mappatura di MiSTer e chiudi il menu. |
| P2 è in grigio | Controlla il numero di porte native disponibili. Le configurazioni GPA e classiche 1P usano P1. Se necessario, scegli USB per P2. |
| L'immagine è corretta ma le etichette sono sbagliate | Controlla la mappatura dei pulsanti LLAPI. Usa l'attività RAW per identificare l'input in arrivo. |
| INSERT CONTROLLER rimane visibile | Controlla che il controller sia ben inserito, il cavo sia corretto, la modalità dell'adattatore e il collegamento USER I/O. Il messaggio indica che non è arrivato alcun report LLAPI valido. |
| L'immagine SNAC rimane anche senza controller | Rappresenta il protocollo selezionato. SNAC passivo non può determinare in modo affidabile la presenza del controller. |
| Gli stick USB non rispondono nel menu | Chiudi il menu. Centra gli stick prima di riaprirlo per acquisire il centro. |
| L'autofire non si avvia | Seleziona il bit grezzo attivo, abilita Hold, quindi rilascia e premi nuovamente il pulsante. |
| Il rumble viene richiesto ma non c'è vibrazione | Verifica il supporto del dispositivo, l'accessorio, l'alimentazione e le impostazioni rumble USB, secondo il caso. Una richiesta non è un riscontro dei motori; il rumble SNAC nativo non è disponibile. |
| I menu sono diversi | Controlla la versione di Controller Lab visualizzata sullo schermo. Questa guida descrive la versione 1.1.3. |

## Download e guide di riferimento

- [Distribuzione ufficiale di Controller Lab e informazioni sulle versioni](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer)
- [Guida di riferimento completa di Controller Lab 1.1.3](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/README.md)
- [Adattatori e limiti dei giocatori nativi](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/ADAPTERS.md)
- [Copertura di controller, cavi e profili](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/CABLE_PROFILE_COVERAGE.md)
- [Tutorial e supporto SNAC](https://ultimatemister.com/tutorials/snac/)
- [Guida alla configurazione USB di DaemonBite](https://ultimatemister.com/how-to-use-daemonbite-usb-controller-adapters-on-mister-fpga/)
- [Note dell'ultima revisione 1.1.3 e modifiche N64](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/REVISION-1.1.3.md)
- [Note di rilascio pubbliche della versione 1.1.2 e pacchetti di installazione](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md)

## Ti serve aiuto con un test?

[Contatta il supporto Ultimate MiSTer](https://ultimatemister.com/contact-us/) indicando la versione di Controller Lab, il tipo di collegamento, il modello dell'adattatore e del controller, il cavo e P1/P2 input selezionato, e allegando una foto della schermata completa. Per un problema di mappatura LLAPI, indica anche il driver, ID table e la mappatura dei pulsanti selezionati. Descrivi cosa hai premuto e cosa è apparso.

---

Aggiornata il 9 dicembre 2026 all'ultima revisione di sviluppo 1.1.3. Il pacchetto pubblico verificato rimane la versione 1.1.2. I nomi dei menu restano in inglese per corrispondere alla schermata di MiSTer. Le illustrazioni sono indicate come anteprime o simulazioni; la compatibilità dipende dall'esatto controller, adattatore, cavo e firmware.
