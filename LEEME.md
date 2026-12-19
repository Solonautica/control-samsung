# Control Samsung (versión 4)

Control remoto por Wi-Fi para TV Samsung. Desarrollado by Edujgl (Tumba).

## Armar el proyecto
1. En una terminal, en la carpeta donde guardás tus proyectos:
   flutter create --org com.edujgl control_samsung
2. Abrí la carpeta control_samsung en VS Code.
3. Borrá la carpeta lib que creó Flutter y pegá la mía entera (lib con screens y widgets adentro).
4. Reemplazá por los míos: pubspec.yaml, test/widget_test.dart y android/app/src/main/AndroidManifest.xml.
5. En la terminal: flutter pub get
6. Con el celular enchufado por USB (depuración activada): flutter run
7. Para el celular de Mati: flutter build apk --release
   El instalador queda en build/app/outputs/flutter-apk/app-release.apk

## Primera conexión (una vez en cada celular)
1. La app abre Configuración sola. Poné el nombre del celular ("Control de Edu" o "Control de Mati").
2. Tocá "Buscar TV en mi Wi-Fi" y elegí tu TV (o poné la IP a mano).
3. En el TV aparece un cartel: elegí Permitir con el control original.
4. Listo: desde ahí conecta solo al abrir la app, o con el botón CONECTAR.

Si el TV no muestra el cartel o rechazó el celular:
Configuración > General > Administrador de dispositivos externos > Administrador de conexión de dispositivos.
Ahí revisá la Lista de dispositivos y permití el celular.

## Prender el TV cuando está apagado del todo
Activá en el TV: Configuración > General > Red > Configuración experta > Encender con dispositivo móvil
(el nombre puede variar un poco según el modelo). Después buscá el TV una vez con la app
con el TV prendido, así aprende su MAC.

## Skins
Dos estilos: Crystal Glass (vidrio oscuro) y Crystal RC-02 (claro).
Botón de la paleta (arriba a la derecha): un toque cambia de skin, dejándolo apretado muestra la lista.
Para agregar skins nuevas: lib/skins.dart (ahí está explicado).

## Netflix y YouTube
Los botones de abajo abren cada app en el TV. La app le pide al TV su lista de apps
para saber el código de cada una; si no la consigue, usa los códigos conocidos.

## Cambios de la versión 2
Cambian: lib/main.dart, lib/samsung_tv.dart, lib/skins.dart, lib/widgets/remote_button.dart,
lib/screens/remote_screen.dart y lib/screens/setup_screen.dart.
No cambian: pubspec.yaml, lib/settings_store.dart, AndroidManifest.xml ni test/widget_test.dart.

## Cambios de la versión 3
Se sacaron 123, INFO, GUÍA y la fila de reproducción. Se sumó SUBT (subtítulos):
un toque manda la tecla de subtítulos; dejándolo apretado abre los accesos de
accesibilidad del TV, donde está Subtítulos.
Cambian: lib/screens/remote_screen.dart y lib/samsung_tv.dart.

## Cambios de la versión 4
Flechas y OK más grandes; Netflix y YouTube más chicos.
SUBT: un toque manda la tecla de subtítulos (KEY_CAPTION); dejándolo apretado manda
la otra (KEY_SUB_TITLE). Ya no abre los accesos de accesibilidad. El idioma no se
puede elegir desde el control: lo elige cada app y recuerda el último que usaste.
Cambia: lib/screens/remote_screen.dart.

## Versión 5 (touchpad y dictado por voz)

- Botón PAD naranja debajo de SUBT: abre una segunda pantalla.
- Touchpad en modo FLECHAS: deslizar = flechas, tocar = OK, mantener = Volver. Anda en todo el TV.
- Touchpad en modo PUNTERO: mueve el puntero como un mouse, tocar = click. Solo se ve en el navegador de internet del TV.
- Dictado: tocá el micrófono naranja, después el micrófono del teclado del celular, hablá y tocá ENVIAR AL TV. Lo escribe en el buscador que tenga abierto el TV.
- No escribe en YouTube ni Netflix: esas apps usan su propio teclado y no reciben texto de afuera.
- Archivos que cambian: lib/samsung_tv.dart, lib/screens/remote_screen.dart, lib/screens/setup_screen.dart (versión 5.0.0) y uno nuevo: lib/screens/touch_screen.dart.
- Sin paquetes nuevos ni permisos nuevos (el micrófono lo maneja el teclado del celular).

