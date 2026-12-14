# Charger Flows

Este documento resume los flujos actuales de skills relacionadas con `Charger`.

## Skills

- `ChargerLevel`
- `ChargerInstaKill`
- `ChargerDeathSetup`
- `ChargerClawSummary`
- `SpecialPinClear` en el contexto de `Charger`

## ChargerLevel

### Sources

- `player_hurt`
- `player_death`
- `SDKHook_OnTakeDamage`
- `SDKHook_OnTakeDamagePost`

`player_hurt` queda solo como contexto complementario. El daño canónico usado por `ChargerLevel` se captura desde `SDKHook_OnTakeDamagePost`.

La muerte genérica de `Charger` ya no debe ganarle a `ChargerLevel`.
El flujo actual difiere el `ChargerKill` un tick corto para dejar que la
clasificación rica de `Level` se resuelva primero.

### State

- `g_DetectChargerDamageSnapshot`
- `g_bDetectChargerCharging`
- `g_fDetectChargerChargeSeenAt`
- `g_bDetectChargerKilledMelee`
- `g_bDetectChargerKilledCharging`
- `g_DetectPendingChargerDeath`

Fuentes para el estado de charge:

- `ability_use` con `ability_charge` abre una carga nueva;
- `charger_charge_start` es observacional: puede repetirse o llegar después de
  `charger_charge_end`, por lo que no reinicia Bowl ni reabre la carga;
- `charger_charge_end`
- `charger_killed`

### Emit

Se emite `ChargerLevel` cuando:

- el `Charger` muere por melee,
- seguía en `charge` o el juego reporta que murió `charging`,
- y el golpe final cumple el umbral tecnico de `level`.

### Properties

- `damage`
- `chip_damage`
- `perfect`

Notas:

- `chip_damage` sigue existiendo como dato tecnico del evento;
- `damage` y `actor_damage` deben representar daño efectivo de la jugada, no
  `raw damage` inflado del melee final;
- la ventana de `charge` decide si la kill califica como `ChargerLevel`;
- el suffix visible `damage/shots` puede resumir el total del actor sobre la
  vida del `Charger` que termina cerrando ese `Level`;
- ese agregado visible no cambia la evaluación de `perfect` ni de `assists`,
  que sigue dependiendo de la ventana técnica;
- el announce visible ya no usa wording explicito de `chip`;
- toda variante no perfecta de `Level` imprime `Level ... (dmg/shots)`;
- si hubo asistencia previa, el chat imprime `Level ... (dmg/shots), asistido por ...`;
- `Level (Perfecto)` reemplaza al `Level` limpio y ocupa su lugar en chat.

### Flow

```mermaid
flowchart TD
    A[ability_use con ability_charge] --> B[Open effective charge window]
    B --> C[OnTakeDamage / OnTakeDamagePost on Charger]
    C --> D[charger_killed reports melee/charging]
    D --> E{Melee and charging context valid}
    E -->|no| F[Allow delayed ChargerKill]
    E -->|yes| G[Emit ChargerLevel]
    G --> H[Suppress delayed ChargerKill]
```

## ChargerInstaKill

### Sources

- `L4D2_OnStartCarryingVictim_Post`
- `charger_impact`
- `L4D2_OnSlammedSurvivor_Post`
- `L4D2_OnPummelVictim_Post`
- `L4D_OnFatalFalling`
- `L4D_OnFalling`
- `L4D_OnIncapacitated_Post`
- `player_incapacitated_start`
- `L4D_OnLedgeGrabbed_Post`
- `player_hurt`
- `player_death`

### State

- `g_iDetectChargeOwner`
- `g_bDetectChargeWasCarried`
- `g_fDetectChargeStartTime`
- `g_fDetectChargeOrigin`
- `g_iDetectChargeFlags`
- `g_iDetectChargeMapDamage`
- `g_fDetectChargeLastMapDamageTime`
- `g_fDetectChargeIncapTime`
- `g_bDetectChargeSlamResolved`
- `g_DetectChargeAssister`

Flags relevantes:

- `DCFLAG_FALL`
- `DCFLAG_DROWN`
- `DCFLAG_TRIGGER`
- `DCFLAG_HURTLOTS`
- `DCFLAG_AIRDEATH`
- `DCFLAG_KILLEDBYOTHER`
- `DCFLAG_DEADLY`
- `DCFLAG_INCAP`
- `DCFLAG_LEDGE`

### Emit

Se emite `ChargerInstaKill` cuando:

