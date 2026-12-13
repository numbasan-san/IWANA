
class_name BurnReleaseEffect extends DamageEffect

# Damege bonus
@export_range(0.0, 200.0, 1.0)
var bonus_per_burn: float = 25.0

# bonus by health
@export_range(0.0, 300.0, 1.0)
var missing_health_bonus: float = 100.0

@export var max_health_property: StringName = &"max_health"


func on_apply(target: Character):
	# Gigi stats
	var caster_handler = caster.combat_handler
	var caster_stats = caster_handler.stats

	var max_hp: float = 0.0

	for property in caster_stats.get_property_list():
		if StringName(property["name"]) == max_health_property:
			max_hp = float(caster_stats.get(max_health_property))
			break

	var missing_health_ratio: float = 0.0

	if max_hp > 0.0:
		missing_health_ratio = clampf(
			(max_hp - float(caster_stats.health)) / max_hp,
			0.0,
			1.0
		)
	else:
		push_warning("No se encontró la propiedad de vida máxima")

	# Burnts deleted
	var burns_removed: int = 0

	for eff in caster_handler.lasting_effects.duplicate():
		if eff is Burnt:
			caster_handler.remove_lasting_effect(eff)
			burns_removed += 1

	var burn_bonus = burns_removed * bonus_per_burn / 100.0

	var health_bonus = (
		missing_health_ratio * missing_health_bonus / 100.0
	)

	# Damage aument
	var multiplier = 1.0 + burn_bonus + health_bonus
	value *= multiplier

	super.on_apply(target)
