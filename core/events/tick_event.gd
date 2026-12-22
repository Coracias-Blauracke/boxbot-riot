class_name TickEvent
extends EventPayload

## Payload for ON_TICK, the one hook that fires on a schedule.
##
## Carries the census rather than making effects reach for a global, so an
## effect asking "how many enemies are burning" gets the answer through its
## argument like everything else here does.

var delta: float = 0.0
## The weapon whose own clock this is, when it is a weapon's and not a body's.
var weapon: EntityModel = null
var census: WorldCensus = null

## False while the shop is open. An effect that waits for seconds to pass must
## not count the ones spent reading a menu.
var in_combat: bool = true
