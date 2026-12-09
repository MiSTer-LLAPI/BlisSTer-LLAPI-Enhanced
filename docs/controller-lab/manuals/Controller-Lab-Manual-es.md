# Controller Lab — Manual completo

Español | 9 de diciembre de 2026

Elige USB, LLAPI o SNAC, comprueba los botones y las palancas analógicas y aprende a interpretar los resultados. Empieza por tu tipo de conexión y continúa con las pruebas que necesites.

**Actualizado para la revisión de desarrollo 1.1.3.** La versión pública para descargar verificada el 9 de diciembre de 2026 sigue siendo la **1.1.2**. Los selectores de entrada del menú principal, la pantalla `INSERT CONTROLLER` y el dibujo revisado de N64 que aparecen en esta guía pertenecen a la versión 1.1.3, que todavía no está disponible como paquete público que haya superado las comprobaciones de publicación. Si tienes la versión 1.1.2, utiliza la tabla de nombres de los menús que aparece a continuación.

## ¿Qué cambia en la versión 1.1.3?

- **Elige las entradas en el menú principal:** `User port mode`, `P1 input` y `P2 input` hacen visible la selección de USB, LLAPI y SNAC.
- **Consulta las fuentes seleccionadas en pantalla:** el encabezado identifica la entrada de cada jugador y el adaptador nativo cuando corresponde.
- **Espera a que haya un mando LLAPI:** `INSERT CONTROLLER` sustituye al dibujo mientras una entrada LLAPI activa no tenga un informe válido.
- **Consulta el dibujo revisado de N64:** una empuñadura central más larga, empuñaduras exteriores más cortas y una guía octogonal de la palanca facilitan reconocer el mando. Las pruebas de botones y ejes conservan sus significados.

La revisión más reciente mejora la ilustración de N64. Los dibujos de Saturn y el comportamiento de las pruebas USB, LLAPI y SNAC no cambian.

## 1. Instalar y abrir Controller Lab

Controller Lab es un core experimental e independiente para MiSTer, con dos espacios para mandos en pantalla. No necesita una ROM de juego ni SDRAM.

1. Instala el paquete más reciente de Controller Lab que haya superado las comprobaciones de publicación desde la [distribución oficial](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer). El paquete público verificado es actualmente el [1.1.2](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md). Si ya utilizas su canal en Update All, actualiza ese canal. Para instalarlo manualmente, extrae el [paquete completo 1.1.2](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/1.1.2/Controller_Lab_MiSTer_20261209.zip) en la raíz de la tarjeta SD de MiSTer, conservando sus carpetas.
2. Abre **SNAC+LLAPI Enhanced → Utilities → Controller Lab**.
3. Mantén conectado un teclado USB normal. Pulsa `F12` para abrir el menú de MiSTer.
4. Elige tu conexión a continuación. Cierra el menú para observar la actividad de los botones y las palancas.

El archivo del core se instala en `_SNAC+LLAPI Enhanced/_Utilities/`. Instalar o abrir Controller Lab no actualiza el firmware del adaptador.

## ¿Utilizas el paquete 1.1.2 disponible?

El paquete público 1.1.2 utiliza los nombres anteriores de los menús que se muestran a continuación. Sus selecciones de entrada están dentro de `Connections` y `Controllers`; los nuevos selectores del menú principal y la pantalla `INSERT CONTROLLER` requieren la versión 1.1.3.

| En el menú de la versión 1.1.2 instalada | En esta guía de la versión 1.1.3 |
| --- | --- |
| `Connections` | `LLAPI / SNAC setup` |
| `Connections → User port` | `User port mode` en el menú principal |
| `Controllers → Edit port → Source: User port / MiSTer USB` | `P1 input` / `P2 input` en el menú principal, con `LLAPI` o `SNAC` y `USB (MiSTer)` |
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

## 2. Elegir cómo está conectado el mando

El primer grupo del menú es USB / LLAPI / SNAC. User port mode elige la conexión nativa; P1 input y P2 input eligen el origen de los datos para cada espacio en pantalla. USB sigue disponible de forma independiente para cualquiera de los jugadores.

**Una conexión nativa compartida:** LLAPI y SNAC no pueden funcionar a la vez en USER I/O. USB puede funcionar junto a cualquiera de los dos. Un conector USER I/O con forma de USB no es un puerto USB normal, y una toma para mandos con forma de HDMI no es una conexión de vídeo HDMI.

