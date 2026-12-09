# Controller Lab — Tutoriales y soporte

Idioma del tutorial: [English](Tutorial-en.md) · [Português](Tutorial-pt.md) · **Español** · [Français](Tutorial-fr.md) · [Deutsch](Tutorial-de.md) · [Italiano](Tutorial-it.md) · [日本語](Tutorial-ja.md)

**MISTER FPGA · CONTROLLER LAB**

## Conecta tu mando. Comprueba cada entrada.

Elige USB, LLAPI o SNAC, comprueba los botones y las palancas analógicas y aprende a interpretar los resultados. Empieza por tu tipo de conexión y continúa con las pruebas que necesites.

[Inicio rápido](#1-instalar-y-abrir-controller-lab) · [Elegir una conexión](#2-elegir-cómo-está-conectado-el-mando) · [Realizar las pruebas](#5-probar-botones-palancas-autofire-y-vibración) · [Resolver problemas](#resolver-problemas)

<strong>Actualizado para la revisión de desarrollo 1.1.3.</strong> La versión pública para descargar verificada el 9 de diciembre de 2026 sigue siendo la <strong>1.1.2</strong>. Los selectores de entrada del menú principal, la pantalla <code>INSERT CONTROLLER</code> y el dibujo revisado de N64 que aparecen en esta guía pertenecen a la versión 1.1.3, que todavía no está disponible como paquete público que haya superado las comprobaciones de publicación. Si tienes la versión 1.1.2, utiliza la tabla de nombres de los menús que aparece a continuación.

## ¿Qué cambia en la versión 1.1.3?

<ul><li><strong>Elige las entradas en el menú principal:</strong> <code>User port mode</code>, <code>P1 input</code> y <code>P2 input</code> hacen visible la selección de USB, LLAPI y SNAC.</li><li><strong>Consulta las fuentes seleccionadas en pantalla:</strong> el encabezado identifica la entrada de cada jugador y el adaptador nativo cuando corresponde.</li><li><strong>Espera a que haya un mando LLAPI:</strong> <code>INSERT CONTROLLER</code> sustituye al dibujo mientras una entrada LLAPI activa no tenga un informe válido.</li><li><strong>Consulta el dibujo revisado de N64:</strong> una empuñadura central más larga, empuñaduras exteriores más cortas y una guía octogonal de la palanca facilitan reconocer el mando. Las pruebas de botones y ejes conservan sus significados.</li></ul><p>La revisión más reciente mejora la ilustración de N64. Los dibujos de Saturn y el comportamiento de las pruebas USB, LLAPI y SNAC no cambian.</p>

### ¿Utilizas el paquete 1.1.2 disponible?

<p>El paquete público 1.1.2 utiliza los nombres anteriores de los menús que se muestran a continuación. Sus selecciones de entrada están dentro de <code>Connections</code> y <code>Controllers</code>; los nuevos selectores del menú principal y la pantalla <code>INSERT CONTROLLER</code> requieren la versión 1.1.3.</p><div class="cl-table-wrap"><table><thead><tr><th>En el menú de la versión 1.1.2 instalada</th><th>En esta guía de la versión 1.1.3</th></tr></thead><tbody><tr><td><code>Connections</code></td><td><code>LLAPI / SNAC setup</code></td></tr><tr><td><code>Connections → User port</code></td><td><code>User port mode</code> en el menú principal</td></tr><tr><td><code>Controllers → Edit port → Source: User port / MiSTer USB</code></td><td><code>P1 input</code> / <code>P2 input</code> en el menú principal, con <code>LLAPI</code> o <code>SNAC</code> y <code>USB (MiSTer)</code></td></tr><tr><td><code>Connections → Protocol</code></td><td><code>SNAC system</code></td></tr><tr><td><code>Controllers</code></td><td><code>Controller settings</code></td></tr><tr><td><code>Guide</code></td><td><code>Diagram</code></td></tr><tr><td><code>Driver</code></td><td><code>LLAPI driver</code></td></tr><tr><td><code>Version</code></td><td><code>Driver version</code></td></tr><tr><td><code>Polling</code></td><td><code>Polling mode</code></td></tr><tr><td><code>ACK</code></td><td><code>ACK mode</code></td></tr><tr><td><code>Autofire</code></td><td><code>Autofire tests</code></td></tr><tr><td><code>Analog</code></td><td><code>Analog calibration</code></td></tr><tr><td><code>Rumble</code></td><td><code>Rumble tests</code></td></tr><tr><td><code>Options</code></td><td><code>General options</code></td></tr><tr><td><code>Firmware</code></td><td><code>BlisSTer firmware</code></td></tr></tbody></table></div>

## 1. Instalar y abrir Controller Lab

<p>Controller Lab es un core experimental e independiente para MiSTer, con dos espacios para mandos en pantalla. No necesita una ROM de juego ni SDRAM.</p><ol><li>Instala el paquete más reciente de Controller Lab que haya superado las comprobaciones de publicación desde la <a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer">distribución oficial</a>. El paquete público verificado es actualmente el <a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md">1.1.2</a>. Si ya utilizas su canal en Update All, actualiza ese canal. Para instalarlo manualmente, extrae el <a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/1.1.2/Controller_Lab_MiSTer_20261209.zip">paquete completo 1.1.2</a> en la raíz de la tarjeta SD de MiSTer, conservando sus carpetas.</li><li>Abre <strong>SNAC+LLAPI Enhanced → Utilities → Controller Lab</strong>.</li><li>Mantén conectado un teclado USB normal. Pulsa <kbd>F12</kbd> para abrir el menú de MiSTer.</li><li>Elige tu conexión a continuación. Cierra el menú para observar la actividad de los botones y las palancas.</li></ol><p>El archivo del core se instala en <code>_SNAC+LLAPI Enhanced/_Utilities/</code>. Instalar o abrir Controller Lab no actualiza el firmware del adaptador.</p>

## 2. Elegir cómo está conectado el mando

El primer grupo del menú es USB / LLAPI / SNAC. User port mode elige la conexión nativa; P1 input y P2 input eligen el origen de los datos para cada espacio en pantalla. USB sigue disponible de forma independiente para cualquiera de los jugadores.

![Esquema lógico de conexiones: USB a la entrada USB de MiSTer, LLAPI mediante BlisSTer o GPA Advanced y SNAC mediante el adaptador compatible a USER I/O.](assets/connections-es.png)

*Esquema de conexiones, sin asignación eléctrica de pines. LLAPI y SNAC son alternativas en el mismo puerto USER I/O; USB puede seleccionarse de forma independiente para cada jugador.*

### Mando USB o adaptador USB

<ol><li>Conecta el mando o adaptador USB a un puerto o concentrador USB normal de MiSTer.</li><li>Configura <code>P1 input</code> o <code>P2 input</code> como <code>USB (MiSTer)</code>.</li><li>Si es necesario, utiliza <code>Define joystick buttons</code> en MiSTer para configurar los controles lógicos.</li><li>Cierra el menú y pulsa cada botón.</li></ol><p>USB siempre muestra un mando genérico. Controller Lab recibe los valores de entrada ya mapeados por MiSTer, por lo que no puede identificar el modelo USB ni confirmar si un mando USB sin actividad está conectado. La observación de las entradas USB se pausa mientras el menú está abierto.</p>

### LLAPI con BlisSTer

<ol><li>Conecta BlisSTer a la conexión USER I/O dedicada de MiSTer, siguiendo su guía de hardware. Conecta el mando con el cable BlisSTer adecuado.</li><li>Configura <code>User port mode: LLAPI</code> y establece <code>P1 input</code> y/o <code>P2 input</code>, según necesites, en <code>LLAPI</code>.</li><li>Abre <code>LLAPI / SNAC setup</code> y selecciona <code>LLAPI adapter: BlisSTer 2P</code>.</li><li>Empieza con <code>Diagram: Auto</code> y los ajustes predeterminados de Enhanced 1.2. Cierra el menú y comprueba la familia detectada y la actividad de las entradas.</li></ol><p>BlisSTer ofrece dos puertos LLAPI nativos. También puedes utilizar un puerto LLAPI y una entrada USB.</p>

### LLAPI con GamerPro Advanced

<ol><li>Utiliza el <a href="https://ultimatemister.com/product/gamerpro-level-shifter/">conversor de niveles LLAPI</a> documentado y el cableado correspondiente entre GPA y la conexión USER I/O dedicada de MiSTer.</li><li>Configura <code>User port mode: LLAPI</code> y <code>P1 input: LLAPI</code>.</li><li>En <code>LLAPI / SNAC setup</code>, elige <code>LLAPI adapter: GPA Adv. 1P</code>.</li><li>Utiliza P1 para el mando nativo. Si también necesitas un mando USB, configura <code>P2 input: USB (MiSTer)</code>.</li></ol><p>GPA utiliza aquí un puerto LLAPI nativo. Un P2 nativo aparece sombreado porque ese puerto no está disponible. El modo Enhanced utiliza Extended ACK para esta conexión. Para probar el modo USB normal de GPA, sigue las instrucciones de USB anteriores.</p>

### SNAC nativo

<ol><li>Conecta la interfaz SNAC y el adaptador de mando correctos a USER I/O, siguiendo la guía de cableado de ese adaptador.</li><li>Configura <code>User port mode: SNAC</code> y establece la entrada del jugador que necesites en <code>SNAC</code>.</li><li>Abre <code>LLAPI / SNAC setup</code>. Elige las opciones <code>SNAC system</code> y <code>Adapter</code> correspondientes.</li><li>Para un adaptador clásico de un puerto, elige <code>Classic 1P</code>. Para un cableado N64 dedicado de cuatro puertos, elige el <code>N64 bank</code> que necesites: <code>Ports 1-2</code> o <code>Ports 3-4</code>.</li><li>Cierra el menú y prueba los controles.</li></ol><p>Las opciones de lectura abarcan NES/Famicom, SNES, Mega Drive de 3/6 botones, Master System, PC Engine de 2/6 botones, Saturn Digital/3D, Atari 2600/7800, PlayStation y Nintendo 64. Consulta la <a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/SNAC.md">tabla de protocolos y adaptadores</a> para comprobar el cableado y los límites de los puertos; que un perfil esté disponible no certifica todos los adaptadores físicos.</p><p>El SNAC nativo es experimental. Esta versión no incluye vibración por SNAC nativo, operaciones con tarjetas de memoria/Pak, pruebas de posición de pistolas de luz, operaciones con multitap ni el modo SNAC8 de ocho señales. Los protocolos que no aparecen en la tabla, incluidos GameCube y Dreamcast, no son opciones SNAC de este core.</p>

<strong>Una conexión nativa compartida:</strong> LLAPI y SNAC no pueden funcionar a la vez en USER I/O. USB puede funcionar junto a cualquiera de los dos. Un conector USER I/O con forma de USB no es un puerto USB normal, y una toma para mandos con forma de HDMI no es una conexión de vídeo HDMI.

## 3. Encontrar el ajuste que necesitas

![Menú de Controller Lab 1.1.3 con los controles de selección de entradas USB, LLAPI y SNAC](assets/menu.png)

*Vista previa del menú generada a partir de las definiciones de menú de la versión 1.1.3, sobre datos simulados de mandos; no es una fotografía de hardware.*

<div class="cl-table-wrap"><table><thead><tr><th>Menú</th><th>Para qué sirve</th></tr></thead><tbody><tr><td><code>LLAPI / SNAC setup</code></td><td>Tipo de adaptador, sistema SNAC, cableado y grupo de puertos N64.</td></tr><tr><td><code>Controller settings</code></td><td>Elegir <code>Edit port</code>, habilitar el puerto, seleccionar su ilustración y ajustar el controlador LLAPI o el mapa de botones.</td></tr><tr><td><code>Autofire tests</code></td><td>Elegir un bit de botón en bruto, el modo del generador y la frecuencia de prueba.</td></tr><tr><td><code>Analog calibration</code></td><td>Registrar el centro de las palancas y ajustar la zona muerta mostrada, la inversión o el orden de las palancas.</td></tr><tr><td><code>Rumble tests</code></td><td>Solicitar una prueba breve de vibración o detener ambas pruebas.</td></tr><tr><td><code>General options</code></td><td>Habilitar las entradas, definir el comportamiento nativo con el menú abierto, la sincronización de pruebas LLAPI y el reinicio de estadísticas.</td></tr><tr><td><code>BlisSTer firmware</code></td><td>Comprobar el paquete auxiliar de firmware y acceder a su procedimiento de actualización controlado e independiente.</td></tr></tbody></table></div><p><code>Edit port</code> cambia el jugador cuyos ajustes detallados estás editando. Selecciona USB, LLAPI o SNAC mediante <code>P1 input</code> y <code>P2 input</code> en el menú principal.</p>

## 4. Interpretar la pantalla de los mandos

<p>Cada panel muestra el origen seleccionado, la ilustración del mando, la actividad de los botones, los valores analógicos y los resultados de las pruebas. Los controles pulsados se iluminan donde el mapeado seleccionado tiene una asignación documentada. La franja RAW mantiene visibles los bits de entrada cuando se desconoce el nombre del botón físico.</p><ul><li><strong>LLAPI:</strong> Auto sigue la familia de mandos comunicada por el adaptador. La descripción del cable indica una familia compatible; el cable pasivo no se identifica por sí mismo.</li><li><strong>USB:</strong> la imagen representa los controles lógicos de mando de MiSTer.</li><li><strong>SNAC:</strong> la imagen sigue el protocolo seleccionado. Una imagen por sí sola no confirma que haya un mando pasivo conectado.</li><li><strong>P2 sombreado:</strong> la configuración nativa seleccionada solo ofrece un puerto utilizable. Seleccionar <code>P2 input: USB (MiSTer)</code> habilita esa entrada USB lógica.</li></ul><p><strong>Los valores de tiempo describen los informes de entrada.</strong> Los intervalos LLAPI y la antigüedad de los datos describen la comunicación con el adaptador. Los intervalos USB describen los cambios observados en los valores lógicos de entrada de MiSTer. No son mediciones de latencia entre el botón y la pantalla ni de la frecuencia de sondeo USB.</p>

![Pantalla simulada de Controller Lab 1.1.3 con la ilustración revisada de N64 e informes LLAPI válidos para ambos jugadores.](assets/dashboard.png)

*Simulación RTL con datos sintéticos de la revisión 1.1.3 más reciente: ambos espacios LLAPI tienen informes válidos y muestran el dibujo revisado de N64. Es una vista previa, no una prueba en un MiSTer físico.*

### ¿Qué significa INSERT CONTROLLER?

<p>En la versión 1.1.3, una entrada LLAPI habilitada sin un informe válido de mando oculta la imagen del mando anterior y muestra <code>INSERT CONTROLLER</code>. Cuando vuelven a llegar informes válidos, reaparece la ilustración detectada.</p><p>Esto significa que el core está esperando un informe LLAPI válido. Un cable suelto, una conexión interrumpida o un mando desconectado pueden producir ese estado. La desactivación intencionada, el cambio de modo, las pruebas suspendidas y los puertos no disponibles tienen sus propios estados. USB y SNAC pasivo no utilizan este mecanismo para detectar una conexión física.</p>

![Jugador 1 en LLAPI esperando un informe de mando, con la imagen anterior retirada](assets/unplug.png)

*Estado de espera simulado de la versión 1.1.3: el dibujo anterior desaparece mientras P1 espera un informe LLAPI válido.*

### Entender el dibujo revisado de N64

<p>La ilustración de N64 tiene ahora un cuerpo más estrecho, una empuñadura central más larga y empuñaduras exteriores más cortas. La palanca tiene una guía octogonal y una pequeña parte superior gris. El pequeño indicador <code>Z</code> representa el gatillo trasero.</p><p>La ilustración conserva las catorce funciones canónicas de los botones y los ejes <code>ST-X</code> / <code>ST-Y</code> existentes. Las proporciones revisadas no cambian la asignación de botones, la calibración ni la compatibilidad. Los dibujos de Saturn no cambian.</p>

![Vista previa de las ilustraciones generada a partir del código fuente, con el mando N64 revisado junto al mando Saturn Digital sin cambios.](assets/n64.png)

*Vista previa de las ilustraciones generada a partir del código de la versión 1.1.3: N64 revisado a la izquierda y Saturn Digital sin cambios a la derecha. No es una fotografía ni una captura de un MiSTer físico.*

## 5. Probar botones, palancas, autofire y vibración

### Botones y direcciones

<p>Pulsa cada dirección y botón por separado y después prueba combinaciones. Comprueba que el indicador correspondiente se enciende y se apaga al soltarlo. Si un botón cambia un bit RAW pero el nombre es incorrecto, revisa el mapeado antes de concluir que el mando está averiado.</p><p>En LLAPI, <code>Diagram</code>, <code>Button map</code> y <code>LLAPI driver</code> son ajustes independientes. Una imagen coincidente no confirma que el mapa del firmware sea correcto. Elige un mapa 3.x o 4.x solo cuando sepas que corresponde al adaptador; <code>Unknown</code> conserva los indicadores en bruto para las asignaciones dudosas. Cambiar el mapa no graba firmware.</p>

### Palancas analógicas y calibración

<ol><li>Mueve lentamente cada palanca por todo su recorrido y deja que vuelva al centro. Observa los valores en bruto y el rango.</li><li>Deja las palancas centradas <strong>antes de abrir el menú</strong>, especialmente con USB.</li><li>Abre <code>Analog calibration</code> y utiliza <code>Capture center</code> para el jugador correcto.</li><li>Elige <code>Display: Calibrated</code>. Empieza con un valor pequeño de <code>Deadzone</code>; los valores disponibles son 0, 2, 4, 8 y 16.</li><li>Utiliza <code>Invert X</code>, <code>Invert Y</code> o <code>Swap sticks</code> solo si es necesario. Cierra el menú y compara los resultados.</li></ol><p>USB registra los últimos valores de las palancas observados antes de abrir el menú. La calibración cambia los valores X/Y de las palancas que se muestran en Controller Lab; no calibra el adaptador ni otros cores. Los valores en bruto siguen disponibles.</p>

### Autofire

<ol><li>Observa la actividad RAW e identifica el bit del botón que quieres probar.</li><li>En <code>Autofire tests</code>, elige ese <code>Raw bit</code> y configura <code>Generator: Hold</code>.</li><li>Selecciona <code>Rate</code>: 5, 10, 15, 20 o 30 Hz.</li><li>Suelta el botón y vuelve a pulsarlo y mantenerlo pulsado. Compara la entrada en bruto, la salida generada y los contadores de impulsos.</li><li>Cuando termines, pon el generador en <code>Off</code>.</li></ol><p>Después de habilitar la prueba, cambiar los ajustes o reconectar el mando, es necesario soltar el botón y pulsarlo de nuevo. Esta es una señal de prueba de laboratorio visible; no graba un ajuste de turbo en el mando ni habilita autofire en otro core.</p>

### Vibración

<p>Abre <code>Rumble tests</code> y utiliza <code>Test port 1</code> o <code>Test port 2</code>. Utiliza <code>Stop both tests</code> para detener las solicitudes de prueba del core. Las pruebas manuales emplean una ventana breve en el anfitrión, de unos 250 ms.</p><ul><li><strong>LLAPI:</strong> la opción automática <code>LLAPI auto PSX-N64</code> está activada de forma predeterminada y solicita una prueba breve tras recibir una identificación compatible y estable. N64 necesita un Rumble Pak.</li><li><strong>USB:</strong> elige <code>USB motors: Both</code>, <code>Large</code> o <code>Small</code>. MiSTer Main, su opción de vibración y el dispositivo conectado deben admitir la solicitud.</li><li><strong>SNAC:</strong> la vibración nativa no está implementada en esta versión.</li></ul><p>Que aparezca una solicitud o un estado de envío no confirma que el motor se haya movido físicamente. <code>Duration byte</code> y <code>Level byte</code> son valores de parámetros del firmware, no unidades físicas calibradas.</p>

## 6. Opciones avanzadas de LLAPI

<p>Para la primera comprobación, conserva los ajustes predeterminados <strong>Enhanced 1.2 / Immediate / Extended ACK / Auto</strong>. Cambia una opción cada vez al comparar el comportamiento.</p><ul><li><code>Legacy + Josh</code> conserva el transporte LLAPI original y el mecanismo de vibración de Josh.</li><li><code>Enhanced 1.2</code> es el controlador mejorado conservado; <code>Enhanced 1.3 EXP</code> es una opción experimental de transporte independiente.</li><li>La selección del controlador es independiente del firmware del adaptador. Legacy no significa firmware 3.x, y Enhanced no significa firmware 4.x.</li><li><code>LLAPI sync</code> selecciona un origen de sincronización para la prueba. No cambia la salida de vídeo a 50 Hz ni crea un modo CRT de 15 kHz.</li><li><code>User port OSD</code> controla si las pruebas nativas continúan o se suspenden mientras el menú está abierto. La observación USB tiene su propia pausa con el menú.</li></ul><p>Utiliza <code>Clear statistics</code> para iniciar una nueva medición después de comprobar la configuración. El catálogo de perfiles y las ilustraciones describen referencias disponibles para las pruebas; no son una lista de mandos físicamente certificados.</p>

## 7. Firmware BlisSTer: comprobar el paquete

<p>Las pruebas normales de mandos no requieren abrir la sección de firmware. El componente auxiliar opcional de firmware es <strong>solo para BlisSTer</strong>; no incluye la programación del firmware de GPA.</p><p>Con el paquete completo instalado, el instalador auxiliar se encuentra en <strong>Scripts → llapi_tool_firmware_install</strong>. El auxiliar se inicia en modo <code>CHECK-ONLY</code>. Abrir el core, entrar en el modo de firmware o elegir <code>Check package</code> no graba firmware en el adaptador.</p><p>El paquete documentado contiene la imagen de firmware <code>3.0.034.1</code>; esto no identifica la versión ya instalada en tu adaptador. La programación efectiva es un procedimiento experimental independiente, con un auxiliar habilitado expresamente y confirmaciones de RESET. La validación de la grabación en hardware físico sigue pendiente. Consulta la <a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/firmware/README.md">guía detallada del componente auxiliar de firmware</a> antes de plantearte una actualización.</p>

## Resolver problemas

<div class="cl-table-wrap"><table><thead><tr><th>Qué ves</th><th>Qué comprobar</th></tr></thead><tbody><tr><td>No hay actividad en los botones</td><td>Comprueba la entrada P1/P2, el ajuste del adaptador y el cable. Con USB, comprueba el mapeado de MiSTer y cierra el menú.</td></tr><tr><td>P2 aparece sombreado</td><td>Comprueba la capacidad de los puertos nativos. GPA y las configuraciones clásicas 1P utilizan P1. Elige USB para P2 si lo necesitas.</td></tr><tr><td>La imagen es correcta, pero los nombres de los botones son incorrectos</td><td>Comprueba el mapa de botones LLAPI. Utiliza la actividad RAW para identificar la entrada que está llegando.</td></tr><tr><td>INSERT CONTROLLER sigue visible</td><td>Comprueba el encaje del mando, el cable correcto, el modo del adaptador y la conexión USER I/O. Significa que no ha llegado un informe LLAPI válido.</td></tr><tr><td>La imagen SNAC permanece sin un mando conectado</td><td>Representa el protocolo seleccionado. SNAC pasivo no puede determinar de forma fiable la presencia de un mando.</td></tr><tr><td>Las palancas USB no responden en el menú</td><td>Cierra el menú. Centra las palancas antes de volver a abrirlo para registrar el centro.</td></tr><tr><td>El autofire no empieza</td><td>Selecciona el bit en bruto activo, habilita Hold y después suelta y vuelve a pulsar el botón.</td></tr><tr><td>Se solicita vibración, pero no se produce</td><td>Comprueba la compatibilidad del dispositivo, el accesorio, la alimentación y los ajustes de vibración USB, según corresponda. Una solicitud no es una confirmación del motor; la vibración por SNAC nativo no está disponible.</td></tr><tr><td>Los menús son diferentes</td><td>Comprueba la versión de Controller Lab que aparece en pantalla. Esta guía describe la versión 1.1.3.</td></tr></tbody></table></div>

## Descargar los manuales

Descarga el manual completo y la guía rápida en español. Utiliza el selector de idioma para elegir otro idioma. Los mismos manuales en los siete idiomas también están disponibles en GitHub.

- [Manual completo — Español (PDF)](manuals/Controller-Lab-Manual-es.pdf) · [Markdown](manuals/Controller-Lab-Manual-es.md)
- [Guía rápida — Español (PDF)](manuals/Controller-Lab-Quick-Start-es.pdf) · [Markdown](manuals/Controller-Lab-Quick-Start-es.md)
- [Todos los manuales en GitHub](README.md)

## Descargas y guías de referencia

<ul><li><a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer">Distribución oficial de Controller Lab e información de las versiones</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/README.md">Referencia completa de Controller Lab 1.1.3</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/ADAPTERS.md">Adaptadores y límites de jugadores nativos</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/CABLE_PROFILE_COVERAGE.md">Cobertura de mandos, cables y perfiles</a></li><li><a href="https://ultimatemister.com/tutorials/snac/">SNAC — Tutoriales y soporte</a></li><li><a href="https://ultimatemister.com/how-to-use-daemonbite-usb-controller-adapters-on-mister-fpga/">Guía de configuración de DaemonBite USB</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/REVISION-1.1.3.md">Notas de la revisión 1.1.3 más reciente y cambios de N64</a></li><li><a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md">Notas de la versión pública 1.1.2 y paquetes de instalación</a></li></ul>

## ¿Necesitas ayuda con una prueba?

<p><a href="https://ultimatemister.com/contact-us/">Contacta con el soporte de Ultimate MiSTer</a> e indica la versión de Controller Lab, el tipo de conexión, los modelos del adaptador y del mando, el cable y la entrada P1/P2 seleccionada, junto con una foto de la pantalla completa. Para problemas de mapeado LLAPI, incluye también las opciones LLAPI driver, ID table y Button map seleccionadas. Describe qué has pulsado y qué ha aparecido.</p>

Actualizado el 9 de diciembre de 2026 para la revisión de desarrollo 1.1.3 más reciente. El paquete público verificado sigue siendo el 1.1.2. Los nombres de los menús se mantienen en inglés para coincidir con la pantalla de MiSTer. Las ilustraciones están identificadas como vistas previas o simulaciones; la compatibilidad depende del mando, adaptador, cable y firmware concretos.

[Volver arriba](#controller-lab--tutoriales-y-soporte)
