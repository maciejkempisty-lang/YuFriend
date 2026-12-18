class_name GameIcons
extends RefCounted

# Original, shared line icons. Rasterize once at 4x for crisp high-DPI UI.
const PATHS := {
	"chevron": '<path d="m9 5 7 7-7 7"/>',
	"collapse": '<path d="m5 15 7-7 7 7"/>',
	"expand": '<path d="m5 9 7 7 7-7"/>',
	"calendar": '<rect x="3" y="5" width="18" height="16" rx="4"/><path d="M7 3v4m10-4v4M3 10h18m-12 5 2 2 4-4"/>',
	"friends": '<circle cx="9" cy="8" r="4"/><path d="M2 20v-1a7 6 0 0 1 14 0v1M16 5a4 4 0 0 1 0 7m2 3a5 5 0 0 1 4 5"/>',
	"camera": '<path d="M4 7h3l2-3h6l2 3h3a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V9a2 2 0 0 1 2-2z"/><circle cx="12" cy="13" r="4"/>',
	"rope": '<path d="M4 20 9 15m6-6 5-5M4 16l4 4M16 4l4 4M7 12l5-5a3 3 0 0 1 4 4l-5 5a3 3 0 0 1-4-4zm3-3 5 5"/>',
	"cups": '<path d="M4 16 6 6h12l2 10M5 12h14M3 16h18v3H3z"/>',
	"music": '<path d="M9 17V6l11-3v12M9 10l11-3"/><ellipse cx="6" cy="17" rx="3" ry="2.5"/><ellipse cx="17" cy="15" rx="3" ry="2.5"/>',
	"shade": '<path d="M3 9 12 3l9 6v2H3zm2 2v10m14-10v10M3 21h18m-9-9v5"/>',
	"bush": '<path d="M7 19a4.5 4.5 0 0 1-1-9 6 6 0 0 1 12 0 4.5 4.5 0 0 1-1 9ZM9 13l3 3 3-4m-3 4v3"/>',
	"dig": '<path d="m8 13 8-8 3 3-8 8M16 5l2-2 4 4-3 1M9 10l5 5-4 4-7 2 2-7Z"/>',
	"course": '<path d="M4 20V4m16 0v16M2 20h4m12 0h4M4 9h16v4H4m5-4-2 4m7-4-2 4m7-4-2 4"/>',
	"water": '<path d="M12 3C10 7 5 11 5 15a7 7 0 0 0 14 0c0-4-5-8-7-12zM8 15c0 2 1 3 3 3"/>',
	"sprinkler": '<path d="M6 21h12M12 21v-7M8 14h8M12 3v2M4 6l2 2m14-2-2 2M2 12h2m16 0h2M8 3l1 3m7-3-1 3"/>',
	"search": '<circle cx="10" cy="10" r="6"/><path d="m15 15 6 6"/>',
	"flower": '<path d="M12 21V11M12 17L7 14M12 18l5-4"/><circle cx="12" cy="7" r="4"/>',
	"paw": '<path d="M8.5 14c1-3 6-3 7 0l2 3c1 3-2 4-5.5 2-3.5 2-6.5 1-5.5-2z"/><ellipse cx="5" cy="10" rx="2" ry="2.6"/><ellipse cx="9.3" cy="5.7" rx="2" ry="2.7"/><ellipse cx="15" cy="5.7" rx="2" ry="2.7"/><ellipse cx="19.3" cy="10" rx="2" ry="2.6"/>',
	"bowl": '<path d="M3 12h18l-2 7H5zM2 19h20M8 8c-2-2 2-2 0-4m8 4c-2-2 2-2 0-4"/>',
	"heart": '<path d="M12 20S3 14 3 8a4.7 4.7 0 0 1 9-2 4.7 4.7 0 0 1 9 2c0 6-9 12-9 12z"/>',
	"ball": '<circle cx="12" cy="12" r="9"/><path d="M5 6c6 0 12 6 12 12M18 5C12 6 6 12 6 18"/>',
	"brush": '<path d="m12 12 7-7a2.1 2.1 0 0 0-3-3l-7 7M5 8l11 11-3 3L2 11zM5 14l-2 2m5 1-2 2m5 1-2 2"/>',
	"moon": '<path d="M19.6 15.8A9 9 0 0 1 8.2 4.4 9 9 0 1 0 19.6 15.8z"/><path d="M17 3v4m-2-2h4"/>',
	"sun": '<circle cx="12" cy="12" r="4"/><path d="M12 2v2m0 16v2M2 12h2m16 0h2M5 5l1.5 1.5m11 11L19 19M5 19l1.5-1.5m11-11L19 5"/>',
	"spark": '<path d="m12 3 2.8 6.2L21 12l-6.2 2.8L12 21l-2.8-6.2L3 12l6.2-2.8zM20 2v4m-2-2h4"/>',
	"home": '<path d="m3 11 9-8 9 8M5 10v11h14V10M9 21v-7h6v7"/>',
	"book": '<path d="M4 4h7a3 3 0 0 1 3 3v14a4 4 0 0 0-3-2H4zM14 7a3 3 0 0 1 3-3h4v15h-4a4 4 0 0 0-3 2M7 8h3m-3 4h3"/>',
	# Each line traces one rounded tooth and the gap to the next, 60 degrees apart.
	"settings": '''<path d="
		M10.8 2L13.2 2Q14 2 14.15 2.8L14.43 4.35Q14.5 4.9 15.06 5.15A7.5 7.5 0 0 1 16.4 5.92Q16.9 6.28 17.41 6.07L18.89 5.54Q19.66 5.27 20.06 5.96
		L21.26 8.04Q21.66 8.73 21.04 9.26L19.84 10.28Q19.4 10.62 19.46 11.23A7.5 7.5 0 0 1 19.46 12.77Q19.4 13.38 19.84 13.72L21.04 14.74Q21.66 15.27 21.26 15.96
		L20.06 18.04Q19.66 18.73 18.89 18.46L17.41 17.93Q16.9 17.72 16.4 18.08A7.5 7.5 0 0 1 15.06 18.85Q14.5 19.1 14.43 19.65L14.15 21.2Q14 22 13.2 22
		L10.8 22Q10 22 9.85 21.2L9.57 19.65Q9.5 19.1 8.94 18.85A7.5 7.5 0 0 1 7.6 18.08Q7.1 17.72 6.59 17.93L5.11 18.46Q4.34 18.73 3.94 18.04
		L2.74 15.96Q2.34 15.27 2.96 14.74L4.16 13.72Q4.6 13.38 4.54 12.77A7.5 7.5 0 0 1 4.54 11.23Q4.6 10.62 4.16 10.28L2.96 9.26Q2.34 8.73 2.74 8.04
		L3.94 5.96Q4.34 5.27 5.11 5.54L6.59 6.07Q7.1 6.28 7.6 5.92A7.5 7.5 0 0 1 8.94 5.15Q9.5 4.9 9.57 4.35L9.85 2.8Q10 2 10.8 2Z"/>
		<circle cx="12" cy="12" r="3.3"/>''',
	"clock": '<circle cx="12" cy="12" r="9"/><path d="M12 6v6l4 2"/>',
	"gesture": '<path d="M8 13V5a2 2 0 0 1 4 0v7-8a2 2 0 0 1 4 0v8-5a2 2 0 0 1 4 0v8c0 4-3 6-7 6-3 0-5-2-7-5l-3-4a2 2 0 0 1 3-2z"/>',
	"arrow": '<path d="M5 12h14m-6-6 6 6-6 6"/>',
	"keyboard": '<rect x="2" y="5" width="20" height="14" rx="3"/><path d="M6 9h.1m4 0h.1m4 0h.1m4 0h.1M6 12h.1m4 0h.1m4 0h.1m4 0h.1M7 16h10"/>',
	"treat": '<path d="M9 6a3 3 0 1 0-5 3 3 3 0 1 0 3 5l3 3a3 3 0 1 0 5 3 3 3 0 1 0 3-5z"/>',
	"check": '<path d="m5 12 4 4L19 6"/>'
}
static var _cache: Dictionary = {}

