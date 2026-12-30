class_name CounterTypes

## Counters are STATE, not stats. They live outside StatsManager because:
##  - they must be written to the save file (stats are rebuildable from items),
##  - no percent modifier may ever accidentally multiply them,
##  - they must never show up in the player-facing stat list.
##
## Same convention as StatTypes: only APPEND new values.

enum Counter {
	BULLETS_FIRED,
	MELEE_SWINGS,
	ENEMIES_KILLED,
	CRITS_LANDED,
	DAMAGE_DEALT,
	DAMAGE_TAKEN,
	STEPS_TAKEN,
	STATUS_APPLIED,
	ITEMS_BOUGHT,
	REROLLS_USED,
	WAVES_SURVIVED,
	DODGES,
	## Spendable balance - the only counter that legitimately goes DOWN.
	## Do not call crossings() on it; that helper assumes monotonic growth.
	##
	## Deliberately not named "gold": the theme may end up being crystals,
	## scrap or anything else, and a second currency alongside this one is just
	## one more entry in this enum.
	CURRENCY,
	## Lifetime total earned, never decreases. This is the one to hang
	## "every 500 earned, gain X" effects on.
	CURRENCY_EARNED,
	## Lifetime status tallies, for "every 1000 fire damage dealt" and
	## "every 100 enemies poisoned". Separate from DAMAGE_DEALT because an item
	## that rewards burning specifically must not be fed by a sword.
	BURN_DAMAGE_DEALT,
	ENEMIES_POISONED,
	## Kept apart from ITEMS_BOUGHT rather than folded into it. "For every 5
	## items bought" must not be fed by a weapon purchase: they are different
	## decisions with different costs, and one counter covering both would make
	## every such effect quietly wrong the moment weapons became buyable.
	WEAPONS_BOUGHT,
	## Kills since this wave began. ENEMIES_KILLED is the lifetime tally, and a
	## reward that builds up over a wave and starts again needs its own.
	KILLS_THIS_WAVE,
}

## When a counter resets.
## RUN    - persists for the whole run
## WAVE   - cleared at the start of every wave
## COMBAT - cleared on every entry into combat (e.g. after the shop phase)
enum Scope {
	RUN,
	WAVE,
	COMBAT,
}

const SCOPES: Dictionary = {
	Counter.BULLETS_FIRED: Scope.RUN,
	Counter.MELEE_SWINGS: Scope.RUN,
	Counter.ENEMIES_KILLED: Scope.RUN,
	Counter.CRITS_LANDED: Scope.RUN,
	Counter.DAMAGE_DEALT: Scope.RUN,
	Counter.DAMAGE_TAKEN: Scope.WAVE,
	Counter.STEPS_TAKEN: Scope.WAVE,
	Counter.STATUS_APPLIED: Scope.RUN,
	Counter.ITEMS_BOUGHT: Scope.RUN,
	Counter.REROLLS_USED: Scope.RUN,
	Counter.WAVES_SURVIVED: Scope.RUN,
	Counter.DODGES: Scope.WAVE,
	Counter.CURRENCY: Scope.RUN,
	Counter.CURRENCY_EARNED: Scope.RUN,
	Counter.KILLS_THIS_WAVE: Scope.WAVE,
}
