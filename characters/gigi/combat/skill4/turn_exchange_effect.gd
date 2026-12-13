
class_name TurnExchangeEffect extends LastingEffect

var combat: CombatScreenControl


func process_effect(
		allies: Array[Character],
		enemies: Array[Character],
		handler: TurnHandler,
		parent_target: Character = null
) -> Array[Effect]:

	var copies: Array[Effect] = await super.process_effect(
		allies, enemies, handler, parent_target
	)

	if skill.status != skill.Status.NEW:
		return []

	if copies.size() != 1:
		skill.status = skill.Status.ERROR
		return []

	for eff in copies:
		var exchange = eff as TurnExchangeEffect

		if exchange == null:
			skill.status = skill.Status.ERROR
			return []

		exchange.combat = handler.combat

		if exchange.target == caster or not allies.has(exchange.target):
			push_warning("Debes seleccionar otro aliado.")
			skill.status = skill.Status.ERROR
			return []

		if exchange.target.combat_handler.stats.unconscious:
			skill.status = skill.Status.ERROR
			return []

	return copies


func on_cast(_caster: Character):
	if combat == null:
		is_nullified = true
		return

	var queue = combat.actor_queue

	queue.erase(target)
	queue.push_front(target)
	queue.erase(caster)
	queue.push_back(caster)

	skill.enabled = false
	
	print("Nuevo orden de turnos:")

	for character in combat.actor_queue:
		print(" - ", character.name)

	is_nullified = true
