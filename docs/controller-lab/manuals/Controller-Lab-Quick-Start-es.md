# Controller Lab — Guía rápida

Español | 9 de diciembre de 2026

**Paquete público: 1.1.2. Guía de desarrollo: 1.1.3.** La descarga pública verificada el 9 de diciembre de 2026 es la versión 1.1.2. Los nuevos selectores del menú principal y la pantalla `INSERT CONTROLLER` pertenecen a la versión 1.1.3, que aún no dispone de un paquete público validado. Abajo se indican ambas ubicaciones de los menús.

## 1. Instalar y abrir Controller Lab

1. Instala el paquete público de la [distribución oficial](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer) mediante su canal Update All, o extrae el paquete SD-root completo en la raíz de la tarjeta SD. No necesitas una ROM de juego ni SDRAM.
2. Abre **SNAC+LLAPI Enhanced → Utilities → Controller Lab**.
3. Pulsa `F12` en un teclado USB para abrir el menú y elegir la conexión. Cierra el menú para observar las entradas.

## 2. Elegir cómo está conectado el mando

![Esquema lógico de conexiones: USB a la entrada USB de MiSTer, LLAPI mediante BlisSTer o GPA Advanced y SNAC mediante el adaptador compatible a USER I/O.](../assets/connections-es.png)

Esquema de conexiones, sin asignación eléctrica de pines. LLAPI y SNAC son alternativas en el mismo puerto USER I/O; USB puede seleccionarse de forma independiente para cada jugador.

| Conexión | Configuración y entradas disponibles |
| --- | --- |
| **USB** | Usa un puerto USB normal. Elige `USB (MiSTer)` para el jugador y utiliza `Define joystick buttons` si necesitas configurar la asignación. |
| **BlisSTer** | Usa la conexión USER I/O dedicada. Selecciona `LLAPI` y `BlisSTer 2P`. Están disponibles P1 y P2 nativos. |
| **GamerPro Advanced** | Usa el conversor de niveles y el cableado USER I/O documentados. Selecciona `LLAPI` y `GPA Adv. 1P`. Usa P1 nativo; P2 puede usar USB. |
| **SNAC** | Usa una interfaz compatible en USER I/O. Selecciona `SNAC` y el sistema y adaptador correctos. Elige `Classic 1P` para un adaptador clásico de un puerto; N64 dedicado de cuatro puertos usa `Ports 1-2` / `Ports 3-4`. |

**Una conexión nativa compartida:** LLAPI y SNAC no pueden funcionar a la vez en USER I/O. USB puede funcionar junto a cualquiera de los dos. Un conector USER I/O con forma de USB no es un puerto USB normal, y una toma para mandos con forma de HDMI no es una conexión de vídeo HDMI.

## 3. Encontrar los controles en tu versión

| Ajuste | Versión pública 1.1.2 | Desarrollo 1.1.3 |
| --- | --- | --- |
| Modo nativo | `Connections → User port` | `User port mode` en el menú principal |
| Origen de entrada del jugador | `Controllers → Edit port → Source: User port / MiSTer USB` | `P1 input` / `P2 input` en el menú principal |
| Adaptador y sistema SNAC | En `Connections`; el sistema SNAC es `Protocol` | En `LLAPI / SNAC setup`; usa `SNAC system` |
| Pruebas | `Analog` / `Autofire` / `Rumble` | `Analog calibration` / `Autofire tests` / `Rumble tests` |

## 4. Realizar las pruebas

1. **Botones:** pulsa y suelta cada dirección y botón. Si RAW reacciona pero el nombre es incorrecto, comprueba la asignación de botones.
2. **Palancas:** recorre todo el rango y céntralas antes de abrir el menú. Usa `Capture center` y compara con `Display: Calibrated`. Esto cambia la visualización dentro de Controller Lab.
3. **Autofire:** selecciona el `Raw bit` activo, `Generator: Hold` y una `Rate` admitida entre 5 y 30 Hz. Suelta, vuelve a pulsar y mantén. Al terminar, vuelve a `Off`.
4. **Vibración:** usa `Test port 1` / `Test port 2` y detén las solicitudes con `Stop both tests`. N64 necesita Rumble Pak. USB requiere compatibilidad de MiSTer Main y del dispositivo; la vibración SNAC nativa no está implementada.

## Interpretar los resultados

**P2 sombreado:** comprueba el número de puertos nativos o selecciona USB para P2. **USB sin actividad:** cierra el menú y comprueba la asignación.

**INSERT CONTROLLER en 1.1.3:** espera un informe LLAPI válido; comprueba el cable y la conexión. USB muestra una imagen genérica y SNAC pasivo muestra el protocolo seleccionado. Las imágenes no confirman la presencia física.

**Límites de las mediciones:** los intervalos entre informes no son latencia entre el botón y la pantalla. Una solicitud de vibración enviada no confirma el movimiento del motor. Las pruebas normales no requieren grabar firmware.

## Instrucciones completas y soporte

El [manual completo](Controller-Lab-Manual-es.pdf) cubre todos los menús, límites SNAC, asignación y el procedimiento experimental de firmware. Para solicitar [soporte](https://ultimatemister.com/contact-us/), indica la versión, conexión, mando y adaptador, ajustes e incluye una foto de la pantalla completa.

Actualizado el 9 de diciembre de 2026 para la revisión de desarrollo 1.1.3 más reciente. El paquete público verificado sigue siendo el 1.1.2. Los nombres de los menús se mantienen en inglés para coincidir con la pantalla de MiSTer. Las ilustraciones están identificadas como vistas previas o simulaciones; la compatibilidad depende del mando, adaptador, cable y firmware concretos.
