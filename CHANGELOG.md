# Changelog

## Unreleased

### Añadido

- Player Skills 1.2.0 expone `PlayerSkills_GetSiLifeDamage(infected, survivor)` para consultar el daño por vida del infectado sin afectar las asistencias.
- Player Skills 1.1.0 clasifica las bajas de Hunter durante el salto y publica `properties/hunter_pounce_kill` en el evento `HunterSkeet` o `HunterKill` que registra la baja. Mantiene los criterios competitivos y los anuncios actuales.

- El código propio de lechuga se ofrece bajo GPL-3.0-only. El ZIP incluye el texto de la licencia y los avisos de terceros.

### Desarrollo

- El observador y su paquete de diagnóstico reciben el catálogo de eventos externo mediante `--catalog`. Las pruebas locales ya no dependen de una copia en el repositorio.

- En Linux local, `make deps-smx` reutiliza una caché compartida de paquetes de SourceMod.

- El ZIP instalable se valida mediante Make y excluye los diagnósticos y los manifiestos del build.
