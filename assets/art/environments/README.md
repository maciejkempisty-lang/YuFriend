# Panorama pokoju i podwórka

## Japandi · wersja 65

Pliki w [japandi/](japandi/) to niezmienione kopie z tego samego lokalnego projektu graficznego co [łazienka](../bath/README.md). Oryginały znajdują się w `exports/koncepcje-pokoju-58/japandi-piksele/`. W `bg/` są cztery ilustracje po 1774 × 887 pikseli, w `sprite/` znajdują się legowisko, miski, kosz z zabawkami, gitara i dywan.

[RoomArtwork](../../../scripts/ui/room_artwork.gd) dopasowuje podłogę i linię płotu do pasa ruchu psa. [RoomView](../../../scripts/ui/room_view.gd) steruje kadrem, światłem i warstwami, a [RoomLayout](../../../scripts/model/room_layout.gd) określa pola dotyku. Osobne warstwy zachowują ruch wskazówek zegara, otwieranie drzwi, animację piłki i dekoracje wybrane w Albumie. Pola okna i drzwi odpowiadają nowym ilustracjom. Zmiana tła nie przesuwa psa ani punktów dojścia. [Widoki dzienne i wieczorne](../../../docs/interfejs-65.md).

## Archiwum · wcześniejszy pokój pixel art

`puppy-room-pixel-v1.png` — nieprzezroczysty obraz RGB, 1254 × 1254 px, wygenerowany we wbudowanym ImageGen i dodany do gry 14 listopada 2026. [Dokładny prompt](puppy-room-pixel-v1-prompt.txt) jest zachowany obok obrazu. Obraz przedstawia sam pokój: ścianę, okno, roślinę, obrazek z łapą i podłogę. Pies, dywan oraz przedmioty opieki nie są w niego wtopione.

Panorama jest składana w `RoomArtwork` w świecie 1440 × 360. Środkowa ściana korzysta z regionu źródła (0, 186, 1254, 650), w jednolitej skali 0,4, od X=400. Kolory skrajnych kolumn przedłużają ścianę na oba końce pokoju. Region desek (0, 900, 600, 354) bez smugi słońca tworzy podłogę; pojedyncze światło jest dodawane pod oknem, a listwa leży przy Y=260 świata. Źródłowy PNG pozostaje niezmieniony.

15 listopada 2026 dodano dekoracje na tej samej siatce pixel art: oprawiony portret Glorii przy oknie, stojącą lampkę z ciepłą poświatą, gitarę na stojaku przy drzwiach, komodę z gramofonem, półkę z płytą i książkami, zegar, rośliny oraz skrzynię z kocem przy legowisku. Boczne ściany mają niską szałwiową boazerię. Portret wykorzystuje pierwszą klatkę istniejącego `sit_idle.png`, więc przedstawia tego samego szczeniaka co animacje. Dekoracje należą do statycznego tła, stoją poza pasem chodzenia i nie dodają pól dotyku ani przeszkód. Nie wymagają nowych plików graficznych ani zmian zapisu. Podgląd: [panorama pokoju](../../../docs/images/pokoj-panorama.png).

Po korekcie wyglądu firanka ma dwa jasne panele z fałdami, kółkami na karniszu i szałwiowymi podwiązaniami. Okno jest odrysowane na siatce pokoju; dawne okno z PNG przykrywa lokalnie próbkowany fragment czystej ściany. Gitara ma osobno zarysowane górną i dolną część korpusu, przewężenie, prosty gryf z progami, sześć kluczy, otwór rezonansowy z rozetą, struny i mostek.

Po korekcie firanki i gitary `ui_smoke.gd` zaliczył 208 sprawdzeń, w tym dotykanie przedmiotów, zachowanie siatki pikseli i brak ponownego rysowania statycznego tła podczas animacji. Obejrzano panoramę oraz pionowe zbliżenia portretu, okna, lampki i gitary. Ta zmiana nie była jeszcze instalowana na fizycznym iPhonie.

Legowisko, miska, kosz, drzwi, piłka i cień mają własne węzły, rysowane na siatce 3 jednostek. Dane ich położeń i miejsc dojścia zawiera `RoomLayout`. Okno i firanki należą do statycznej listy rysowania tła; stacje nie są wtopione w jeden obraz. Widok pokazuje około 2–3 ekranów całego pokoju. Jeden piksel logiczny odpowiada 3 jednostkom świata; `SubViewport` rasteruje źródła na tej siatce, a `Sprite2D` powiększa wynik całkowicie w pikselach okna. Zbliżenie 2× zwiększa ten mnożnik, bez płynnego zoomu ani ponownego próbkowania źródeł w większej rozdzielczości.

Statyczne listy rysowania nie są przebudowywane przy przesuwaniu kamery ani ruchu psa. Pierwszy plan jest sortowany według Y, więc pies może przejść za koszem lub przed nim. Jest to działający układ prototypowy oparty na obecnej grafice; docelowy atlas tła i przedmiotów można podmienić niezależnie od reguł opieki.

Grafika jest stylizowana na pixel art; generator nie zapewnia ścisłej logicznej siatki ani zamkniętej palety. Oceniono wygląd w Godocie na pionowych i poziomym układzie pulpitu. Równe bloki pikseli sprawdzono na zrzutach pulpitu, także w oknie 1080 × 2340. Fizyczny telefon nadal wymaga oceny po eksporcie. Docelowy ręczny pokój ma 480 × 120 px; wspólną siatkę psa i przedmiotów opisuje [integracja](../../../docs/integracja-spriteow.md).