- un survivor queda asociado al flujo de `charge`,
- la muerte final ocurre dentro de la ventana atribuible,
- la muerte viene del desplazamiento, caída, trigger, drown o daño de mapa del flujo,
- y el último infectado responsable sigue siendo el `Charger`.

No se emite si otro SI se vuelve el causante principal de la muerte.

Si existe un infected distinto del `Charger` que estaba dominando o pinneando a
la víctima al abrirse la secuencia, esa identidad puede quedar como `assist` del
`ChargerInstaKill`.

### Properties

- `height`
- `distance`
- `damage`
- `incapped`
- `fatal_fall`
- `deadly_slam`

### Internal Terms

Estos conceptos deben mantenerse como nombres tecnicos en codigo y API:

- `ledge_hang`
  - el survivor termina colgando del borde
- `deadly_slam`
  - el survivor muere por el golpe/estrellon de la carga
- `fatal_fall`
  - el survivor muere por la caida posterior al desplazamiento del Charger
- `was_carried`
  - la víctima principal fue la cargada por el `Charger`
  - no forma parte del contrato público actual, pero sí se usa para el wording del announce

En chat no hace falta exponer esos nombres literalmente. El announce debe priorizar el resultado visible:

- `deadly_slam` -> `Estrellado`
- `fatal_fall` -> `Caida`
- `!was_carried` -> `Impacto`

El announce actual compone un sufijo corto, por ejemplo:

- `Charger (X) hizo un InstaKill a Rochelle (89 Altura).`
- `Charger (X) hizo un InstaKill a Coach (Impacto, 103 Altura).`
- `Charger (X) hizo un InstaKill a Ellis (Caida, 90 Altura), asistido por Smoker (Y).`

`ledge_hang` ya no forma parte de `ChargerInstaKill`; hoy vive como skill separada
en `ChargerLedgeHang`.

### Flow

```mermaid
flowchart TD
    A[Charge carry or impact starts] --> B[Bind victim to Charger flow]
    B --> C[Track fall, ledge, incap and map damage]
    C --> D[player_death on victim]
    D --> E{Still attributable to Charger}
    E -->|no| F[Stop]
    E -->|yes| G{Environmental / fatal resolution confirmed}
    G -->|no| F
    G -->|yes| H[Emit ChargerInstaKill]
```

### Round End Policy

Los timers diferidos de `Charger` usan política de `hard stop`.

Si la ronda deja de estar `live` antes de que resuelvan:

- no se emite `ChargerKill`;
- no se emite `ChargerLevel`;
- no se emite `ChargerDeathSetup`;
- no se imprime `ChargerClawSummary`.

## ChargerLedgeHang

### Sources

- `player_ledge_grab` identifica a la víctima y, cuando existe, a su causante. Es la única señal que publica esta habilidad.
- `L4D_OnLedgeGrabbed_Post`
- `L4D_OnIncapacitated_Post`
- `player_incapacitated_start`

### State

Comparte el tracking de victima de `ChargerInstaKill` y ademas usa:

- `g_DetectChargeVictim[victim].setupEventId`

### Emit

Se emite `ChargerLedgeHang` cuando el `Charger` deja a un survivor:

- colgando del borde

sin mezclar ese resultado con una muerte ni con un `InstaKill`.

### Properties

- `zombie_class`
- `was_carried`
- `ledge_hang`

## ChargerDeathSetup

### Sources

- `L4D2_OnStartCarryingVictim_Post` o `charger_impact` vinculan a la víctima con la carga.
- `L4D_OnIncapacitated_Post` y `player_incapacitated_start` registran la incapacidad.
- `L4D2_OnSlammedSurvivor_Post` y `L4D2_OnPummelVictim_Post` aportan el slam o pummel.
- `L4D_OnLedgeGrabbed_Post` identifica la cornisa. `player_death` permite resolver una instakill.

### State

Comparte el tracking de víctima de `ChargerInstaKill` y además usa:

- `g_DetectChargeVictim[victim].setupEventId`

### Emit

