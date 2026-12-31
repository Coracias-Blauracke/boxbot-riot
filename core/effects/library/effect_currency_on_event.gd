class_name EffectCurrencyOnEvent
extends EffectOnEvent

## GENERIC: when something happens, gain scrap - an amount, a share of what is
## held (interest), or both.

@export_group("Reward")
@export var amount: int = 1
@export_range(0.0, 1.0) var share_of_balance: float = 0.0

## The most one payment of interest can be, per copy. 0 is no limit.
@export var interest_cap: int = 0

func _reward(host: EntityModel, inst: EffectInstance, _event: EventPayload) -> void:
	var interest := floori(float(host.get_currency()) * share_of_balance * inst.stacks)
	if interest_cap > 0:
		interest = mini(interest, interest_cap * inst.stacks)
	host.add_currency(amount * inst.stacks + maxi(0, interest))

func describe(inst: EffectInstance) -> String:
	var parts: Array[String] = []
	if amount != 0:
		parts.append("%+d scrap" % (amount * inst.stacks))
	if share_of_balance > 0.0:
		var text := "%s%% interest on scrap held" % number_text(share_of_balance * 100.0 * inst.stacks)
		if interest_cap > 0:
			# The purse adds its bonus to whatever is paid in, so more than this may come.
			text += " (max %d before %s)" % [interest_cap * inst.stacks, tr("STAT_CURRENCY_GAIN")]
		parts.append(text)
	return _when(inst) + " and ".join(parts)