## Versión 6 (búsqueda en YouTube)

- El botón MUDO ya no queda de color: va igual que los demás.
- La pantalla PAD queda solo con flechas (se sacó el puntero y el botón BUSCAR del TV).
- Búsqueda por voz: dictás y tocás BUSCAR EN YOUTUBE. Si el TV tiene un teclado abierto, lo escribe ahí. Si no, abre YouTube pasándole la búsqueda (a prueba). Si eso no anda, abre YouTube normal.
- Archivos que cambian: lib/samsung_tv.dart, lib/screens/touch_screen.dart, lib/screens/remote_screen.dart y lib/screens/setup_screen.dart (versión 6.0.0).
- Sin paquetes ni permisos nuevos.

## Versión 7 (arreglo del teclado en PAD)

- Arreglado: en la pantalla PAD el teclado del celular aparecía y se escondía solo. Pasaba porque la pantalla se rearmaba al aparecer el teclado y el cuadro de texto perdía el foco.
- La búsqueda por voz ahora está arriba de todo, así queda a la vista con el teclado abierto. El touchpad se achica mientras escribís.
- Archivos que cambian: lib/screens/touch_screen.dart y lib/screens/setup_screen.dart (versión 7.0.0).

## Versión 8 (búsqueda por el celular y skin ONYX 3D)

- Skin nueva: ONYX 3D, negra, minimalista y con relieve. Se elige con el botón de skins como las otras.
- Búsqueda: YouTube del TV no deja que otra app escriba en su buscador. Ahora BUSCAR EN YOUTUBE abre la búsqueda en la app de YouTube del celular y abre YouTube en el TV. Elegís el video y tocás el botón de transmitir (el rectángulo con ondas) para verlo en el TV.
- Paquete nuevo: url_launcher (de los equipos de Flutter). Después de pegar pubspec.yaml, corré "flutter pub get".
- Archivos que cambian: pubspec.yaml, android/app/src/main/AndroidManifest.xml, lib/skins.dart, lib/samsung_tv.dart, lib/screens/touch_screen.dart y lib/screens/setup_screen.dart (versión 8.0.0).

## Versión 9 (skin CARBON 3D)

- Skin nueva: CARBON 3D. Carcasa con trama de fibra de carbono, botones con brillo y sombra (efecto 3D) y el OK en rojo. El touchpad también lleva la fibra de carbono. Se elige con el botón de skins como las otras tres.
- Archivos que cambian: lib/skins.dart, lib/widgets/remote_button.dart, lib/screens/remote_screen.dart, lib/screens/touch_screen.dart, lib/screens/setup_screen.dart (versión 9.0.0) y uno nuevo: lib/widgets/carbon_fiber.dart.
- Sin paquetes ni permisos nuevos.

## Versión 10 (control reducido para YouTube)

- Control reducido: juntá dos dedos sobre la pantalla (como achicando una foto) y quedan solo las flechas con OK, Volver y el volumen. Separando los dedos vuelve el control completo. También está el botón de las flechitas arriba, al lado del de skins. La app se acuerda cómo lo dejaste.
- Se sacó la búsqueda por voz y el paquete url_launcher: abría YouTube en el celular y no en el TV. En la pantalla PAD quedó un botón ABRIR YOUTUBE EN EL TV; para buscar, entrás a la lupa con el touchpad y elegís las letras en el teclado del TV.
- Archivos que cambian: pubspec.yaml (sin url_launcher), android/app/src/main/AndroidManifest.xml, lib/screens/remote_screen.dart, lib/screens/touch_screen.dart y lib/screens/setup_screen.dart (versión 10.0.0). Después de pegar pubspec.yaml, corré "flutter pub get".

## Versión 11 (medidas del Redmi Note 10 Pro y del Poco X6 Pro)

