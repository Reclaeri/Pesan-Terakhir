extends RefCounted
## Layar penuh: satu tempat untuk tombol di Menu Utama dan saklar di Pengaturan.
## Dipakai lewat: const DisplayHelper = preload("res://scripts/managers/display_helper.gd")


static func is_full() -> bool:
	if OS.has_feature("web"):
		return bool(JavaScriptBridge.eval("!!(window.ptFull && window.ptFull.isFull())", true))
	var m: int = DisplayServer.window_get_mode()
	return m == DisplayServer.WINDOW_MODE_FULLSCREEN or m == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


static func toggle(tree: SceneTree) -> void:
	set_full(not is_full(), tree)


static func set_full(on: bool, tree: SceneTree = null) -> void:
	if OS.has_feature("web"):
		# Browser: ditangani window.ptFull di web/head_include.html.
		JavaScriptBridge.eval("window.ptFull && window.ptFull.set(%s)" % ("true" if on else "false"), true)
		return
	if on:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		# Sebagian laptop mengabaikan mode biasa (mis. jendela sedang maximize): coba mode eksklusif.
		if tree != null:
			await tree.process_frame
			await tree.process_frame
			if not is_full():
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	else:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