# Share illustrations across care actions, home games and yard suggestions.
const ART := {
	"blanket": '<rect x="2" y="5" width="20" height="14" rx="3" fill="#ff9875"/><path fill="#66d5bc" d="M12 5h7q3 0 3 3v8q0 3-3 3h-7z"/><path d="M5 19v2m4-2v2m6-2v2m4-2v2"/><path fill="#ffefc9" d="M12 16l-5-5a3 3 0 0 1 5-3 3 3 0 0 1 5 3Z"/>',
	"seek": '<path fill="#79c093" d="M5 20a4 4 0 0 1-1-8 5 5 0 0 1 9-4 5 5 0 0 1 7 6q4 5-2 6Z"/><path fill="#e1a15e" d="M7 12Q4 7 7 4l4 4q6-1 6 6l-9 1Z"/><circle cx="11" cy="11" r="1" fill="#39324a"/><path fill="#b5de89" d="M3 19q-2-9 6-5 5-5 8 1 7-1 4 5H5Z"/>',
	"detect": '<path d="m15 15 6 6" stroke-width="4"/><circle fill="#9adbd7" cx="10" cy="10" r="8"/><path fill="#fff4dd" stroke-width="1" d="M7 12q3-6 6 0c2 4-8 4-6 0Z"/><path d="M6 9V8m4-1V6m4 3V8" stroke-width="2"/>',
	"balloon": '<path d="M12 16q-5 3 0 6M10 17l2-4 2 4Z" fill="#c37097"/><path d="M19 8c0 4-5 8-7 8S5 12 5 8a7 7 0 1 1 14 0Z" fill="#f28883"/><path stroke="#fff5dc" stroke-width="2" d="M8 8q0-3 3-4"/>',
	"bowl": '<path fill="#cb8351" d="M5 13c-3-4 0-7 3-6 0-4 6-5 7-1 4-1 6 3 4 7Z"/><path fill="#ff9573" d="M5 11h14l2 8q0 1-2 1H5q-2 0-2-1Z"/><path d="M4 11h16" stroke-width="2.2"/><path fill="#fff5c7" stroke="none" d="M12 15c2-3 5 0 0 3-5-3-2-6 0-3"/>',
	"moon": '<path fill="#a699ff" d="M18 16A10 10 0 0 1 8 3.5a9.3 9.3 0 1 0 12.5 12.3Z"/><path fill="#ffcd5c" d="m16 2 1.6 3.6L21 7l-3.4 1.4L16 12l-1.6-3.6L11 7l3.4-1.4Z"/>',
	"sun": '<circle cx="12" cy="12" r="6" fill="#ffca55"/><path d="M12 1v2m0 18v2M1 12h2m18 0h2M4 4l1.5 1.5m13 13L20 20M4 20l1.5-1.5m13-13L20 4"/>',
	"brush": '<path fill="#f3bf83" d="m12 11 6-8a2.1 2.1 0 0 1 3 3l-8 6Z"/><g transform="rotate(42 10 14)"><path fill="#78dbc9" d="M4 13h12v6H4z"/><path d="M7 16v3m3-3v3m3-3v3"/><rect x="3" y="9" width="14" height="5" rx="2" fill="#4fc1bb"/></g>',
	"ball": '<circle cx="12" cy="12" r="9.5" fill="#ffb34e"/><path fill="#fff7df" d="M3 9a9.5 9.5 0 0 1 4-5c0 7 6 13 13 13a9.5 9.5 0 0 1-5 4C8 19 5 15 3 9Z"/><path fill="#fff7df" d="M14 3a9 9 0 0 0 7 7l-2 3a12 12 0 0 1-8-10Z"/>',
	"heart": '<path fill="#ff819a" d="M12 21S2 15 2 8.5c0-6 7-7 10-2.7C15 1.5 22 2.5 22 8.5 22 15 12 21 12 21Z"/><path stroke="#fff" d="M6 9q0-2 2-2"/>',
	"rope": '<g transform="rotate(-40 12 12)"><path fill="#fac984" d="M2 7l5 3h10l5-3v10l-5-3H7l-5 3Z"/><path fill="#ff8869" d="M7 8h10v8H7z"/><path d="m8 15 3-6m1 6 3-6"/></g>',
	"paw": '<g fill="#5bc8ac"><path d="M12 10c-3 0-8 6-7 9 1 4 5 1 7 1s6 3 7-1c1-3-4-9-7-9Z"/><ellipse cx="4" cy="10" rx="2" ry="3"/><ellipse cx="9" cy="5" rx="2" ry="3"/><ellipse cx="15" cy="5" rx="2" ry="3"/><ellipse cx="20" cy="10" rx="2" ry="3"/></g>',
	"cups": '<path fill="#7cc2ff" d="M5 17 7 4h10l2 13Z"/><path stroke="#fff" d="M10 7 9 12"/><rect fill="#6495ec" x="3" y="16" width="18" height="4" rx="2"/>',
	"music": '<path fill="#b9a2ff" d="M9 17V6l12-3v12h-2V8L11 10v7Z"/><g fill="#9580f4"><ellipse cx="7" cy="18" rx="4" ry="3"/><ellipse cx="17" cy="16" rx="4" ry="3"/></g>',
	"bubbles": '<circle fill="#8adcf7" cx="9" cy="14" r="7"/><path d="M5 14q0-3 3-4" stroke="#fff"/><circle fill="#c6a9ff" cx="17" cy="6" r="4"/><circle fill="#ffc5d9" cx="20" cy="16" r="2"/>',
	"disc": '<g transform="rotate(-18 12 12)"><path fill="#ee7953" d="M2 11h20v3c0 6-20 6-20 0Z"/><ellipse fill="#ffba59" cx="12" cy="11" rx="10" ry="4"/><ellipse cx="12" cy="11" rx="5" ry="1.5" fill="#fff2b6" stroke="none"/></g>',
	"course": '<path fill="#8cdacb" d="M3 20V4h3v16m12 0V4h3v16"/><rect x="2" y="8" width="20" height="5" rx="1" fill="#ffcd61"/><path d="M1 20h7m8 0h7M9 9l-2 3m7-3-2 3m7-3-2 3"/>',
}