- Revisada en las pantallas de los dos celulares (6,67", 20:9, con barra de gestos o de botones abajo y la cámara arriba), también con la letra del celular agrandada.
- El control queda centrado en la pantalla, no pegado arriba.
- En el control reducido la cruz de flechas es más grande: usa todo el ancho.
- Los textos de los botones (VOLVER, SUBT, FUENTE…) ya no se salen si el celular tiene la letra grande.
- Archivos que cambian: lib/screens/remote_screen.dart, lib/widgets/remote_button.dart y lib/screens/setup_screen.dart (versión 11.0.0). Sin paquetes ni permisos nuevos.

## Versión 12 (ONYX más claro y skin FORJA INDUSTRIAL)

- ONYX 3D un poco más clara: la carcasa, los botones y los textos se ven mejor y el relieve se nota más.
- Skin nueva: FORJA INDUSTRIAL, con onda de rock pesado. Carcasa de metal gastado con rayones y manchas de óxido, botones de acero con brillo, letra tipo máquina y el OK en rojo. El touchpad también lleva el metal. Es un diseño propio, sin nombres ni logos de bandas.
- El texto de estado (Conectando…) va siempre con la letra común, así entra en una línea.
- Archivos que cambian: lib/skins.dart, lib/screens/remote_screen.dart, lib/screens/touch_screen.dart, lib/screens/setup_screen.dart (versión 12.0.0) y uno nuevo: lib/widgets/worn_metal.dart. Sin paquetes ni permisos nuevos.


## Versión 13

- Skin nueva FUNDICIÓN (ACERO Y FUEGO): acero negro con chapas remachadas, brasas que iluminan desde abajo, chispas, botones de acero y el OK color fuego. Diseño propio, sin nombre, logo ni letra de ninguna banda. El touchpad también lleva el acero con brasas.
- Cambian: lib/skins.dart, lib/screens/remote_screen.dart, lib/screens/touch_screen.dart, lib/screens/setup_screen.dart (versión 13.0.0) y el archivo nuevo lib/widgets/ember_steel.dart.
- Sin paquetes ni permisos nuevos.

## Versión 14

- FORJA rehecha como FORJA GRUNGE: collage claro de papel gastado y recortes pegados, palabras sueltas tipo esténcil (inventadas), trazos de tinta negra y aerosol rojo oscuro con chorreados. Botones color papel, OK y encendido rojo oscuro. Diseño propio, sin nombre, logo, letra ni tapas de ninguna banda.
- FUNDICIÓN rehecha como FUNDICIÓN CHAPA OXIDADA: chapa antideslizante (semilla de melón) bien oxidada, con manchas de óxido naranja y marrón, picaduras, chorreados y el relieve de la chapa.
- Cambian: lib/skins.dart, lib/screens/remote_screen.dart, lib/screens/touch_screen.dart, lib/screens/setup_screen.dart (versión 14.0.0) y los archivos nuevos lib/widgets/grunge_collage.dart y lib/widgets/rusty_plate.dart.
- Ya no se usan lib/widgets/worn_metal.dart ni lib/widgets/ember_steel.dart: se pueden borrar (si quedan, no molestan).

## Versión 15

- El control y el touchpad son dos páginas, una al lado de la otra. Se pasa de una a otra deslizando hacia el costado, tocando CONTROL / TOUCHPAD en la barra de abajo o con el botón PAD. En el touchpad, deslizar adentro del recuadro manda flechas y no cambia de página: para cambiar, deslizá desde afuera del recuadro o usá la barra. El botón Atrás del celular, desde el touchpad, vuelve al control.
- El touchpad también se achica con el pellizco (o con su botón de arriba): queda el touchpad más grande, Volver y el volumen. El control y el touchpad se achican y se agrandan juntos. Mientras pellizcás, el touchpad no manda flechas.
- Espacios un poco más justos en el control para que entre entero arriba de la barra.
- Cambian: lib/screens/remote_screen.dart, lib/screens/touch_screen.dart y lib/screens/setup_screen.dart (versión 15.0.0).

## Versión 16

- El touchpad reducido ahora es un recuadro chico en el medio de la pantalla, con Volver y el volumen pegados abajo.
- Cambian: lib/screens/touch_screen.dart y lib/screens/setup_screen.dart (versión 16.0.0).

## Versión 17

- El touchpad reducido ahora achica toda la pantalla, igual que el control reducido: queda una carcasa chica en el medio con el touchpad, Volver y el volumen.
- Cambian: lib/screens/touch_screen.dart y lib/screens/setup_screen.dart (versión 17.0.0).

## Versión 18

- SUBT: un toque ahora manda la tecla de subtítulos (KEY_SUB_TITLE), para ir al menú de subtítulos sin la ventana de Atajos de accesibilidad. Dejándolo apretado manda la tecla anterior (KEY_CAPTION).
- Skin nueva TITANIO / CEPILLADO: metal oscuro cepillado, botones de metal con brillo, OK naranja que se ilumina y encendido rojo.
- Cambian: lib/skins.dart, lib/screens/remote_screen.dart, lib/screens/touch_screen.dart y lib/screens/setup_screen.dart (versión 18.0.0). Nuevos: lib/widgets/brushed_metal.dart y lib/widgets/skin_texture.dart.

## Versión 19

- 4 skins nuevas, hechas a partir de las imágenes que mandó Edu (diseños propios):
  - NAVE / INDUSTRIAL: chapa gris gastada con remaches, marcas azules y OK azul que brilla.
  - LATÓN / VAPOR: bronce y cobre con engranajes, caño y tornillos; botones de latón y OK ámbar.
  - CREMA / RETRO: plástico crema, OK crema con borde naranja, encendido naranja.
  - NEÓN / HOLOGRAMA: azul marino con cuadrícula, contornos celeste y violeta, OK que brilla.
- Cambian: lib/skins.dart, lib/widgets/skin_texture.dart, lib/screens/setup_screen.dart (19.0.0).
- Nuevos: lib/widgets/hull_panel.dart, brass_gears.dart, retro_panel.dart, neon_grid.dart.

## Versión 20

- NAVE, LATÓN, CREMA y NEÓN rehechas para parecerse a las imágenes de referencia: cada una tiene su cruz de flechas (en gajos en NAVE, NEÓN y LATÓN; botones redondos en CREMA), su OK, sus botones (cuadrados con marco, redondos de latón, cuadrados de colores), volumen tipo barra con marcas, grupo FUENTE/TV/MENÚ propio y marco para Netflix y YouTube.
- FORJA GRUNGE ahora se llama LINKIN PAD (solo cambia el nombre).
- Archivos que cambian: lib/skins.dart, lib/screens/remote_screen.dart, lib/screens/setup_screen.dart y nuevo lib/widgets/themed_parts.dart.

## Versión 21

- TITANIO / CEPILLADO rehecha como la imagen de referencia: cruz de metal cepillado en 4 gajos con flechas en botones redondos, OK naranja que brilla, botones redondos con lucecita (naranja en INICIO, SUBT y PAD), MUDO rojo, volumen tipo balancín con estrías y FUENTE/MENÚ cuadrados en un marco.
- Archivos que cambian: lib/skins.dart, lib/widgets/themed_parts.dart, lib/screens/remote_screen.dart y lib/screens/setup_screen.dart.

## Versión 22: TV de la pieza por infrarrojo

- Nuevo modo INFRARROJO para el TV de la pieza (Samsung serie J), desde un celular con emisor infrarrojo (el Redmi Note 10 Pro).
- Al lado del estado de conexión hay un botón CRYSTAL / PIEZA para elegir qué TV manejar. En CRYSTAL todo sigue igual (Wi-Fi).
- En PIEZA, la fila de Netflix y YouTube pasa a ser un botón SMART HUB, y todos los botones y el touchpad mandan señal infrarroja.
- SMART HUB usa el código 121 de los códigos Samsung públicos. En Configuración > TV de la pieza se puede probar otro número con − / + y Probar, y volver con "Volver al 121".
- Archivos que cambian:
  - lib/ir_blaster.dart (nuevo)
  - lib/samsung_tv.dart
  - lib/settings_store.dart
  - lib/screens/remote_screen.dart
  - lib/screens/touch_screen.dart
  - lib/screens/setup_screen.dart (22.0.0)
  - lib/main.dart (solo un comentario)
  - android/app/src/main/AndroidManifest.xml (permiso TRANSMIT_IR)
  - android/app/src/main/kotlin/com/edujgl/control_samsung/MainActivity.kt (reemplaza el que creó Flutter)
- Sin paquetes nuevos. Como cambia la parte de Android, hay que volver a instalar con Run (no alcanza la recarga rápida).
