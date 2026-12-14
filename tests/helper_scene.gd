extends RefCounted

# Give Godot's audio thread time to release the music and any active effects
# after the last scene leaves the tree, before the test exits the engine.
static func close(app: GameUI) -> void:
	var tree := app.get_tree()
	app.music.stop()
	app.effects.stop_all()
	# Stop playback while the players are still in the tree.
	await tree.process_frame
	app.queue_free()
	await tree.process_frame
	await tree.create_timer(0.32, true, false, true).timeout
