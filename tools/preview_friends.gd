extends SceneTree

# Render the real character nodes with the same proportions as ClubField.
# Run with Godot --path . --script res://tools/preview_friends.gd
const N := preload("res://scripts/systems/neighborhood.gd")
const POSES := [["idle","stand","Stanie"],["sit_idle","sit","Siad"],["give_paw","paw","Łapka"],["play_bow","bow","Ukłon"]]
const DIM := Vector2i(1260,906)
const INK := Color("244937")
const SCALE := 190.0

func _initialize() -> void:
	call_deferred("_render")

func _render() -> void:
	var surface := SubViewport.new()
	surface.size = DIM
	surface.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(surface)
	var canvas := Node2D.new()
	surface.add_child(canvas)
	canvas.draw.connect(func():
		canvas.draw_rect(Rect2(Vector2.ZERO,DIM),Color("fff9ed"))
		var font := ThemeDB.fallback_font
		for i in 5:
			var x := 204+230*i
			var name: String = "Gloria" if i==0 else N.NAMES[N.DOGS[i-1]]
			canvas.draw_string(font,Vector2(x-108,48),name,HORIZONTAL_ALIGNMENT_CENTER,216,28,INK)
		for j in 4:
			var y := 72+202*j
			canvas.draw_string(font,Vector2(12,y+112),POSES[j][2],HORIZONTAL_ALIGNMENT_CENTER,96,23,INK)
			for i in 5:
				var x := 204+230*i
				var bounds := Rect2(x-98,y,210,194)
				canvas.draw_rect(bounds,Color("d9e8d0") if i==0 else Color("f5ead2"))
				canvas.draw_line(Vector2(x-90,y+182),Vector2(x+104,y+182),Color("baae93"),1))
	for j in 4:
		for i in 5:
			var feet := Vector2(206+230*i,254+202*j)
			if i==0:
				var pup := PetAnimator.new()
				surface.add_child(pup)
				pup.set_skin(load("res://data/skins/puppy_pixel.tres"))
				pup.set_process(false)
				var clip: String = POSES[j][0]
				pup._start(clip)
				pup.sprite.pause()
				pup.sprite.frame = 0 if j==0 else int(pup.skin.frames.get_frame_count(clip)/2.0)
				pup.position = feet
				pup.scale = Vector2.ONE*SCALE/pup.skin.display_height*1.12
			else:
				var npc := FenceVisitorView.new()
				surface.add_child(npc)
				npc.present(N.DOGS[i-1])
				npc.posture = POSES[j][1]
				npc.set_process(false)
				npc.elapsed = 0.65
				npc.position = feet
				npc.scale = Vector2(-1,1)*SCALE/42.0
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	var status := surface.get_texture().get_image().save_png("res://docs/images/yu84-postacie.png")
	surface.queue_free()
	await process_frame
	quit(0 if status==OK else 1)