Cuando coinciden una incapacitación atribuible al Charger, un slam o pummel
y el descenso mínimo configurado, Skills publica `ChargerDeathSetup`. La
incapacitación puede ocurrir mientras el Charger corre con el superviviente
agarrado y ambos siguen cayendo. El slam puede aplicar daño antes de devolver
el control al plugin. [Implementación del slam en el motor de referencia](https://github.com/3kh0/left-4-dead-2/blob/8def7b6f1a3c237c2d22f905ab73b24dc34b4b47/game/server/terror/terrorplayer.cpp#L8724-L8753)

El forward se entrega de inmediato. Para el chat, Skills guarda el ID del
aviso hasta que vence la ventana de atribución de muerte, 12 segundos desde
el inicio del seguimiento de esa víctima. Si un `player_death` califica como
`ChargerInstaKill` de la misma carga, se cancela ese aviso y se anuncia la
instakill. Si la víctima queda incapacitada, se anuncia la incapacidad una
sola vez al vencer la ventana. La regla cubre tanto al superviviente
transportado como al desplazado por un impacto lateral.

Se respetan el veto `Plugin_Handled`, la máscara de anuncios y el cierre de
ronda. El aviso diferido pertenece al evento, al userid y a la vida de la
víctima. [Pruebas con SourceTV](../validation/README.md#avisos-de-caída-del-charger)

### Properties

- `zombie_class`
- `was_carried`
- `incapped`

### Internal Terms

Para `ChargerDeathSetup`:

- `incapped`
  - debe entenderse como survivor incapacitado sin muerte confirmada del flujo

### Flow

```mermaid
flowchart TD
    A[Charge flow active on survivor] --> B[Slam or pummel resolves charge]
    B --> C{Victim incapped and not ledge}
    C -->|no| D[Stop]
    C -->|yes| E[Publicar ChargerDeathSetup una vez]
    E --> F{InstaKill de la misma carga}
    F -->|Sí| G[Cancelar aviso de incapacidad y anunciar InstaKill]
    F -->|Sin InstaKill al vencer la ventana| H[Anunciar incapacidad si sigue vigente]
```

## ChargerClawSummary

`ChargerClawSummary` no es una skill competitiva. Es un announce post-mortem que
resume cuántos golpes básicos válidos conectó un `Charger` durante su vida.

### Sources

- `player_hurt`

El flujo se apoya en `player_hurt` porque el juego reporta los claws básicos del
`Charger` con:

- `weapon = charger_claw`
- `weaponId = WEPID_CHARGER_CLAW`

### Emit

Se imprime solo después de la muerte del `Charger`, y siempre después del print
de muerte principal (`ChargerKill` o `ChargerLevel`).

Se anuncia cuando:

- el `Charger` acumuló al menos `l4d2_player_skills_charger_claw_hits`
  golpes válidos;
- el round llegó al cierre normal de vida del `Charger`.

### Qué cuenta

Cuenta solo golpes básicos válidos del `Charger` sobre survivors válidos.

### Qué no cuenta

No cuenta hits si:

- el `Charger` sigue en `charge`;
- el `Charger` ya está en flujo de `pin` propio;
- la víctima está incapacitada;
- la víctima está colgando;
- la víctima está pineada por otro infectado;
- el daño no corresponde al claw básico (`charger_claw` o equivalente melee
  permitido por el filtro).

### Output

El announce resume:

- total de golpes válidos;
- breakdown por survivor;
- stat por survivor en formato `(dmg/hit)`.

Ejemplo:

- `Charger (Jugador B) conecto 8 golpes: Francis (50/5), Louis (30/3).`

## SpecialPinClear with Charger

### Sources

- `L4D2_OnStartCarryingVictim_Post`
- `L4D2_OnPummelVictim_Post`
- `charger_carry_end`
- `player_shoved`
- `player_death`

### State

- `g_iDetectPinnedVictim`
- `g_iDetectPinnerByVictim`
- `g_iDetectPinnedClass`
- `g_fDetectSpecialClearTimeA`
- `g_fDetectSpecialClearTimeB`

Validación adicional actual:

- `L4D2_GetSurvivorVictim`
- `L4D2_IsInQueuedPummel`
- `L4D2_GetQueuedPummelVictim`

### Emit

Se emite `SpecialPinClear` cuando un teammate:

- shovea o mata al `Charger`,
- el `Charger` seguía pinneando de forma válida,
- y el survivor salvado no es el mismo `clearer`.

### Properties

- `zombie_class`
- `time_a`
- `time_b`
- `with_shove`
- `pinvictim_*`

### Flow

```mermaid
flowchart TD
    A[Charger pins survivor] --> B[Track pinner, victim and pin times]
    B --> C[Teammate shoves or kills Charger]
    C --> D{Pin still valid}
    D -->|no| E[Clear stale state]
    D -->|yes| F[Emit SpecialPinClear]
```
