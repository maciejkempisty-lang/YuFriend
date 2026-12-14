# YuFriend · audyt interfejsu i grafika kąpieli

14 grudnia 2026 · wersja wyjściowa 0.1.0 (62) · poprawki lokalne 0.1.0 (63)

**Najpierw uprościłbym Album, profil i wybór zabawy.** Przy każdym zdjęciu pierwszym przyciskiem jest usunięcie go. W profilu diagnostyka poprzedza imię psa. W wyborze zabawy gracz od razu widzi dziewięć pozycji, w tym dwie wersje kubków. Każdy z tych ekranów można skrócić, zachowując funkcje, osiągnięcia i zapis.

To przegląd działania gry i zrzutów na danych testowych. Uwagi o czytelności wynikają z obserwacji ekranów. Kolejność dalszych zmian jest propozycją do sprawdzenia z graczem. Nie ma pomiaru częstotliwości użycia funkcji.

## Zmiany wprowadzone w wersji 63

| Miejsce | Co przeszkadzało | Co zmieniłem |
|---|---|---|
| Łazienka | Prostokąt zamiast wanny, dwa skrajne kółka częściowo poza psem. | Włączyłem dzienne i wieczorne wnętrze Japandi, wannę z osobnym przodem i tyłem oraz animowane narzędzia. Test sprawdza trafienie środków trzech pól w widoczną sierść. |
| Gest | Drobne ruchy poniżej 3 punktów ginęły przy częstym próbkowaniu. Drugi palec mógł przesunąć rysowane narzędzie. | Ruch sumuje się od ostatniego zaliczonego punktu. Drżenie w miejscu, duży skok i drugi palec niczego nie czyszczą. Po wypełnieniu pól pojawia się prośba o puszczenie palca. |
| Koniec kąpieli | Ostatni ruch mógł wyświetlić sukces po nieudanym zapisie. | Komunikat o czystości, otrzepanie i merdanie występują po zapisie. „Ponów zapis” pozwala dokończyć tę samą kąpiel. |
| Podwórko | Pozioma granica koloru przecinała niebo. Kolejne fragmenty murawy powtarzały te same kwiaty. | Przedłużyłem niebo i korony drzew, zmieniłem powtarzanie trawy. Płot, miejsca dotyku, pogoda i pozycje psa zostały na swoich współrzędnych. |
| Mapa | Podpowiedź pogodowa nachodziła na pierwszy rząd, a ta sama ikona oznaczała kilka miejsc. | Pogoda jest obok powrotu do psa. Wszystkie 12 miejsc ma podpis i nazwę dostępności. Na krótszym ekranie mieszczą się dwa rzędy po sześć, na wyższym telefonie trzy po cztery. |
| „Cały pokój” i „Całe podwórko” | Na ekranie o szerokości 390 pkt obraz wykorzystywał tylko 240 pkt. | Panorama wykorzystuje całą szerokość. Dotknięcie fragmentu nadal przybliża wybrane miejsce. Standardowy kadr gry pozostał taki sam. |
| Wypowiedzi | Po pobudce identyczne zdanie pojawiało się na karcie z akcją i w drugim dymku. | Gdy karta mieści się na ekranie, zostaje jeden egzemplarz tej wypowiedzi. Osobne odpowiedzi i komunikaty o błędach mają własne miejsce. |

### Kąpiel

| Wersja 62 | Wersja 63 · spłukiwanie | Wersja 63 · wieczór |
|---|---|---|
| ![Poprzedni ekran](images/ui63/bath-before.png) | ![Wanna i piana](images/ui63/bath-day.png) | ![Wieczorne spłukiwanie](images/ui63/bath-night.png) |

### Podwórko na ekranie 320 × 640

| Wersja 62 | Wersja 63 |
|---|---|
| ![Pogoda nad przyciskami](images/ui63/map-before.png) | ![Podpisane miejsca i pełna panorama](images/ui63/map-after.png) |

## Co ukryć, co połączyć, a co zostawić

W wersji 63 były to propozycje. [Wersja 64](interfejs-64.md) wprowadza wszystkie osiem zmian z tabeli.

