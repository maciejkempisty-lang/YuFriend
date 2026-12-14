# Łazienka Japandi

Zasoby skopiowane bez zmian z lokalnego projektu graficznego YuFriend przygotowanego 13 grudnia 2026. Pliki źródłowe w `exports/koncepcje-pokoju-58/` są poza Git. Gra używa tylko kopii z tego katalogu.

- `japandi-piksele/bg/lazienka-dzien.png` oraz `lazienka-noc.png` zawierają samo wnętrze.
- 18 arkuszy z `japandi-piksele/sprite/` jest identycznych z wyposażeniem `lazienka-prosta/sprite/`. Prototyp zawiera również `manifest.json`, `bath.js` i edytowalne źródło `src/sprites.cjs`. Arkusze psa nadal pochodzą z aktywnego pakietu gry.
- [BathArtwork](../../../scripts/ui/bath_artwork.gd) odwzorowuje siatkę 400 × 200, kolejność i tempo klatek. Używa osobnych warstw tła, przyborów, wody, psa, piany, kaczuszki, rantu i efektów. Tekstury są filtrowane metodą najbliższego sąsiada. Na telefonie widok przycina boki, zbliża psa i ustawia pola na sierści w tym samym układzie co rysunek.
- [BathView](../../../scripts/ui/bath_view.gd) zamienia gesty na współrzędne sceny. Silnik gry zachowuje dotychczasowe progi, koszty, pamięć i zapis. Ponowienie po nieudanym zapisie działa do zamknięcia łazienki.

Po wymianie arkusza zachowaj przezroczystość, liczbę kolumn i punkt styku. Pętle poziome mają odpowiednio 8 klatek wody, po 4 piany, kaczuszki i strumienia, 6 bańki oraz 5 błysku. Sprawdź dzienną i wieczorną scenę przy 320, 390 i 430 pkt, a także szerszy kadr. [Scenariusz weryfikacji](../../../tests/ui_bath.gd).
