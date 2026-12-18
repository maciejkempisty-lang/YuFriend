extends RefCounted

# Five rows from top to bottom. G/B are the friends, g/b their spots.
# Purple #, pushable *, paired o, paw/ear pressure plates 1/2.
# Each row contains the title, optimal move count and board layout.
const CAMPAIGN := [
	["Pierwszy krok", 2, "#...#/.gb../#..../.GB.#/...#."],
	["Mały skoczek", 3, "...../.B..#/.G##./gb.../....."],
	["O krok za daleko", 5, ".#.../...../.#gb#/B..../G.#.."],
	["W połowie drogi", 7, "...#./#G.../gb.../.#.#./B#.#."],
	["Wielka przytulanka", 9, "...#G/#.gb./..##./.#..#/B...#"],

	["Pod stołem", 2, ".#.../.Go../.gb../...../Bo..."],
	["Drugie wyjście", 3, "....o/....B/...o#/.Ggb./....."],
	["Mały skrót", 4, ".gb../.#o../G...o/....B/....."],
	["Raz tu, raz tam", 6, ".o..o/.#.gb/...../...../..B.G"],
	["Królicze ścieżki", 8, ".G.../...../...gb/Bo#../....o"],

	["Nosem do przodu", 2, "...../...#./*gb../GB..#/.#..."],
	["Złota poduszka", 3, "...../*B#../Ggb../....#/....."],
	["Krok w bok", 5, "...../.Bgb./*.#../G#.../....."],
	["Przemeblowanie", 6, "...#./#...#/..B../*..../G#gb#"],
	["Zrób mi miejsce", 8, "..gb./...../..#.#/..#.B/.*G#."],

	["Łapka i uszka", 3, "...../...../.12.#/.GB../.gb#."],
	["Razem klik!", 4, ".#.../gb.../.2.../1.B../G...."],
	["Dwa guziki", 6, "..B2./.G1../...../...../.gb.#"],
	["Po obu stronach", 8, ".#.../...../G1.2./..B../..gb."],
	["Wspólny klucz", 10, ".#.../#2.../1B.G./...../gb..."],

	["Skrót pod stołem", 6, "#.o#./..B../*..../Go.#./#..gb"],
	["Tajna furtka", 7, "...../...../..G1./gb.#o/o2#.B"],
	["Poduszkowy zamek", 8, ".#.../..*1#/..G#2/....B/...gb"],
	["Gdzie ten tunel?", 9, "..B../...o#/o..../gb..#/.#.*G"],
	["Podwójny obrót", 11, ".#.../.oG../..2gb/..1../.B.o."],

	["Cała paczka", 8, "2..../#.B#./.##../o1#.o/.*Ggb"],
	["Wielki bałagan", 10, "..#.#/gb#.o/.oGB./.2*../#1.#."],
	["Jeszcze pięć minut", 12, "gb..o/o.2../#.B../.*..G/#1##."],
	["Tuż przed snem", 14, "o#.../...../...Go/2B.*1/.gb.."],
	["Dobranoc!", 16, ".B1##/..2gb/#.##./.*o../oG..."],
]

# Extra puzzles, reflected top-to-bottom for the second half of a 28-day cycle.
const DAILY := [
	["Mały objazd", 4, ".oB../...../#Go../...../gb..."],
	["Miękki poranek", 5, "..B../*.gb./G#.../...#./....."],
	["Dwójka do pary", 6, "..1G./...2./....B/...../.#gb."],
	["Kręta droga", 7, "gb.*G/....o/#B.../#..../.o..."],
	["Para uszu", 8, ".gb#B/.1..o/2G.../o..../..#.."],
	["Nosek i klucz", 7, "##.../12.../gb#*#/..BG#/....."],
	["Miła niespodzianka", 9, "#gb../.o.../G#.2B/*...o/..1.."],
	["Za rogiem", 4, ".*G#./.gb../....B/...../....."],
	["Niesforne łapki", 5, "....#/...../...../G1.gb/#.B2."],
	["Królicza norka", 6, "....#/...../..o../gb..o/...BG"],
	["Mały labirynt", 6, "...../...../*.1.2/G#.B./..gb."],
	["Puchaty slalom", 8, "#.oG./.*.../o.B#./gb.../...#."],
	["Domowy duet", 7, "..gb./.B.2G/..1.o/o..../#...."],
	["Pod gwiazdami", 10, "....o/.o.B./gb..2/.*1G#/.#..."],
]
