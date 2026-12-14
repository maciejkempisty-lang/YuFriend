class_name CareTrial
extends RefCounted

static func _root(live_path: String) -> String:
	return live_path.get_base_dir().path_join("proba-opieki")

static func copy_path(live_path: String, pet_id: String) -> String:
	return _root(live_path).path_join(pet_id.sha256_text()).path_join("pet.json")

static func marked(live_path: String) -> bool:
	return FileAccess.file_exists(_root(live_path).path_join("active"))

# Reading a marker must never create a new puppy or alter either save.
static func readable(path: String) -> Dictionary:
	var source := SaveSystem.new(path)
	var result := source._read(path)
	if result.status in ["missing", "invalid"]: result = source._read(path + ".bak")
	return result

static func selected(live_path: String) -> String:
	var marker := _root(live_path).path_join("active")
	if not FileAccess.file_exists(marker): return ""
	var key := FileAccess.get_file_as_string(marker).strip_edges()
	if key.length() != 64 or not key.is_valid_hex_number(false): return ""
	var path := _root(live_path).path_join(key).path_join("pet.json")
	var copy := readable(path)
	if copy.status != "ok" or copy.pet.pet_id.sha256_text() != key: return ""
	var original := readable(live_path)
	if original.status == "ok" and original.pet.pet_id != copy.pet.pet_id: return ""
	return path

static func enter(live_path: String) -> String:
	var source := SaveSystem.new(live_path)
	var file := live_path
	var loaded := source._read(file)
	if loaded.status in ["missing", "invalid"]:
		file = live_path + ".bak"
		loaded = source._read(file)
	if loaded.status != "ok": return "Nie udało się odczytać zapisu do próby."
	var pet: PetState = loaded.pet
	var destination := copy_path(live_path, pet.pet_id)
	if not FileAccess.file_exists(destination) and not FileAccess.file_exists(destination + ".bak"):
		var folder := ProjectSettings.globalize_path(destination.get_base_dir())
		if DirAccess.make_dir_recursive_absolute(folder) != OK: return "Nie udało się utworzyć folderu próby."
		for suffix in [".tug.cfg", ".games.cfg"]:
			if not _copy_if_present(live_path + suffix, destination + suffix): return "Nie udało się skopiować rekordów."
		for preference in ["ui.cfg", "audio.cfg"]:
			if not _copy_if_present(live_path.get_base_dir().path_join(preference), folder.path_join(preference)): return "Nie udało się skopiować ustawień."
		if not pet.photos.is_empty() and DirAccess.make_dir_recursive_absolute(folder.path_join("photos")) != OK: return "Nie udało się przygotować albumu próby."
		for photo in pet.photos:
			if not _copy_if_present(KeepsakeSystem.photo_path(live_path, photo.id), KeepsakeSystem.photo_path(destination, photo.id)): return "Nie udało się skopiować zdjęć."
		# Publish the primary last. A failed transfer can be retried from the live save.
		var target := ProjectSettings.globalize_path(destination)
		if DirAccess.copy_absolute(ProjectSettings.globalize_path(file), target + ".new") != OK or FileAccess.get_sha256(file) != FileAccess.get_sha256(target + ".new"):
			return "Nie udało się zweryfikować kopii."
		if DirAccess.rename_absolute(target + ".new", target) != OK: return "Nie udało się zachować kopii."
	var copy := SaveSystem.new(destination).load_pet()
	if not copy.writable or copy.pet.pet_id != pet.pet_id: return "Nie udało się odczytać kopii zapisu."
	var marker := ProjectSettings.globalize_path(_root(live_path).path_join("active"))
	var out := FileAccess.open(marker + ".new", FileAccess.WRITE)
	if out == null: return "Nie udało się otworzyć próby."
	out.store_string(pet.pet_id.sha256_text())
	out.close()
	return "" if DirAccess.rename_absolute(marker + ".new", marker) == OK else "Nie udało się otworzyć próby."

static func _copy_if_present(source: String, destination: String) -> bool:
	if not FileAccess.file_exists(source): return true
	return DirAccess.copy_absolute(ProjectSettings.globalize_path(source), ProjectSettings.globalize_path(destination)) == OK and FileAccess.get_sha256(source) == FileAccess.get_sha256(destination)

static func leave(live_path: String) -> bool:
	var marker := ProjectSettings.globalize_path(_root(live_path).path_join("active"))
	return not FileAccess.file_exists(marker) or DirAccess.remove_absolute(marker) == OK
