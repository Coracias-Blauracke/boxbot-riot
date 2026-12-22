class_name WaveEvent
extends EventPayload

var wave_number: int = 0

## Set by effects in the pipeline - e.g. "10% chance per wave to spawn a boss".
var spawn_boss: bool = false

## How much bigger this wave is than authored. An effect multiplies it in
## CALCULATE_WAVE; the budget AND the arrivals follow, so a bigger wave is a
## busier one rather than the same arrivals in larger lumps.
var size_multiplier: float = 1.0

## False at the start of a wave, true at its end - the two share this payload.
var ended: bool = false
