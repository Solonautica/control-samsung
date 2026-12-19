# Control Samsung

App de Android hecha en Flutter para manejar televisores Samsung desde el celular.

- **TV Samsung con Wi-Fi (Tizen):** se conecta por la red de la casa. Cada celular tiene su propio nombre y su propio permiso en el TV, así que varios celulares pueden estar conectados al mismo tiempo. Prende el TV con Wake-on-LAN.
- **TV Samsung viejo por infrarrojo:** desde un celular con emisor infrarrojo (por ejemplo los Xiaomi y Redmi), con la tecla SMART HUB y un probador de códigos en Configuración.
- **Control completo y reducido:** juntando dos dedos queda solo lo básico (flechas, OK, Volver y volumen).
- **Touchpad:** deslizando hacia el costado aparece un touchpad para moverse con gestos.
- **Skins:** varias apariencias que se cambian con un toque, estilo Winamp.

## Cómo compilarla

1. Instalá Flutter y Android Studio (o VS Code con la extensión de Flutter).
2. En la carpeta del proyecto: `flutter pub get`
3. Conectá el celular con la depuración USB activada y corré `flutter run`.

La primera vez que se conecta por Wi-Fi, el TV pregunta si permitís el celular: hay que aceptar con el control del TV.

## Para agregar una skin

Las skins están en `lib/skins.dart`. Al principio del archivo hay una explicación de cómo sumar una nueva.

## Historial

`LEEME.md` tiene lo que cambió en cada versión.

## Licencia

MIT. Ver `LICENSE`.

Desarrollado by Edujgl (Tumba)
