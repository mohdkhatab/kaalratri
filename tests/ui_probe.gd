extends SceneTree
## QA probe: verify settings-note layout inside the ScrollContainer.

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var sp: Control = load("res://scripts/ui/settings_panel.gd").new()
	root.add_child(sp)
	for i in 5:
		await process_frame
	_walk(sp, 0)
	quit()


func _walk(n: Node, d: int) -> void:
	if n is Label:
		var l := n as Label
		if l.text.length() > 40:
			print("[LBL] lines=%d rect=%s min=%s text=%s" % [l.get_line_count(), str(l.get_global_rect()), str(l.get_combined_minimum_size()), l.text.substr(0, 48)])
	elif n is RichTextLabel:
		var r := n as RichTextLabel
		if r.text.length() > 40:
			print("[RTL] lines=%d rect=%s min=%s text=%s" % [r.get_line_count(), str(r.get_global_rect()), str(r.get_combined_minimum_size()), r.text.substr(0, 48)])
	elif n is ScrollContainer:
		var s := n as ScrollContainer
		print("[SCROLL] rect=%s content=%s hscroll=%d vscroll=%d" % [str(s.get_global_rect()), str(s.get_child(0).size), s.horizontal_scroll_mode, s.vertical_scroll_mode])
	for c in n.get_children():
		_walk(c, d + 1)
