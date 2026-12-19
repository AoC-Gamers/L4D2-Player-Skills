# Avisos de terceros

El código y los aportes originales de lechuga, incluidos sus `.sp` e `.inc` propios, se distribuyen bajo `GPL-3.0-only`. El texto completo está en [LICENSE](LICENSE). Las siguientes atribuciones y condiciones corresponden al material incorporado o utilizado al compilar. Las rutas de los includes son relativas a `addons/sourcemod/scripting/include/`.

- El umbral de vida del Hunter al saltar sigue el criterio de [1v1 SkeetStats de Tabun](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/1v1_skeetstats.sp) en la revisión `85139a24` de SirPlease.
- `colors.inc` conserva el crédito de Colored Chat Functions para exvel, Popoklopsi, Powerlord y Bara. La licencia de la copia usada en este proyecto queda pendiente de verificar.
- `left4dhooks*.inc` conserva los créditos de Left 4 DHooks Direct y sus predecesores. Las cabeceras indican qué archivos usan GPL v3 o posterior y cuáles declaran GPL v3 con excepción de enlace.
- `l4d2util*.inc` son copias de la familia L4D2Util. Conservan los créditos presentes, incluido A1m en `l4d2util_stocks.inc`. Quedan por verificar los términos de las variantes incluidas aquí. [L4D2Util](https://github.com/ConfoglTeam/l4d2util)
- `l4d_tank_control_eq.inc` es una interfaz del proveedor de control de Tank. Los términos de esa copia se tratan en su proyecto de origen.
- `console_table.inc` es un include compartido que también se usa en Custom-Fakelag. La cabecera menciona el uso previsto en el panel de balance.

## Aviso del SDK de SourceMod

```text
SOURCEMOD LICENSE INFORMATION
VERSION: 2019-9-30
-----------------------------

SourceMod is licensed under the GNU General Public License, version 3.  

As a special exception, AlliedModders LLC gives you permission to link the code
of this program (as well as its derivative works) to "Half-Life 2," the "Source 
Engine" and any Game MODs that run on software by the Valve Corporation.
You must obey the GNU General Public License in all respects for all other code used.
Additionally, AlliedModders LLC grants this exception to all derivative works.

As an additional special exception to the GNU General Public License 3.0, 
AlliedModders LLC permits dual-licensing of DERIVATIVE WORKS ONLY (that is, 
SourcePawn/SourceMod Plugins and SourceMod Extensions, or any software built 
from the SourceMod SDK or header files) under the GNU General Public License 
version 2 "or any higher version."  As such, you may choose for your derivative 
work(s) to be compatible with the GNU General Public License version 2 as long 
as it is also compatible with the GNU General Public License version 3, via the 
"or any higher version" clause.  This is intended for compatibility with other
software.

As a final exception to the above, any derivative works created prior to this 
date (July 31, 2007) may be exclusively licensed under the GNU General Public 
License version 2 (without an "or any higher version" clause) if and only if 
the work was already GNU General Public License 2.0 exclusive.  This clause is 
provided for backwards compatibility only.

A copy of the GNU General Public License 2.0 is available in GPLv2.txt.
A copy of the GNU General Public License 3.0 is available in GPLv3.txt.

SourcePawn is Copyright (C) 2006-2008 AlliedModders LLC.  All rights reserved.
SourceMod is Copyright (C) 2006-2008 AlliedModders LLC.  All rights reserved.
Pawn and SMALL are Copyright (C) 1997-2008 ITB CompuPhase.
Source is Copyright (C) Valve Corporation.
All trademarks are property of their respective owners in the US and other countries.
```

## Avisos reproducidos de los includes

### `left4dhooks.inc`

```text
/**
 * vim  set ts=4
 * =============================================================================
 *
 * Left 4 Downtown 2 SourceMod Extension
 * Copyright (C) 2010 Michael "ProdigySim" Busby
 *
 * Left 4 Downtown SourceMod Extension
 * Copyright (C) 2009 Igor "Downtown1" Smirnov
 *
 * Left 4 Downtown 2 Extension updates
 * Copyright (C) 2012-2015 "Visor"
 *
 * Left 4 Downtown 2 Extension updates
 * Copyright (C) 2015 "Attano"
 *
 * Left 4 Downtown 2 Extension updates
 * Copyright (C) 2017 "Accelerator74"
 *
 * Left 4 DHooks Direct SourceMod plugin
 * Copyright (C) 2026 "SilverShot" / "Silvers"
 *
 * =============================================================================
 *
 * This program is free software; you can redistribute it and/or modify it under
 * the terms of the GNU General Public License, version 3.0, as published by the
 * Free Software Foundation.
 *
 * This program is distributed in the hope that it will be useful, but WITHOUT
 * ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
 * FOR A PARTICULAR PURPOSE.  See the GNU General Public License for more
 * details.
 *
 * You should have received a copy of the GNU General Public License along with
 * this program.  If not, see <http //www.gnu.org/licenses/>.
 *
 * As a special exception, AlliedModders LLC gives you permission to link the
 * code of this program (as well as its derivative works) to "Half-Life 2," the
 * "Source Engine," the "SourcePawn JIT," and any Game MODs that run on software
 * by the Valve Corporation.  You must obey the GNU General Public License in
 * all respects for all other code used.  Additionally, AlliedModders LLC grants
 * this exception to all derivative works.  AlliedModders LLC defines further
 * exceptions, found in LICENSE.txt (as of this writing, version JULY-31-2007),
 * or <http //www.sourcemod.net/license.php>.
 *
 * Version  $Id$
 */
```

### `left4dhooks_anim.inc`

```text
/*
*	Left 4 DHooks Direct
*	Copyright (C) 2026 Silvers
*
*	This program is free software: you can redistribute it and/or modify
*	it under the terms of the GNU General Public License as published by
*	the Free Software Foundation, either version 3 of the License, or
*	(at your option) any later version.
*
*	This program is distributed in the hope that it will be useful,
*	but WITHOUT ANY WARRANTY; without even the implied warranty of
*	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
*	GNU General Public License for more details.
*
*	You should have received a copy of the GNU General Public License
*	along with this program.  If not, see <https://www.gnu.org/licenses/>.
*/
```

### `left4dhooks_lux_library.inc`

```text
/**
* Copyright (C) 2026 LuxLuma
*
* This program is free software: you can redistribute it and/or modify
* it under the terms of the GNU General Public License as published by
* the Free Software Foundation, either version 3 of the License, or
* (at your option) any later version.
*
* This program is distributed in the hope that it will be useful,
* but WITHOUT ANY WARRANTY; without even the implied warranty of
* MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
* GNU General Public License for more details.
*
* You should have received a copy of the GNU General Public License
* along with this program.  If not, see <https://www.gnu.org/licenses/>.
**/
```

### `left4dhooks_silver.inc`

```text
/*
*	Left 4 DHooks Direct - Stock Functions
*	Copyright (C) 2026 Silvers
*
*	This program is free software: you can redistribute it and/or modify
*	it under the terms of the GNU General Public License as published by
*	the Free Software Foundation, either version 3 of the License, or
*	(at your option) any later version.
*
*	This program is distributed in the hope that it will be useful,
*	but WITHOUT ANY WARRANTY; without even the implied warranty of
*	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
*	GNU General Public License for more details.
*
*	You should have received a copy of the GNU General Public License
*	along with this program.  If not, see <https://www.gnu.org/licenses/>.
*/
```

### `left4dhooks_stocks.inc`

```text
/**
 * =============================================================================
 * Left 4 Dead Stocks Library (C)2011-2012 Buster "Mr. Zero" Nielsen
 * Syntax Update and merge into "Left 4 DHooks Direct" (C) 2026 "SilverShot"
 * =============================================================================
 *
 * This program is free software; you can redistribute it and/or modify it
 * under the terms of the GNU General Public License, version 3.0, as
 * published by the Free Software Foundation.
 *
 * This program is distributed in the hope that it will be useful, but WITHOUT
 * ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
 * FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License for
 * more details.
 *
 * You should have received a copy of the GNU General Public License along
 * with this program.  If not, see <http://www.gnu.org/licenses/>.
 *
 * As a special exception, AlliedModders LLC gives you permission to link the
 * code of this program (as well as its derivative works) to "Half-Life 2,"
 * the "Source Engine," the "SourcePawn JIT," and any Game MODs that run on
 * software by the Valve Corporation.  You must obey the GNU General Public
 * License in all respects for all other code used.  Additionally,
 * AlliedModders LLC grants this exception to all derivative works.
 * AlliedModders LLC defines further exceptions, found in LICENSE.txt
 * (as of this writing, version JULY-31-2007), or
 * <http://www.sourcemod.net/license.php>.
 */
```
