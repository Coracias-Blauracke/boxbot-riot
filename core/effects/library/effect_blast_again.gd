class_name EffectBlastAgain
extends DynamicEffect

## A weapon's explosion goes off once more on the same spot, a moment later and
## weaker. The second one is lit like any other fuse, so the view draws the
## warning and burns it down. It starts no third, and a puddle is left alone:
## that one repeats itself already.

@export var delay: float = 0.5
@export_range(0.0, 1.0) var share: float = 0.5

func get_hooks() -> Array:
	return [Hooks.Hook.ON_BLAST]

func execute(host: Variant, inst: EffectInstance, event: EventPayload) -> void:
	var first := event as BlastEvent
	var holder := host as EntityModel
	if first == null or holder == null or first.weapon == null or first.echoed or first.blast.linger_time > 0.0:
		return
	var fuse := BlastFuse.new(holder, first.blast, first.centre, first.weapon as WeaponModel, null,
		first.power * share * inst.stacks, first.aim)
	fuse.duration = delay
	fuse.echoed = true
	holder.fuse_lit.emit(fuse)

func describe(inst: EffectInstance) -> String:
	return "Explosions of your weapons go off again after %ss for %s%% of the damage" % [
		number_text(delay), number_text(share * 100.0 * inst.stacks)
	]
