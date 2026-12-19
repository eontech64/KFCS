# K-35 Kestrel X2 · Transición prevista

En 0.5.0 KFCS aún controla el gas principal durante VTOL. Los Panther deben permanecer apagados durante el control automático. AG4 alterna las puertas del Banshee y Deploy del Edgar, sin cambiar el encendido. AG3 alterna ambos motores VTOL y por tanto no sirve para la transición a crucero.

## Objetivo del piloto

- Gas principal del piloto para ambos Panther. Dry y Wet al 100 % en el X2 guardado.
- Gas independiente de Banshee y J Edgar bajo KFCS durante vuelo vertical. Conservar los limitadores del piloto. Validar primero la escala del eje con gas cero, respuesta simétrica y transferencia a MANUAL sin saltos.
- Al pasar a crucero, retirar gradualmente sustentación VTOL, apagar únicamente el Banshee y cerrar sus puertas. Quitar Deploy al Edgar y mantenerlo encendido para aportar empuje horizontal. Coordinar su gas con el principal una vez orientado. No cortar ambos con AG3.
- Para regresar, reducir el empuje del Edgar antes de girar su tobera. Confirmar Deploy vertical y apertura del Banshee antes de pedir sustentación. Comprobar el empuje real.
- Verificar en pista dos ciclos de AG4 con motores apagados. El CSV registra ag4 y edgar_deploy. El campo Deploy es una orden, no una medida física del ángulo. Evitar alternar a ciegas si los dos mecanismos pierden sincronización.
