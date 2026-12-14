# Validación de detección y ciclo de vida

Se verificaron compilación, empaquetado y compatibilidad de la superficie
pública. Las pruebas de comportamiento documentadas se ejecutaron con
SourcePawn 1.12 y dependencias simuladas.

| Área | Resultado local |
|---|---|
| Boomer | Pasaron 7 casos de reentrada, supresión y orden Pop/Death. Pruebas posteriores cubrieron Pop después de 100 ms y resolución dentro de la ventana de 3 s para spawn conocido. La muerte con spawn desconocido y sin señal resolutiva sigue bajo diagnóstico. |
| Cierre, bosses y resúmenes | Pasaron las pruebas de reapertura, cierre doble o reentrante, reemplazo de sesión y publicación Skills → Kills desde el buffer congelado. Los builders de KeyValues se simularon. |
| MapEnd y Player-Stats | Pasaron 18 escenarios de cierre, entre ellos ambos órdenes de callbacks, el cierre repetido, los IDs antiguos y la reentrada. Una prueba adicional verificó retirada y recarga del proveedor. |
| Observador de eventos | Pasaron 31 pruebas Python, incluidas pruebas con compilación y VM, para pasividad, firmas, recarga, serialización, referencias y cierre. |

## Controles verificados en SRCDS local con Left4DHooks 1.175

| Caso controlado en Scavenge | Resultado observado desde las APIs de Skills y Stats |
|---|---|
| Hunter bloqueado en el pre y Hunter rechazado por `survivor_no_pounce_or_hang` | Ambos dejaron los contadores a cero. En el segundo caso sí llegó el post, con la víctima del pin a cero. |
| Hunter desde una altura registrada de 600 contra un superviviente con 10 de vida | El motor informó 25 de daño. El superviviente ya estaba incapacitado al recibirse `lunge_pounce`. Se publicó un HighPounce con `actor_damage=25` y se contó un contacto. |
| Hunter contra una víctima que ya estaba incapacitada antes del golpe | Stats contó un contacto. Skills emitió cero HighPounce. |
| Agarre de Smoker y monta de Jockey forzados mediante sus natives de Left4DHooks | Cada contador subió una vez. El stock de cada clase identificó a la víctima correcta. |
| Charger cargando, incapacidad y evento de cornisa con otro causante | La incapacidad sola produjo cero habilidades de cornisa. Con Smoker como causante se publicó una sola habilidad de Smoker. Con un nuevo impacto y el Charger como causante se publicó una sola de Charger. |

Las interacciones de Hunter, Smoker y Jockey se iniciaron mediante natives de Left4DHooks. En el caso de cornisa se controlaron el estado y los eventos de la víctima para probar el orden y la atribución.

### Avisos de caída del Charger

En Scavenge local se grabó el chat en una demo de SourceTV y se observaron
los forwards de la API por separado. En la caída transportada, Left4DHooks
confirmó el agarre, SDKHooks aplicó el daño para provocar la incapacitación
y luego la muerte por caída. Al incapacitarse, la víctima seguía agarrada y
la velocidad vertical de ambos era de −360 unidades por segundo. La sonda
controló la altura, el orden de las señales y el post del slam.

| Secuencia | Avisos grabados con la corrección |
|---|---|
| Víctima transportada, incapacitación en el aire y muerte por caída | Un `InstaKill`. |
| Víctima transportada, incapacitación sin instakill | Un aviso de incapacitación al vencer la ventana. |
| Mismo caso con `Plugin_Handled` en el forward de incapacitación | Ningún aviso. |
| Víctima desplazada por impacto, incapacitación sin instakill | Un aviso de incapacitación. |
| Víctima desplazada por impacto, incapacitación y muerte por caída | Un `InstaKill`. |

Con el binario anterior, ambas muertes mostraron primero la incapacitación y
después la instakill. Las dos muertes conservaron el orden público `ChargerDeathSetup` →
`ChargerInstaKill`. Para repetir el control en una partida natural, compara el
chat con los userids de la pareja, los ticks de incapacitación y muerte y la
velocidad vertical durante el transporte. [Regla del detector](../detection/charger.md#chargerdeathsetup)

## Pendiente en SRCDS

- Validar que los eventos del motor y los hooks efectivos producen los
  anuncios, forwards, cantidades y KeyValues esperados para las [familias de skills](scenarios.md).
- Confirmar el orden real de Pop/Death, efectos de la planificación de
  timers, impactos, desconexión, slot reutilizado y el Boomer cuyo spawn
  no se observó.
- Repetir cierres por modo, readyup, halftime, restart, MapEnd, carga y
  retirada de Player-Stats y recarga del plugin.
- Comparar captura del motor, SDKHooks y Left4DHooks, incluidos cambios
  de mapa, referencias sin edict y callbacks diferidos del observador.

Usa la [guía del observador](../../tools/smoke/README.md) para verificar
la integridad de la captura y correlacionar los tres streams por sesión,
tick y fase. Estas pruebas de VM usan entradas controladas. La aceptación
de gameplay requiere evidencia de SRCDS.