| Priorytet | Decyzja | Uzasadnienie i warunek odbioru |
|---|---|---|
| 1 · Album | Przenieść „Usuń z Albumu” do podglądu zdjęcia. W liście wystarczy dotykalna miniatura, podpis i data. | Dziś duży przycisk usuwania jest nad zdjęciem, a otwieranie pod nim. Zostawić potwierdzenie, możliwość wycofania się i usunięcie brakującego pliku z listy. Sprawdzić przewijanie 24 zdjęć i dostęp do starszych wspomnień. |
| 1 · Profil | Przenieść „Kopiuj raport diagnostyczny” do sekcji „Pomoc” w ustawieniach. | Pierwszy widok po dotknięciu imienia powinien przedstawiać Glorię, poziom więzi i to, co lubi. Kopiowanie raportu wyłącznie po świadomym wyborze. |
| 1 · Próba opieki | Schować wywoływanie objawów do narzędzi testowych. W aktywnej próbie zostawić oznaczenie kopii i łatwy powrót. | Gracz musi wiedzieć, którą Glorią się opiekuje. Zawsze zapewnić powrót do zapisu głównego i ponowne wejście do próby. Bez kasowania, scalania i samoczynnego przełączania zapisów. |
| 1 · Dom | Gdy kąpiel jest niedostępna, pokazywać ją przy „Wyczesz” w szczegółach pielęgnacji. Przy zabrudzeniu przywracać bezpośredni skrót. | Obecnie przy czystości od 80% przycisk prowadzi do odmowy. Zachować możliwość poznania warunków kąpieli, także podczas snu i po powrocie z dworu. |
| 2 · Zabawy | Połączyć „Kubki klasyczne” i „Kubki z nosem” pod „Kubki”. Pokazać trzy pasujące propozycje oraz „Wszystkie zabawy”. | Gracz wybiera wariant przed rozpoczęciem. Oba tryby zachowują własne wyniki. Dostępne gry na dworze nadal mogą same rozpocząć wyjście. |
| 2 · Trening | Pokazywać „Komenda → klik → nagroda” i „Łagodny czas” tylko wtedy, gdy pomagają w wybranym ćwiczeniu. | Na małym ekranie forma, opanowanie, skupienie i przełączniki konkurują z obserwacją psa. Zostawić nazwę sztuczki, następny ruch i okno nagrody. Nie zerować ustawień. |
| 2 · Stan psa | Dać opcję „Pokaż liczby” w profilu. W spokojnym widoku zostawić ikony z podpisami, pierścienie i jedną pilną potrzebę. | Liczby nadal dostępne na życzenie. Brak polegania na samym kolorze. Przy chorobie, niskiej energii i błędzie zapisu informacja pozostaje jawna. |
| 3 · Ustawienia | Ukryć sterowanie wibracjami na urządzeniach bez ich obsługi. Zrezygnować z jednego z dwóch równoczesnych sposobów zamykania krótkiego panelu. | W długim panelu przycisk zamykania musi pozostać stale dostępny bez przewijania. Muzyka, efekty, wibracje oraz przypomnienia już mają własne przełączniki. |

**Zostawić** bezpośrednie dotykanie obiektów na scenie, mapę jako alternatywę, „Do pieska” po przesunięciu kamery, opcjonalne „Dziś”, możliwość odmowy zabawy i szybkie czesanie. Kąpiel trwa trzy etapy, więc czesanie nadal przydaje się podczas krótkiej wizyty. Trzy krzaki są osobnymi kryjówkami. Ich połączenie zmieniłoby zasady chowanego.

## Granice zmian graficznych

Do [łazienki](../assets/art/bath/README.md) przeniesiono gotowe warstwy z lokalnego prototypu Japandi. Aktywna gra nadal korzysta z własnego [animatora](../scripts/pet/pet_animator.gd) i [reguł kąpieli](../scripts/systems/bath_care.gd). Dzienny lub wieczorny wariant wybiera istniejący rytm psa przy wejściu. Węższy kadr skupia się na wannie. Na większym ekranie widać także szafkę i stołek.

Dom i podwórko zachowują obecną oprawę i rozkład miejsc. Makiety Japandi dla tych pomieszczeń używają innych proporcji niż przewijany świat gry. Podmiana całej panoramy wymaga uzgodnienia pozycji furtki, płotu, przeszkód i ścieżek dojścia z osobnym projektem graficznym. Oryginały prototypu, gałąź `codex/scene-layers`, arkusze psa i format zapisu v19 pozostały bez zmian.

## Wyniki kontroli

14 grudnia 2026 na Macu przeszło **49/49 zestawów logiki** i **43/43 zestawy interfejsu**. Zawierają one 9 kontroli gestów, 69 kontroli ekranu kąpieli i 31 kontroli miejsc na podwórku. W teście kąpieli zastąpiono oczekiwanie na zegar bezpośrednim przejściem animacji do kolejnej klatki po otrzepaniu. Utrata aktywności okna podczas oczekiwania wcześniej zamykała testowaną łazienkę. Anulowanie przy przejściu w tło ma osobny test.

[Pakiet iOS](test-ios.md) skompilowano lokalnie. Jego zasoby gry uruchomiono dodatkowo na Macu z próbnymi zapisami. Przeszło 70 kontroli kąpieli i 32 kontrole podwórka, w tym sprawdzenie numeru wersji w każdym scenariuszu. Te dwa przebiegi powtarzają scenariusze z testów interfejsu.

## Jak sprawdzić

- [Kąpiel](../tests/ui_bath.gd) obejmuje trzy etapy, dotyk w oknie gry, drugi palec, anulowanie, przejście w tło, ponowny odczyt, błąd zapisu i ponowienie. Dane są syntetyczne. Kontrola obrazu obejmuje szerokości 320, 390, 430 i 820 pkt.
- [Mapa](../tests/ui_yard_places.gd) obejmuje rozmiary 320 × 640, 320 × 680, 390 × 844, 430 × 932 i 768 × 1024. Sprawdzane są podpisy, rozłączne pola dotyku o wymiarach co najmniej 44 × 44 pkt oraz odstęp od pogody, panoramy i przycisku powrotu.
- [Dymki](../tests/ui_companion.gd) sprawdzają widoczność przycisku działania i brak powtórzenia tej samej wypowiedzi. [Kamera](../tests/ui_smoke.gd) sprawdza m.in. skalę, granice i wybór miejsca.
- Na fizycznym iPhonie pozostaje sprawdzić, czy palec nie zasłania narzędzia, czy można trafić w trzy strefy jedną ręką i czy przyciski krótszej mapy są czytelne w ruchu. Podczas testu z użytkownikiem warto poprosić o odnalezienie kąpieli, powrót do własnego psa i otwarcie starszego zdjęcia bez podpowiedzi.
