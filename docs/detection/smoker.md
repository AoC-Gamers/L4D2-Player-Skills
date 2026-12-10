# Smoker Flows

Este documento resume los flujos actuales de skills relacionadas con `Smoker`.

## Skills

- `SmokerTongueCut`
- `SmokerSelfClear`
- `SpecialPinClear` en el contexto de `Smoker`

## SmokerTongueCut

### Sources

- `L4D_OnGrabWithTongue_Post`
- `tongue_pull_stopped`
- `choke_start`

### State

- `g_DetectSmoker[smoker]` guarda la víctima, si llegó al Smoker y el empujón observado.
- `g_DetectPinRegistry.smokerOwnerByVictim` relaciona a la víctima con su Smoker.
- `pendingRelease`, `pendingVictimUserid` y `pendingReleaseTimer` identifican la liberación en espera.

Validación adicional:

- `L4D_HasReachedSmoker`

### Emit

Se emite `SmokerTongueCut` cuando:

- el `Smoker` intentó agarrar al survivor,
- el propio survivor corta o rompe la tongue,
- y el pull todavía no había llegado al `Smoker`.

### Properties

En `tongue_pull_stopped`, `smoker` identifica al dueño de la lengua y
`release_type` distingue un empujón al Smoker (1), un empujón a la víctima
(2), daño al Smoker (3) y daño a la lengua (4). Un valor 0 deja la causa
indeterminada. Si sobreviene la muerte del Smoker durante los 0,3 segundos
de confirmación, la liberación por la propia víctima puede resolverse como
`SmokerSelfClear`. El daño al cuerpo por sí solo queda fuera de `SmokerTongueCut`.
[Tipos de liberación](https://github.com/3kh0/left-4-dead-2/blob/8def7b6f1a3c237c2d22f905ab73b24dc34b4b47/game/shared/terror/terrorshared.h#L66-L75) · [Liberación por daño](https://github.com/3kh0/left-4-dead-2/blob/8def7b6f1a3c237c2d22f905ab73b24dc34b4b47/game/server/terror/abilities/tongueserver.cpp#L530-L625)

El recurso instalado declara `damage_type` en `tongue_pull_stopped`. El
detector lo usa para distinguir disparo, corte y motosierra. En
`choke_stopped` solo se conoce la categoría de liberación y los empujones se
exportan con `with_shove`.

### Flow

```mermaid
flowchart TD
    A[L4D_OnGrabWithTongue_Post] --> B[Track smoker victim]
    B --> C[tongue_pull_stopped]
    C --> D{Stopper is victim}
    D -->|no| E[Stop]
    D -->|yes| F{Shove}
    F -->|yes| H[SmokerSelfClear]
    F -->|no| G{Reached Smoker}
    G -->|yes| E
    G -->|no| R{Release type}
    R -->|tongue hurt or unknown| I[Wait 0.3 seconds]
    R -->|Smoker hurt| J[Wait for Smoker death]
    I -->|victim kills Smoker| H
    J -->|victim kills Smoker| H
    I -->|timer expires| K[SmokerTongueCut]
    J -->|timer expires| E
```

## SmokerSelfClear

### Sources

- `L4D_OnGrabWithTongue_Post`
- `choke_start`
- `tongue_pull_stopped`
- `player_shoved`
- `player_death`

### State

- `g_DetectSmoker[smoker]` guarda la víctima y el estado del agarre o de la liberación pendiente.
- `g_DetectPinRegistry.smokerOwnerByVictim` relaciona a la víctima con su Smoker.

Validación adicional:

- `L4D_HasReachedSmoker`

### Emit

Se emite `SmokerSelfClear` cuando la propia víctima mata al Smoker durante
el agarre o durante la ventana de confirmación posterior a la liberación.
También se emite cuando `tongue_pull_stopped` identifica un empujón de la
propia víctima.

### Properties

- `with_shove`
- `headshot` en la ruta kill

### Flow

```mermaid
flowchart TD
    A[Smoker grabs survivor] --> B[Track victim]
    B --> C[Victim kills Smoker during grab or confirmation]
    B --> D[Victim breaks pull by shoving]
    C --> E[Emit SmokerSelfClear]
    D --> E
```

Naming visual actual:

- kill normal:
  - `SelfClear`
- kill por disparo en cabeza:
  - `SelfClear Headshot`
- liberación por shove:
  - `SelfClear-Shove`

Regla:

- `Headshot` se trata como propiedad de ejecución;
- `Shove` se trata como variante mecánica visible;
- ambas siguen viviendo bajo el mismo evento base `SmokerSelfClear`.

## SpecialPinClear with Smoker

### Sources

- `L4D_OnGrabWithTongue_Post`
- `choke_start`
- `tongue_pull_stopped`
- `player_shoved`
- `player_death`

### State

- `g_iDetectPinnedVictim`
- `g_iDetectPinnerByVictim`
- `g_iDetectPinnedClass`
- `g_fDetectSpecialClearTimeA`
- `g_fDetectSpecialClearTimeB`

Validación adicional:

- `L4D2_GetSurvivorVictim`
- `L4D2_GetSpecialInfectedDominatingMe`

### Emit

Se emite `SpecialPinClear` en contexto `Smoker` cuando:

- un teammate mata o shovea al `Smoker`,
- el pinned survivor salvado no es el mismo `clearer`,
- y el pin sigue siendo consistente al momento del clear.

### Properties

- `zombie_class`
- `time_a`
- `time_b`
- `with_shove`
- `pinvictim_*`

### Flow

```mermaid
flowchart TD
    A[Smoker grabs survivor] --> B[Track pin state]
    B --> C[Teammate kills or shoves Smoker]
    C --> D{Pin still valid}
    D -->|no| E[Clear stale state]
    D -->|yes| F[Emit SpecialPinClear]
```