static func toggle(on: bool, disabled: bool) -> Texture2D:
	var key := "switch_%s_%s" % [on, disabled]
	if _cache.has(key): return _cache[key]
	var track := "6445bd" if on else "868097"
	if disabled: track = "c9c4d6"
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="38" height="22"><rect width="38" height="22" rx="11" fill="#%s"/><circle cx="%d" cy="11" r="8" fill="white"/></svg>' % [track, 27 if on else 11]
	var bitmap := Image.new()
	if bitmap.load_svg_from_string(svg) != OK: return null
	_cache[key] = ImageTexture.create_from_image(bitmap)
	return _cache[key]

static func illustration(key: String) -> Texture2D:
	if not ART.has(key): return texture(key)
	if _cache.has(key): return _cache[key]
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="120" height="120" viewBox="0 0 24 24"><g fill="none" stroke="#39324a" stroke-width="1.5" stroke-linejoin="round" stroke-linecap="round">%s</g></svg>' % ART[key]
	var bitmap := Image.new()
	if bitmap.load_svg_from_string(svg) != OK: return texture(key)
	_cache[key] = ImageTexture.create_from_image(bitmap)
	return _cache[key]

# Nunito lacks U+2665. Supply just the heart so existing labels and Album
# entries keep their original text and use the same icon on every platform.
static func heart_font() -> FontFile:
	const HEART := 0x2665
	const EM := 48
	const SIZE := Vector2i(EM, 0)
	var image := Image.new()
	# The label tint multiplies the bitmap color.
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 24 24" fill="#ff4862">%s</svg>' % [EM, EM, PATHS.heart]
	var font := FontFile.new()
	if image.load_svg_from_string(svg) != OK: return font
	font.allow_system_fallback = false
	font.fixed_size = EM
	font.fixed_size_scale_mode = TextServer.FIXED_SIZE_SCALE_ENABLED
	font.set_cache_ascent(0, EM, 40)
	font.set_cache_descent(0, EM, 8)
	font.set_texture_image(0, SIZE, 0, image)
	font.set_glyph_texture_idx(0, SIZE, HEART, 0)
	font.set_glyph_uv_rect(0, SIZE, HEART, Rect2(0, 0, EM, EM))
	font.set_glyph_size(0, SIZE, HEART, Vector2(EM, EM))
	font.set_glyph_offset(0, SIZE, HEART, Vector2(0, -40))
	font.set_glyph_advance(0, EM, HEART, Vector2(EM, 0))
	return font

static func texture(key: String, color: Color = Color("24483d")) -> Texture2D:
	var cache_key := key + color.to_html()
	if _cache.has(cache_key): return _cache[cache_key]
	var shape: String = PATHS.get(key, PATHS.paw)
	shape = shape.replace("{bg}", "#fff9ed")
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 24 24"><g fill="none" stroke="#%s" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">%s</g></svg>' % [color.to_html(false), shape]
	var bitmap := Image.new()
	if bitmap.load_svg_from_string(svg) != OK: return null
	var result := ImageTexture.create_from_image(bitmap)
	_cache[cache_key] = result
	return result
