# KFCS · Kestrel Flight Control System

Controlador de vuelo en kOS para el **K-35 Kestrel X2** de Kerbal Space Program 1. El Banshee y el J Edgar sostienen el avión en vuelo vertical. Dos Panther permiten acelerar hasta que las alas sustentan el avión y volver a vuelo estacionario antes de aterrizar.

**0.8.18 experimental** · Kerbin · KSP 1.12.5 · 400 LF (200 + 200). Pendiente de validar el control de altura a 250 m/s.

## Instalación

1. Con KSP cerrado, guarda una copia de los archivos que vayas a reemplazar. Instala ModuleManager, kOS 1.6 y Mk2 Expansion con sus dependencias. La cabina Mk2 debe tener un módulo kOSProcessor. La instalación de desarrollo lo añade mediante MechJebForAll. Compruébalo en el SPH.
2. Copia el contenido de `GameData/` dentro de `GameData/` del juego. Incluye los dos complementos de KFCS. Sus fuentes están en [Plugins/src](Plugins/src).
3. Copia el contenido de `Scripts/` en `Ships/Script/`, conservando la carpeta `boot/`.
4. Copia [el X2](Aircraft/K-35-Kestrel-X2.craft) en `saves/<partida>/Ships/SPH/`. Inicia KSP y abre el avión en el hangar. Selecciona `kfcs_x2_boot.ks` en la CPU si no aparece seleccionado.
5. Comprueba los 400 LF, la capacidad de FanIntakeAir del Banshee (1,5), y las etiquetas de kOS `KFCS_FAN_052` y `KFCS_EDGAR_052`. Conserva los limitadores guardados en el avión. El diseño procede de una partida con mods adicionales y puede mostrar avisos de módulos ausentes. Falta validar la instalación mínima.

## Primer vuelo

- En pista, deja TCA y los Panther apagados, gas a cero y SAS en estabilidad. El arranque espera conexión con el KSC. También puedes ejecutar `RUNPATH("0:/kfcs.ks").` desde la terminal si el controlador aún no está activo.
- Pulsa **TEST** y verifica el despliegue y el gas independiente antes de pulsar **TAKEOFF**. Ante un fallo de diagnóstico, revisa los complementos y las etiquetas.
- Estabiliza en **HOVER**. Prueba **CRUISE** a 100 m/s en espacio despejado. Aumenta por etapas a 150, 200 y 250 m/s. Vigila la altura sobre el terreno y la reserva de combustible.
- Vuelve a **HOVER** con distancia para frenar y usa **LAND** sobre terreno llano. **AG2** devuelve el control manual. ALT indica altura sobre el nivel del mar.
- Los registros de esta versión aparecen en `Ships/Script/` con prefijo `kfcs0818_`. Para evaluar las oscilaciones compara el error de altura y la velocidad vertical durante un tramo a velocidad constante.

## Desarrollo

KFCSAux expone los campos de gas independiente a kOS. KFCSPitch lee el mando de cabeceo y la respuesta aplicada para diagnóstico. El script ajusta PITCHTS de SteeringManager en crucero. La compatibilidad del diagnóstico depende de la versión de kOS.

Consulta el [historial](CHANGELOG.md) y el [diseño inicial de transición](Docs/Transicion-X2.md). Ese diseño documenta la versión 0.5.0 y sus grupos de acción antiguos.

Los mods externos y el juego se instalan por separado. Véase [LICENSE](LICENSE).

## Licencia

Copyright © 2026 eontech64.

El código, los complementos, la documentación y el diseño del K-35 Kestrel X2 propios de este proyecto se distribuyen bajo la [GNU General Public License, versión 3](LICENSE) (GPL-3.0-only). Puedes usarlos, modificarlos y redistribuirlos conforme a sus términos. El juego y los mods de terceros conservan sus respectivas licencias.