![Esquema lógico de conexiones: USB a la entrada USB de MiSTer, LLAPI mediante BlisSTer o GPA Advanced y SNAC mediante el adaptador compatible a USER I/O.](../assets/connections-es.png)

Esquema de conexiones, sin asignación eléctrica de pines. LLAPI y SNAC son alternativas en el mismo puerto USER I/O; USB puede seleccionarse de forma independiente para cada jugador.

## Mando USB o adaptador USB

1. Conecta el mando o adaptador USB a un puerto o concentrador USB normal de MiSTer.
2. Configura `P1 input` o `P2 input` como `USB (MiSTer)`.
3. Si es necesario, utiliza `Define joystick buttons` en MiSTer para configurar los controles lógicos.
4. Cierra el menú y pulsa cada botón.

USB siempre muestra un mando genérico. Controller Lab recibe los valores de entrada ya mapeados por MiSTer, por lo que no puede identificar el modelo USB ni confirmar si un mando USB sin actividad está conectado. La observación de las entradas USB se pausa mientras el menú está abierto.

## LLAPI con BlisSTer

1. Conecta BlisSTer a la conexión USER I/O dedicada de MiSTer, siguiendo su guía de hardware. Conecta el mando con el cable BlisSTer adecuado.
2. Configura `User port mode: LLAPI` y establece `P1 input` y/o `P2 input`, según necesites, en `LLAPI`.
3. Abre `LLAPI / SNAC setup` y selecciona `LLAPI adapter: BlisSTer 2P`.
4. Empieza con `Diagram: Auto` y los ajustes predeterminados de Enhanced 1.2. Cierra el menú y comprueba la familia detectada y la actividad de las entradas.

BlisSTer ofrece dos puertos LLAPI nativos. También puedes utilizar un puerto LLAPI y una entrada USB.

## LLAPI con GamerPro Advanced

