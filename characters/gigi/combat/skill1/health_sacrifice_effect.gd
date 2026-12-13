class_name HealthSacrificeEffect extends Effect

@export_range(0.0, 100.0, 1.0)
var health_percentage: float = 10.0

func on_apply(target: Character):
	var stats = target.combat_handler.stats

	var cost = ceil(stats.health * health_percentage / 100.0)

	# Don't kill herself
	cost = minf(cost, maxf(stats.health - 1.0, 0.0))

	value = cost
	stats.health -= cost
