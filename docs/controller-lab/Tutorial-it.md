# Controller Lab — Tutorial e supporto

Lingua del tutorial: [English](Tutorial-en.md) · [Português](Tutorial-pt.md) · [Español](Tutorial-es.md) · [Français](Tutorial-fr.md) · [Deutsch](Tutorial-de.md) · **Italiano** · [日本語](Tutorial-ja.md)

**MISTER FPGA · CONTROLLER LAB**

## Collega il controller. Visualizza ogni input.

Scegli USB, LLAPI o SNAC, controlla pulsanti e stick e impara a interpretare i risultati. Inizia dal tipo di collegamento, poi esegui i test che ti servono.

[Avvio rapido](#1-installa-e-apri-controller-lab) · [Scegli il collegamento](#2-scegli-come-è-collegato-il-controller) · [Esegui i test](#5-prova-pulsanti-stick-autofire-e-rumble) · [Risoluzione dei problemi](#risoluzione-dei-problemi)

<strong>Aggiornata alla revisione di sviluppo 1.1.3.</strong> Il download pubblico verificato il 9 dicembre 2026 è ancora la versione <strong>1.1.2</strong>. I selettori delle sorgenti nel menu principale, la schermata <code>INSERT CONTROLLER</code> e il disegno N64 rivisto mostrati in questa guida appartengono alla versione 1.1.3, che non è ancora disponibile come pacchetto pubblico qualificato. Se usi la versione 1.1.2, consulta la tabella dei nomi dei menu qui sotto.

## Cosa cambia nella versione 1.1.3?

<ul><li><strong>Scegli gli input dal menu principale:</strong> <code>User port mode</code>, <code>P1 input</code> e <code>P2 input</code> rendono visibile la selezione di USB, LLAPI e SNAC.</li><li><strong>Leggi le sorgenti selezionate sulla schermata:</strong> l'intestazione identifica l'input di ogni giocatore e, quando pertinente, l'adattatore nativo.</li><li><strong>Attendi un controller LLAPI:</strong> <code>INSERT CONTROLLER</code> sostituisce il disegno quando un input LLAPI abilitato non riceve un report valido.</li><li><strong>Scopri il disegno N64 rivisto:</strong> l'impugnatura centrale più lunga, quelle esterne più corte e la guida ottagonale dello stick rendono il controller più riconoscibile. I test dei pulsanti e degli assi mantengono lo stesso significato.</li></ul><p>L'ultima revisione perfeziona l'illustrazione N64. I disegni Saturn e il comportamento dei test USB, LLAPI e SNAC rimangono invariati.</p>

### Stai usando il pacchetto 1.1.2 disponibile?

<p>Il pacchetto pubblico 1.1.2 usa i precedenti nomi dei menu riportati qui sotto. Le sorgenti di input si selezionano all'interno di <code>Connections</code> e <code>Controllers</code>; i nuovi selettori del menu principale e la schermata <code>INSERT CONTROLLER</code> richiedono la versione 1.1.3.</p><div class="cl-table-wrap"><table><thead><tr><th>Nel menu della versione 1.1.2 installata</th><th>In questa guida alla versione 1.1.3</th></tr></thead><tbody><tr><td><code>Connections</code></td><td><code>LLAPI / SNAC setup</code></td></tr><tr><td><code>Connections → User port</code></td><td><code>User port mode</code> nel menu principale</td></tr><tr><td><code>Controllers → Edit port → Source: User port / MiSTer USB</code></td><td><code>P1 input</code> / <code>P2 input</code> nel menu principale, con <code>LLAPI</code> o <code>SNAC</code> e <code>USB (MiSTer)</code></td></tr><tr><td><code>Connections → Protocol</code></td><td><code>SNAC system</code></td></tr><tr><td><code>Controllers</code></td><td><code>Controller settings</code></td></tr><tr><td><code>Guide</code></td><td><code>Diagram</code></td></tr><tr><td><code>Driver</code></td><td><code>LLAPI driver</code></td></tr><tr><td><code>Version</code></td><td><code>Driver version</code></td></tr><tr><td><code>Polling</code></td><td><code>Polling mode</code></td></tr><tr><td><code>ACK</code></td><td><code>ACK mode</code></td></tr><tr><td><code>Autofire</code></td><td><code>Autofire tests</code></td></tr><tr><td><code>Analog</code></td><td><code>Analog calibration</code></td></tr><tr><td><code>Rumble</code></td><td><code>Rumble tests</code></td></tr><tr><td><code>Options</code></td><td><code>General options</code></td></tr><tr><td><code>Firmware</code></td><td><code>BlisSTer firmware</code></td></tr></tbody></table></div>

## 1. Installa e apri Controller Lab

<p>Controller Lab è un core MiSTer sperimentale e autonomo con due riquadri per i controller sullo schermo. Non richiede una ROM di gioco né SDRAM.</p><ol><li>Installa l'ultimo pacchetto Controller Lab qualificato dalla <a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer">distribuzione ufficiale</a>. Il pacchetto pubblico verificato è attualmente la versione <a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md">1.1.2</a>. Se usi già il relativo canale Update All, aggiorna quel canale. Per l'installazione manuale, estrai il <a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/1.1.2/Controller_Lab_MiSTer_20261209.zip">pacchetto completo 1.1.2 per la directory principale della SD</a> nella directory principale della scheda SD di MiSTer, mantenendo la struttura delle cartelle.</li><li>Apri <strong>SNAC+LLAPI Enhanced → Utilities → Controller Lab</strong>.</li><li>Tieni collegata una normale tastiera USB. Premi <kbd>F12</kbd> per aprire il menu di MiSTer.</li><li>Scegli il collegamento indicato qui sotto. Chiudi il menu per osservare l'attività di pulsanti e stick.</li></ol><p>Il file del core viene installato in <code>_SNAC+LLAPI Enhanced/_Utilities/</code>. Installare o aprire Controller Lab non aggiorna il firmware dell'adattatore.</p>

## 2. Scegli come è collegato il controller

Il primo gruppo del menu è USB / LLAPI / SNAC. User port mode seleziona il collegamento nativo; P1 input e P2 input selezionano la sorgente di ciascun riquadro sullo schermo. USB rimane disponibile in modo indipendente per entrambi i giocatori.

![Schema logico dei collegamenti: USB alla porta USB del MiSTer, LLAPI tramite BlisSTer o GPA Advanced e SNAC tramite un adattatore compatibile a USER I/O.](assets/connections-it.png)

*Schema dei collegamenti, senza piedinatura elettrica. LLAPI e SNAC sono alternative sulla stessa porta USER I/O; USB può essere selezionato separatamente per ciascun giocatore.*

### Controller USB o adattatore USB

<ol><li>Collega il controller o l'adattatore USB a una normale porta USB o a un hub di MiSTer.</li><li>Imposta <code>P1 input</code> o <code>P2 input</code> su <code>USB (MiSTer)</code>.</li><li>Se necessario, usa <code>Define joystick buttons</code> in MiSTer per configurare i comandi logici.</li><li>Chiudi il menu e premi ciascun pulsante.</li></ol><p>USB mostra sempre un gamepad generico. Controller Lab riceve i valori degli input già mappati da MiSTer, quindi non può identificare il modello USB né confermare se un controller USB inattivo è collegato. L'osservazione degli input USB viene sospesa mentre il menu è aperto.</p>

### LLAPI con BlisSTer

<ol><li>Collega BlisSTer alla connessione USER I/O dedicata di MiSTer, seguendo la relativa guida hardware. Collega il controller usando il cavo BlisSTer adatto.</li><li>Imposta <code>User port mode: LLAPI</code> e gli input necessari, <code>P1 input</code> e/o <code>P2 input</code>, su <code>LLAPI</code>.</li><li>Apri <code>LLAPI / SNAC setup</code> e seleziona <code>LLAPI adapter: BlisSTer 2P</code>.</li><li>Inizia con <code>Diagram: Auto</code> e le impostazioni predefinite di Enhanced 1.2. Chiudi il menu e controlla la famiglia rilevata e l'attività degli input.</li></ol><p>BlisSTer offre due porte LLAPI native. Puoi anche usare una sorgente LLAPI e una sorgente USB.</p>

### LLAPI con GamerPro Advanced

<ol><li>Usa il <a href="https://ultimatemister.com/product/gamerpro-level-shifter/">convertitore di livello LLAPI</a> documentato e il cablaggio corrispondente tra GPA e la connessione USER I/O dedicata di MiSTer.</li><li>Imposta <code>User port mode: LLAPI</code> e <code>P1 input: LLAPI</code>.</li><li>In <code>LLAPI / SNAC setup</code>, scegli <code>LLAPI adapter: GPA Adv. 1P</code>.</li><li>Usa P1 per il controller nativo. Se ti serve anche un controller USB, imposta <code>P2 input: USB (MiSTer)</code>.</li></ol><p>In questa configurazione GPA utilizza una sola porta LLAPI nativa. P2 nativo appare in grigio perché la porta non è disponibile. La modalità Enhanced usa Extended ACK per questo collegamento. Per provare GPA nella normale modalità USB, segui le istruzioni USB riportate sopra.</p>

### SNAC nativo

<ol><li>Collega l'interfaccia SNAC e l'adattatore per controller corretti a USER I/O, seguendo la guida di cablaggio dell'adattatore.</li><li>Imposta <code>User port mode: SNAC</code> e l'input del giocatore desiderato su <code>SNAC</code>.</li><li>Apri <code>LLAPI / SNAC setup</code>. Scegli i valori corrispondenti di <code>SNAC system</code> e <code>Adapter</code>.</li><li>Per un adattatore classico a porta singola, scegli <code>Classic 1P</code>. Per il cablaggio N64 dedicato a quattro porte, scegli il gruppo richiesto in <code>N64 bank</code>: <code>Ports 1-2</code> oppure <code>Ports 3-4</code>.</li><li>Chiudi il menu e prova i comandi.</li></ol><p>Le opzioni di lettura comprendono NES/Famicom, SNES, Mega Drive a 3/6 pulsanti, Master System, PC Engine a 2/6 pulsanti, Saturn Digital/3D, Atari 2600/7800, PlayStation e Nintendo 64. Consulta la <a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/SNAC.md">tabella dei protocolli e degli adattatori</a> per verificare cablaggio e limiti delle porte; la disponibilità di un profilo non certifica ogni adattatore fisico.</p><p>SNAC nativo è sperimentale. Questa versione non offre rumble SNAC nativo, operazioni su memory card/Pak, test di posizione per pistole ottiche, operazioni multitap o modalità SNAC8 a otto segnali. I protocolli non presenti nella tabella, inclusi GameCube e Dreamcast, non sono opzioni SNAC di questo core.</p>

<strong>Un unico collegamento nativo condiviso:</strong> LLAPI e SNAC non possono funzionare contemporaneamente su USER I/O. USB può funzionare insieme a uno dei due. Un connettore USER I/O con forma USB non è una normale porta USB e una presa per controller con forma HDMI non è una connessione video HDMI.

## 3. Trova l'impostazione che ti serve

![Menu di Controller Lab 1.1.3 con le impostazioni delle sorgenti USB, LLAPI e SNAC](assets/menu.png)

*Anteprima del menu generata dalle definizioni della versione 1.1.3 su dati simulati del controller; non è una fotografia dell'hardware.*

<div class="cl-table-wrap"><table><thead><tr><th>Menu</th><th>A cosa serve</th></tr></thead><tbody><tr><td><code>LLAPI / SNAC setup</code></td><td>Tipo di adattatore, sistema SNAC, cablaggio e gruppo di porte N64.</td></tr><tr><td><code>Controller settings</code></td><td>Scegliere <code>Edit port</code>, abilitare la porta, selezionare la relativa illustrazione e regolare il driver LLAPI o la mappatura dei pulsanti.</td></tr><tr><td><code>Autofire tests</code></td><td>Scegliere il bit grezzo di un pulsante, la modalità del generatore e la frequenza del test.</td></tr><tr><td><code>Analog calibration</code></td><td>Acquisire il centro degli stick e regolare zona morta, inversione o ordine degli stick visualizzati.</td></tr><tr><td><code>Rumble tests</code></td><td>Richiedere un breve test di vibrazione o arrestare entrambi i test.</td></tr><tr><td><code>General options</code></td><td>Abilitazione degli input, comportamento nativo con il menu aperto, sincronizzazione dei test LLAPI e azzeramento delle statistiche.</td></tr><tr><td><code>BlisSTer firmware</code></td><td>Controllare il pacchetto firmware del programma ausiliario e accedere alla procedura separata di aggiornamento controllato.</td></tr></tbody></table></div><p><code>Edit port</code> cambia il giocatore di cui stai modificando le impostazioni dettagliate. Seleziona USB, LLAPI o SNAC usando <code>P1 input</code> e <code>P2 input</code> nel menu principale.</p>

## 4. Interpreta la schermata del controller

<p>Ogni pannello mostra la sorgente selezionata, l'illustrazione del controller, l'attività dei pulsanti, i valori analogici e i risultati dei test. I comandi premuti si illuminano quando la mappatura selezionata contiene un'assegnazione documentata. La barra RAW mantiene visibili i bit di input quando l'etichetta del pulsante fisico è sconosciuta.</p><ul><li><strong>LLAPI:</strong> Auto segue la famiglia del controller comunicata dall'adattatore. La descrizione del cavo indica una famiglia compatibile; il cavo passivo non si identifica autonomamente.</li><li><strong>USB:</strong> l'immagine rappresenta i comandi logici del gamepad di MiSTer.</li><li><strong>SNAC:</strong> l'immagine segue il protocollo selezionato. L'immagine da sola non conferma che un controller passivo sia collegato.</li><li><strong>P2 in grigio:</strong> la configurazione nativa selezionata offre una sola porta utilizzabile. Selezionando <code>P2 input: USB (MiSTer)</code> si rende disponibile quel canale USB logico.</li></ul><p><strong>I valori temporali descrivono i report di input.</strong> Gli intervalli e l'età dei report LLAPI descrivono la comunicazione con l'adattatore. Gli intervalli USB descrivono le variazioni osservate nei valori degli input logici di MiSTer. Non sono misure della latenza dal pulsante allo schermo né della frequenza di polling USB.</p>

![Schermata simulata di Controller Lab 1.1.3 con l'illustrazione N64 rivista e report LLAPI validi per entrambi i giocatori.](assets/dashboard.png)

*Simulazione RTL con dati sintetici dell'ultima revisione 1.1.3: entrambi i canali LLAPI ricevono report validi e mostrano il disegno N64 rivisto. È un'anteprima, non un test su un MiSTer fisico.*

### Cosa significa INSERT CONTROLLER?

<p>Nella versione 1.1.3, un canale LLAPI abilitato che non riceve un report valido del controller nasconde l'immagine precedente e visualizza <code>INSERT CONTROLLER</code>. Quando ricominciano ad arrivare report validi, l'illustrazione rilevata riappare.</p><p>Il messaggio indica che il core attende un report LLAPI valido. Un cavo allentato, un collegamento interrotto o un controller scollegato possono produrre questo stato. La disabilitazione intenzionale, il cambio di modalità, i test sospesi e le porte non disponibili hanno stati propri. USB e SNAC passivo non usano questo messaggio come rilevatore del collegamento fisico.</p>

![Giocatore LLAPI 1 in attesa di un report del controller, con l'immagine precedente rimossa](assets/unplug.png)

*Stato di attesa simulato della versione 1.1.3: la vecchia illustrazione scompare mentre P1 attende un report LLAPI valido.*

### Come leggere il disegno N64 rivisto

<p>L'illustrazione N64 ora ha un corpo più stretto, un'impugnatura centrale più lunga e impugnature esterne più corte. Lo stick ha una guida ottagonale e un piccolo cappuccio grigio. Il piccolo indicatore <code>Z</code> rappresenta il grilletto posteriore.</p><p>L'illustrazione mantiene tutti i quattordici ruoli canonici dei pulsanti e gli assi <code>ST-X</code> / <code>ST-Y</code> esistenti. Le nuove proporzioni non cambiano mappatura dei pulsanti, calibrazione o compatibilità. I disegni Saturn rimangono invariati.</p>

![Anteprima grafica ricavata dal sorgente del controller N64 rivisto accanto al controller Saturn Digital invariato.](assets/n64.png)

*Anteprima grafica generata dal sorgente 1.1.3: N64 rivisto a sinistra e Saturn Digital invariato a destra. Non è una fotografia né una cattura da un MiSTer fisico.*

## 5. Prova pulsanti, stick, autofire e rumble

### Pulsanti e direzioni

<p>Premi ogni direzione e pulsante separatamente, poi prova alcune combinazioni. Controlla che l'indicatore corrispondente si attivi e si spenga al rilascio. Se un pulsante modifica un bit RAW ma l'etichetta è sbagliata, verifica la mappatura prima di considerare guasto il controller.</p><p>Per LLAPI, <code>Diagram</code>, <code>Button map</code> e <code>LLAPI driver</code> sono impostazioni separate. Un'immagine corretta non garantisce una mappatura firmware corretta. Scegli una mappatura 3.x o 4.x solo se sai che corrisponde all'adattatore; <code>Unknown</code> mantiene gli indicatori grezzi per le assegnazioni incerte. Cambiare la mappatura non riscrive il firmware.</p>

### Stick analogici e calibrazione

<ol><li>Muovi lentamente ogni stick lungo tutta la sua corsa, poi lascialo tornare al centro. Osserva i valori grezzi e l'intervallo.</li><li>Lascia gli stick centrati <strong>prima di aprire il menu</strong>, soprattutto con USB.</li><li>Apri <code>Analog calibration</code> e usa <code>Capture center</code> per il giocatore corretto.</li><li>Scegli <code>Display: Calibrated</code>. Inizia con un valore ridotto di <code>Deadzone</code>; i valori disponibili sono 0, 2, 4, 8 e 16.</li><li>Usa <code>Invert X</code>, <code>Invert Y</code> o <code>Swap sticks</code> solo se necessario. Chiudi il menu e confronta i risultati.</li></ol><p>USB acquisisce gli ultimi valori degli stick osservati prima dell'apertura del menu. La calibrazione modifica i valori X/Y degli stick visualizzati in Controller Lab; non calibra l'adattatore o altri core. I valori grezzi rimangono disponibili.</p>

### Autofire

<ol><li>Osserva l'attività RAW e identifica il bit del pulsante che vuoi provare.</li><li>In <code>Autofire tests</code>, scegli quel <code>Raw bit</code> e imposta <code>Generator: Hold</code>.</li><li>Seleziona <code>Rate</code>: 5, 10, 15, 20 o 30 Hz.</li><li>Rilascia il pulsante, poi premilo di nuovo e tienilo premuto. Confronta l'input grezzo, l'uscita generata e i contatori degli impulsi.</li><li>Al termine, imposta il generatore su <code>Off</code>.</li></ol><p>Devi rilasciare e premere nuovamente il pulsante dopo aver abilitato il test, cambiato le impostazioni o ristabilito il collegamento. Si tratta di un segnale di test visibile nel laboratorio; non scrive un'impostazione turbo nel controller e non abilita l'autofire in un altro core.</p>

### Vibrazione (rumble)

<p>Apri <code>Rumble tests</code> e usa <code>Test port 1</code> o <code>Test port 2</code>. Usa <code>Stop both tests</code> per arrestare le richieste di test del core. Le prove manuali usano una breve finestra gestita dall'host, di circa 250 ms.</p><ul><li><strong>LLAPI:</strong> l'opzione automatica <code>LLAPI auto PSX-N64</code> è attiva per impostazione predefinita e richiede un solo breve test dopo la ricezione di un'identità supportata e stabile. N64 richiede un Rumble Pak.</li><li><strong>USB:</strong> scegli <code>USB motors: Both</code>, <code>Large</code> o <code>Small</code>. MiSTer Main, la sua opzione rumble e il dispositivo collegato devono supportare la richiesta.</li><li><strong>SNAC:</strong> il rumble nativo non è implementato in questa versione.</li></ul><p>La visualizzazione di una richiesta o di uno stato di invio non conferma il movimento fisico dei motori. <code>Duration byte</code> e <code>Level byte</code> sono valori dei parametri firmware, non unità fisiche calibrate.</p>

## 6. Opzioni LLAPI avanzate

<p>Per una prima verifica, mantieni le impostazioni predefinite <strong>Enhanced 1.2 / Immediate / Extended ACK / Auto</strong>. Quando confronti il comportamento, modifica un'opzione alla volta.</p><ul><li><code>Legacy + Josh</code> conserva il trasporto LLAPI originale e il percorso rumble di Josh.</li><li><code>Enhanced 1.2</code> è il driver Enhanced conservato; <code>Enhanced 1.3 EXP</code> è un'opzione di trasporto sperimentale separata.</li><li>La scelta del driver è indipendente dal firmware dell'adattatore. Legacy non significa firmware 3.x ed Enhanced non significa firmware 4.x.</li><li><code>LLAPI sync</code> seleziona una sorgente di sincronizzazione dei test. Non imposta l'uscita video a 50 Hz e non crea una modalità CRT a 15 kHz.</li><li><code>User port OSD</code> determina se i test nativi continuano o vengono sospesi mentre il menu è aperto. L'osservazione USB ha una propria pausa durante il menu.</li></ul><p>Usa <code>Clear statistics</code> per iniziare una nuova misurazione dopo aver verificato la configurazione. Il catalogo dei profili e le illustrazioni descrivono i riferimenti di test disponibili; non sono un elenco di controller certificati con prove fisiche.</p>

## 7. Firmware BlisSTer: verifica del pacchetto

<p>I normali test dei controller non richiedono l'apertura della sezione firmware. Il programma ausiliario opzionale per il firmware è <strong>riservato a BlisSTer</strong>; non include la programmazione del firmware GPA.</p><p>Una volta installato il pacchetto completo, il programma di installazione del componente ausiliario si trova in <strong>Scripts → llapi_tool_firmware_install</strong>. Il programma ausiliario si avvia in modalità <code>CHECK-ONLY</code>. Aprire il core, entrare nella modalità firmware o scegliere <code>Check package</code> non riscrive il firmware dell'adattatore.</p><p>Il pacchetto documentato contiene l'immagine firmware <code>3.0.034.1</code>; non determina la versione già installata sull'adattatore. La programmazione effettiva è una procedura sperimentale separata, con un programma ausiliario esplicitamente abilitato e conferme RESET. La convalida della programmazione su hardware fisico è ancora in sospeso. Consulta la <a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/firmware/README.md">guida dettagliata del programma ausiliario per il firmware</a> prima di valutare un aggiornamento.</p>

## Risoluzione dei problemi

<div class="cl-table-wrap"><table><thead><tr><th>Cosa vedi</th><th>Cosa controllare</th></tr></thead><tbody><tr><td>Nessuna attività dei pulsanti</td><td>Controlla P1/P2 input, l'impostazione dell'adattatore e il cavo. Per USB, verifica la mappatura di MiSTer e chiudi il menu.</td></tr><tr><td>P2 è in grigio</td><td>Controlla il numero di porte native disponibili. Le configurazioni GPA e classiche 1P usano P1. Se necessario, scegli USB per P2.</td></tr><tr><td>L'immagine è corretta ma le etichette sono sbagliate</td><td>Controlla la mappatura dei pulsanti LLAPI. Usa l'attività RAW per identificare l'input in arrivo.</td></tr><tr><td>INSERT CONTROLLER rimane visibile</td><td>Controlla che il controller sia ben inserito, il cavo sia corretto, la modalità dell'adattatore e il collegamento USER I/O. Il messaggio indica che non è arrivato alcun report LLAPI valido.</td></tr><tr><td>L'immagine SNAC rimane anche senza controller</td><td>Rappresenta il protocollo selezionato. SNAC passivo non può determinare in modo affidabile la presenza del controller.</td></tr><tr><td>Gli stick USB non rispondono nel menu</td><td>Chiudi il menu. Centra gli stick prima di riaprirlo per acquisire il centro.</td></tr><tr><td>L'autofire non si avvia</td><td>Seleziona il bit grezzo attivo, abilita Hold, quindi rilascia e premi nuovamente il pulsante.</td></tr><tr><td>Il rumble viene richiesto ma non c'è vibrazione</td><td>Verifica il supporto del dispositivo, l'accessorio, l'alimentazione e le impostazioni rumble USB, secondo il caso. Una richiesta non è un riscontro dei motori; il rumble SNAC nativo non è disponibile.</td></tr><tr><td>I menu sono diversi</td><td>Controlla la versione di Controller Lab visualizzata sullo schermo. Questa guida descrive la versione 1.1.3.</td></tr></tbody></table></div>

## Scarica i manuali

Scarica il manuale completo e la guida rapida in italiano. Usa il selettore della lingua per scegliere un’altra lingua. Gli stessi manuali in tutte e sette le lingue sono disponibili anche su GitHub.

- [Manuale completo — Italiano (PDF)](manuals/Controller-Lab-Manual-it.pdf) · [Markdown](manuals/Controller-Lab-Manual-it.md)
- [Guida rapida — Italiano (PDF)](manuals/Controller-Lab-Quick-Start-it.pdf) · [Markdown](manuals/Controller-Lab-Quick-Start-it.md)
- [Tutti i manuali su GitHub](README.md)

## Download e guide di riferimento

<ul><li><a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer">Distribuzione ufficiale di Controller Lab e informazioni sulle versioni</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/README.md">Guida di riferimento completa di Controller Lab 1.1.3</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/ADAPTERS.md">Adattatori e limiti dei giocatori nativi</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/CABLE_PROFILE_COVERAGE.md">Copertura di controller, cavi e profili</a></li><li><a href="https://ultimatemister.com/tutorials/snac/">Tutorial e supporto SNAC</a></li><li><a href="https://ultimatemister.com/how-to-use-daemonbite-usb-controller-adapters-on-mister-fpga/">Guida alla configurazione USB di DaemonBite</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/REVISION-1.1.3.md">Note dell'ultima revisione 1.1.3 e modifiche N64</a></li><li><a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md">Note di rilascio pubbliche della versione 1.1.2 e pacchetti di installazione</a></li></ul>

## Ti serve aiuto con un test?

<p><a href="https://ultimatemister.com/contact-us/">Contatta il supporto Ultimate MiSTer</a> indicando la versione di Controller Lab, il tipo di collegamento, il modello dell'adattatore e del controller, il cavo e P1/P2 input selezionato, e allegando una foto della schermata completa. Per un problema di mappatura LLAPI, indica anche il driver, ID table e la mappatura dei pulsanti selezionati. Descrivi cosa hai premuto e cosa è apparso.</p>

Aggiornata il 9 dicembre 2026 all'ultima revisione di sviluppo 1.1.3. Il pacchetto pubblico verificato rimane la versione 1.1.2. I nomi dei menu restano in inglese per corrispondere alla schermata di MiSTer. Le illustrazioni sono indicate come anteprime o simulazioni; la compatibilità dipende dall'esatto controller, adattatore, cavo e firmware.

[Torna all'inizio](#controller-lab--tutorial-e-supporto)
