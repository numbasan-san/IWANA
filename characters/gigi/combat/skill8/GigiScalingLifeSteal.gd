
class_name GigiScalingLifeSteal extends LifeSteal

@export_range(0.0, 1.0, 0.01)
var min_lifesteal: float = 0.10

@export_range(0.0, 1.0, 0.01)
var max_lifesteal: float = 0.30


func on_character_hit(who: Character, effect: Effect):
	if not effect is DamageEffect:
		return

	var damage_effect = effect as DamageEffect

	# Solo los ataques de Gigi.
	if damage_effect.caster != target:
		return

	if who == target:
		return

	# Permitir daño físico y de fuego.
	if damage_effect.type != DamageEffect.DamageType.PHYSICAL \
	and damage_effect.type != DamageEffect.DamageType.FIRE:
		return

	var stats = target.combat_handler.stats

	var hp_ratio = clampf(
		float(stats.health) / maxf(float(stats.max_health), 1.0),
		0.0,
		1.0
	)

	# Solo funciona por encima de la mitad de vida.
	if hp_ratio <= 0.5:
		return

	var factor = clampf(
		(hp_ratio - 0.5) / 0.5,
		0.0,
		1.0
	)

	var lifesteal = lerpf(
		min_lifesteal,
		max_lifesteal,
		factor
	)

	var healing = maxf(damage_effect.value, 0.0) * lifesteal

	if healing <= 0.0:
		return

	# Preparar las curaciones de ChainedEffect.
	for heal_effect in character_hit_effects:
		heal_effect.value = healing
		heal_effect.caster = target
		heal_effect.target = target
		heal_effect.skill = skill

	# ChainedEffect ejecutará los efectos asociados.
	hit = not character_hit_effects.is_empty()