1. Utiliza el [conversor de niveles LLAPI](https://ultimatemister.com/product/gamerpro-level-shifter/) documentado y el cableado correspondiente entre GPA y la conexión USER I/O dedicada de MiSTer.
2. Configura `User port mode: LLAPI` y `P1 input: LLAPI`.
3. En `LLAPI / SNAC setup`, elige `LLAPI adapter: GPA Adv. 1P`.
4. Utiliza P1 para el mando nativo. Si también necesitas un mando USB, configura `P2 input: USB (MiSTer)`.

GPA utiliza aquí un puerto LLAPI nativo. Un P2 nativo aparece sombreado porque ese puerto no está disponible. El modo Enhanced utiliza Extended ACK para esta conexión. Para probar el modo USB normal de GPA, sigue las instrucciones de USB anteriores.

## SNAC nativo

1. Conecta la interfaz SNAC y el adaptador de mando correctos a USER I/O, siguiendo la guía de cableado de ese adaptador.
2. Configura `User port mode: SNAC` y establece la entrada del jugador que necesites en `SNAC`.
3. Abre `LLAPI / SNAC setup`. Elige las opciones `SNAC system` y `Adapter` correspondientes.
4. Para un adaptador clásico de un puerto, elige `Classic 1P`. Para un cableado N64 dedicado de cuatro puertos, elige el `N64 bank` que necesites: `Ports 1-2` o `Ports 3-4`.
5. Cierra el menú y prueba los controles.

Las opciones de lectura abarcan NES/Famicom, SNES, Mega Drive de 3/6 botones, Master System, PC Engine de 2/6 botones, Saturn Digital/3D, Atari 2600/7800, PlayStation y Nintendo 64. Consulta la [tabla de protocolos y adaptadores](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/SNAC.md) para comprobar el cableado y los límites de los puertos; que un perfil esté disponible no certifica todos los adaptadores físicos.

El SNAC nativo es experimental. Esta versión no incluye vibración por SNAC nativo, operaciones con tarjetas de memoria/Pak, pruebas de posición de pistolas de luz, operaciones con multitap ni el modo SNAC8 de ocho señales. Los protocolos que no aparecen en la tabla, incluidos GameCube y Dreamcast, no son opciones SNAC de este core.

## 3. Encontrar el ajuste que necesitas

| Menú | Para qué sirve |
| --- | --- |
| `LLAPI / SNAC setup` | Tipo de adaptador, sistema SNAC, cableado y grupo de puertos N64. |
| `Controller settings` | Elegir `Edit port`, habilitar el puerto, seleccionar su ilustración y ajustar el controlador LLAPI o el mapa de botones. |
| `Autofire tests` | Elegir un bit de botón en bruto, el modo del generador y la frecuencia de prueba. |
| `Analog calibration` | Registrar el centro de las palancas y ajustar la zona muerta mostrada, la inversión o el orden de las palancas. |
| `Rumble tests` | Solicitar una prueba breve de vibración o detener ambas pruebas. |
| `General options` | Habilitar las entradas, definir el comportamiento nativo con el menú abierto, la sincronización de pruebas LLAPI y el reinicio de estadísticas. |
| `BlisSTer firmware` | Comprobar el paquete auxiliar de firmware y acceder a su procedimiento de actualización controlado e independiente. |

`Edit port` cambia el jugador cuyos ajustes detallados estás editando. Selecciona USB, LLAPI o SNAC mediante `P1 input` y `P2 input` en el menú principal.

![Menú de Controller Lab 1.1.3 con los controles de selección de entradas USB, LLAPI y SNAC](../assets/menu.png)

Vista previa del menú generada a partir de las definiciones de menú de la versión 1.1.3, sobre datos simulados de mandos; no es una fotografía de hardware.

## 4. Interpretar la pantalla de los mandos

Cada panel muestra el origen seleccionado, la ilustración del mando, la actividad de los botones, los valores analógicos y los resultados de las pruebas. Los controles pulsados se iluminan donde el mapeado seleccionado tiene una asignación documentada. La franja RAW mantiene visibles los bits de entrada cuando se desconoce el nombre del botón físico.

- **LLAPI:** Auto sigue la familia de mandos comunicada por el adaptador. La descripción del cable indica una familia compatible; el cable pasivo no se identifica por sí mismo.
- **USB:** la imagen representa los controles lógicos de mando de MiSTer.
- **SNAC:** la imagen sigue el protocolo seleccionado. Una imagen por sí sola no confirma que haya un mando pasivo conectado.
- **P2 sombreado:** la configuración nativa seleccionada solo ofrece un puerto utilizable. Seleccionar `P2 input: USB (MiSTer)` habilita esa entrada USB lógica.

**Los valores de tiempo describen los informes de entrada.** Los intervalos LLAPI y la antigüedad de los datos describen la comunicación con el adaptador. Los intervalos USB describen los cambios observados en los valores lógicos de entrada de MiSTer. No son mediciones de latencia entre el botón y la pantalla ni de la frecuencia de sondeo USB.

![Pantalla simulada de Controller Lab 1.1.3 con la ilustración revisada de N64 e informes LLAPI válidos para ambos jugadores.](../assets/dashboard.png)

Simulación RTL con datos sintéticos de la revisión 1.1.3 más reciente: ambos espacios LLAPI tienen informes válidos y muestran el dibujo revisado de N64. Es una vista previa, no una prueba en un MiSTer físico.

## ¿Qué significa INSERT CONTROLLER?

En la versión 1.1.3, una entrada LLAPI habilitada sin un informe válido de mando oculta la imagen del mando anterior y muestra `INSERT CONTROLLER`. Cuando vuelven a llegar informes válidos, reaparece la ilustración detectada.

Esto significa que el core está esperando un informe LLAPI válido. Un cable suelto, una conexión interrumpida o un mando desconectado pueden producir ese estado. La desactivación intencionada, el cambio de modo, las pruebas suspendidas y los puertos no disponibles tienen sus propios estados. USB y SNAC pasivo no utilizan este mecanismo para detectar una conexión física.

![Jugador 1 en LLAPI esperando un informe de mando, con la imagen anterior retirada](../assets/unplug.png)

Estado de espera simulado de la versión 1.1.3: el dibujo anterior desaparece mientras P1 espera un informe LLAPI válido.

## Entender el dibujo revisado de N64

La ilustración de N64 tiene ahora un cuerpo más estrecho, una empuñadura central más larga y empuñaduras exteriores más cortas. La palanca tiene una guía octogonal y una pequeña parte superior gris. El pequeño indicador `Z` representa el gatillo trasero.

La ilustración conserva las catorce funciones canónicas de los botones y los ejes `ST-X` / `ST-Y` existentes. Las proporciones revisadas no cambian la asignación de botones, la calibración ni la compatibilidad. Los dibujos de Saturn no cambian.

![Vista previa de las ilustraciones generada a partir del código fuente, con el mando N64 revisado junto al mando Saturn Digital sin cambios.](../assets/n64.png)

Vista previa de las ilustraciones generada a partir del código de la versión 1.1.3: N64 revisado a la izquierda y Saturn Digital sin cambios a la derecha. No es una fotografía ni una captura de un MiSTer físico.

## 5. Probar botones, palancas, autofire y vibración

## Botones y direcciones

Pulsa cada dirección y botón por separado y después prueba combinaciones. Comprueba que el indicador correspondiente se enciende y se apaga al soltarlo. Si un botón cambia un bit RAW pero el nombre es incorrecto, revisa el mapeado antes de concluir que el mando está averiado.

En LLAPI, `Diagram`, `Button map` y `LLAPI driver` son ajustes independientes. Una imagen coincidente no confirma que el mapa del firmware sea correcto. Elige un mapa 3.x o 4.x solo cuando sepas que corresponde al adaptador; `Unknown` conserva los indicadores en bruto para las asignaciones dudosas. Cambiar el mapa no graba firmware.

## Palancas analógicas y calibración

1. Mueve lentamente cada palanca por todo su recorrido y deja que vuelva al centro. Observa los valores en bruto y el rango.
2. Deja las palancas centradas **antes de abrir el menú**, especialmente con USB.
3. Abre `Analog calibration` y utiliza `Capture center` para el jugador correcto.
4. Elige `Display: Calibrated`. Empieza con un valor pequeño de `Deadzone`; los valores disponibles son 0, 2, 4, 8 y 16.
5. Utiliza `Invert X`, `Invert Y` o `Swap sticks` solo si es necesario. Cierra el menú y compara los resultados.

USB registra los últimos valores de las palancas observados antes de abrir el menú. La calibración cambia los valores X/Y de las palancas que se muestran en Controller Lab; no calibra el adaptador ni otros cores. Los valores en bruto siguen disponibles.

## Autofire

1. Observa la actividad RAW e identifica el bit del botón que quieres probar.
2. En `Autofire tests`, elige ese `Raw bit` y configura `Generator: Hold`.
3. Selecciona `Rate`: 5, 10, 15, 20 o 30 Hz.
4. Suelta el botón y vuelve a pulsarlo y mantenerlo pulsado. Compara la entrada en bruto, la salida generada y los contadores de impulsos.
5. Cuando termines, pon el generador en `Off`.

Después de habilitar la prueba, cambiar los ajustes o reconectar el mando, es necesario soltar el botón y pulsarlo de nuevo. Esta es una señal de prueba de laboratorio visible; no graba un ajuste de turbo en el mando ni habilita autofire en otro core.

## Vibración

Abre `Rumble tests` y utiliza `Test port 1` o `Test port 2`. Utiliza `Stop both tests` para detener las solicitudes de prueba del core. Las pruebas manuales emplean una ventana breve en el anfitrión, de unos 250 ms.

- **LLAPI:** la opción automática `LLAPI auto PSX-N64` está activada de forma predeterminada y solicita una prueba breve tras recibir una identificación compatible y estable. N64 necesita un Rumble Pak.
- **USB:** elige `USB motors: Both`, `Large` o `Small`. MiSTer Main, su opción de vibración y el dispositivo conectado deben admitir la solicitud.
- **SNAC:** la vibración nativa no está implementada en esta versión.

Que aparezca una solicitud o un estado de envío no confirma que el motor se haya movido físicamente. `Duration byte` y `Level byte` son valores de parámetros del firmware, no unidades físicas calibradas.

## 6. Opciones avanzadas de LLAPI

Para la primera comprobación, conserva los ajustes predeterminados **Enhanced 1.2 / Immediate / Extended ACK / Auto**. Cambia una opción cada vez al comparar el comportamiento.

- `Legacy + Josh` conserva el transporte LLAPI original y el mecanismo de vibración de Josh.
- `Enhanced 1.2` es el controlador mejorado conservado; `Enhanced 1.3 EXP` es una opción experimental de transporte independiente.
- La selección del controlador es independiente del firmware del adaptador. Legacy no significa firmware 3.x, y Enhanced no significa firmware 4.x.
- `LLAPI sync` selecciona un origen de sincronización para la prueba. No cambia la salida de vídeo a 50 Hz ni crea un modo CRT de 15 kHz.
- `User port OSD` controla si las pruebas nativas continúan o se suspenden mientras el menú está abierto. La observación USB tiene su propia pausa con el menú.

Utiliza `Clear statistics` para iniciar una nueva medición después de comprobar la configuración. El catálogo de perfiles y las ilustraciones describen referencias disponibles para las pruebas; no son una lista de mandos físicamente certificados.

## 7. Firmware BlisSTer: comprobar el paquete

Las pruebas normales de mandos no requieren abrir la sección de firmware. El componente auxiliar opcional de firmware es **solo para BlisSTer**; no incluye la programación del firmware de GPA.

Con el paquete completo instalado, el instalador auxiliar se encuentra en **Scripts → llapi_tool_firmware_install**. El auxiliar se inicia en modo `CHECK-ONLY`. Abrir el core, entrar en el modo de firmware o elegir `Check package` no graba firmware en el adaptador.

El paquete documentado contiene la imagen de firmware `3.0.034.1`; esto no identifica la versión ya instalada en tu adaptador. La programación efectiva es un procedimiento experimental independiente, con un auxiliar habilitado expresamente y confirmaciones de RESET. La validación de la grabación en hardware físico sigue pendiente. Consulta la [guía detallada del componente auxiliar de firmware](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/firmware/README.md) antes de plantearte una actualización.

## Resolver problemas

| Qué ves | Qué comprobar |
| --- | --- |
| No hay actividad en los botones | Comprueba la entrada P1/P2, el ajuste del adaptador y el cable. Con USB, comprueba el mapeado de MiSTer y cierra el menú. |
| P2 aparece sombreado | Comprueba la capacidad de los puertos nativos. GPA y las configuraciones clásicas 1P utilizan P1. Elige USB para P2 si lo necesitas. |
| La imagen es correcta, pero los nombres de los botones son incorrectos | Comprueba el mapa de botones LLAPI. Utiliza la actividad RAW para identificar la entrada que está llegando. |
| INSERT CONTROLLER sigue visible | Comprueba el encaje del mando, el cable correcto, el modo del adaptador y la conexión USER I/O. Significa que no ha llegado un informe LLAPI válido. |
| La imagen SNAC permanece sin un mando conectado | Representa el protocolo seleccionado. SNAC pasivo no puede determinar de forma fiable la presencia de un mando. |
| Las palancas USB no responden en el menú | Cierra el menú. Centra las palancas antes de volver a abrirlo para registrar el centro. |
| El autofire no empieza | Selecciona el bit en bruto activo, habilita Hold y después suelta y vuelve a pulsar el botón. |
| Se solicita vibración, pero no se produce | Comprueba la compatibilidad del dispositivo, el accesorio, la alimentación y los ajustes de vibración USB, según corresponda. Una solicitud no es una confirmación del motor; la vibración por SNAC nativo no está disponible. |
| Los menús son diferentes | Comprueba la versión de Controller Lab que aparece en pantalla. Esta guía describe la versión 1.1.3. |

## Descargas y guías de referencia

- [Distribución oficial de Controller Lab e información de las versiones](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer)
- [Referencia completa de Controller Lab 1.1.3](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/README.md)
- [Adaptadores y límites de jugadores nativos](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/ADAPTERS.md)
- [Cobertura de mandos, cables y perfiles](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/CABLE_PROFILE_COVERAGE.md)
- [SNAC — Tutoriales y soporte](https://ultimatemister.com/tutorials/snac/)
- [Guía de configuración de DaemonBite USB](https://ultimatemister.com/how-to-use-daemonbite-usb-controller-adapters-on-mister-fpga/)
- [Notas de la revisión 1.1.3 más reciente y cambios de N64](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/REVISION-1.1.3.md)
- [Notas de la versión pública 1.1.2 y paquetes de instalación](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md)

## ¿Necesitas ayuda con una prueba?

[Contacta con el soporte de Ultimate MiSTer](https://ultimatemister.com/contact-us/) e indica la versión de Controller Lab, el tipo de conexión, los modelos del adaptador y del mando, el cable y la entrada P1/P2 seleccionada, junto con una foto de la pantalla completa. Para problemas de mapeado LLAPI, incluye también las opciones LLAPI driver, ID table y Button map seleccionadas. Describe qué has pulsado y qué ha aparecido.

---

Actualizado el 9 de diciembre de 2026 para la revisión de desarrollo 1.1.3 más reciente. El paquete público verificado sigue siendo el 1.1.2. Los nombres de los menús se mantienen en inglés para coincidir con la pantalla de MiSTer. Las ilustraciones están identificadas como vistas previas o simulaciones; la compatibilidad depende del mando, adaptador, cable y firmware concretos.
