class_name AchievementToast
extends CanvasLayer
## Aviso de conquista que desce do topo, um por vez (AchievementToast.tsx).

var _queue: Array[Array] = []
var _busy := false
## Funções do menu: título, descrição, raridade (rótulo e cor) da conquista.
var describe: Callable


func _ready() -> void:
	layer = 90
	var profile := get_node_or_null("/root/ProfileData")
	if profile != null:
		profile.connect("achievement_unlocked", _on_unlocked)


func _on_unlocked(id: String, reward: int) -> void:
	_queue.append([id, reward])
	_next.call_deferred()


func _next() -> void:
	if _busy or _queue.is_empty() or not describe.is_valid():
		return
	_busy = true
	var entry: Array = _queue.pop_front()
	var info: Dictionary = describe.call(entry[0])
	var color: Color = info.get("color", Ui.GOLD)
	var holder := CenterContainer.new()
	holder.anchor_right = 1.0
	holder.offset_bottom = 90.0
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	var card := Ui.panel(holder, Ui.box(Color(14.0 / 255.0, 10.0 / 255.0, 4.0 / 255.0, 0.96), color, 3, 12, 10.0, 8.0))
	card.custom_minimum_size = Vector2(420, 0)
	var line := Ui.row(card, 10)
	var frame := Ui.panel(line, Ui.box(Color(1, 1, 1, 0.08), color, 3, 10, 8.0, 8.0))
	Ui.image(frame, "res://assets/achievements/%s.png" % entry[0], Vector2(32, 32))
	var middle := Ui.column(line, 0)
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Ui.text(middle, "%s · %s" % [info.get("head", ""), info.get("rarity", "")], 10, color, 900)
	Ui.text(middle, str(info.get("title", "")), 15, Color.WHITE, 900).clip_text = true
	Ui.paragraph(middle, str(info.get("description", "")), 11, Color("d8cba4"), 600)
	Ui.text(line, "+%d" % int(entry[1]), 13, Color("8be9ff"), 900)
	Ui.image(line, "res://assets/icons/gem.png", Vector2(20, 20))
	holder.position.y = -120.0
	var tween := holder.create_tween()
	tween.tween_property(holder, "position:y", 8.0, 0.35)
	tween.tween_interval(3.2)
	tween.tween_property(holder, "position:y", -120.0, 0.3)
	tween.tween_callback(func() -> void:
		holder.queue_free()
		_busy = false
		_next())
