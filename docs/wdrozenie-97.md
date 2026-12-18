# Chowany z Bobikiem

YuFriend 0.1.0 (97–98) · Godot 4.7.2 · zapis v19

Wybierz **Podwórko → Pobaw się → Chowany z Bobikiem**. Grę otworzysz też przez **Chowany** przy krzaku albo z menu Bobika na podwórku.

![Rozgrywka w wersji 98 od wystających uszu do wspólnego świętowania](images/build-98/chowany.webp)

## Proporcje Bobika w wersji 98

Bobik i Gloria zmieniają rozmiar razem. Po odnalezieniu królik ląduje na wysokości łap Glorii, a na ekranie wyniku podskakuje obok jej pyszczka. Podczas szukania gra nadal powiększa wskazówkę nad kryjówką. Wielkość pól dotykowych, zasady i rekordy pozostają bez zmian.

W tych samych pozach, od łap do czubka uszu, Bobik ma około 38% wysokości stojącej Glorii. W [wersji 97](images/build-97/chowany.webp) było to około 79% po odnalezieniu i 62% na ekranie wyniku. Dla porównania w pokoju jest to około 34%. W trakcie ruchu zwierzaki naturalnie zmieniają sylwetki, gdy Gloria się kłania lub Bobik kładzie uszy.

## Jak grać

1. **Wypatrz uszy**. Zatrzymaj wzrok na kryjówkach. Stuknij tam, gdzie Bobik porusza uszami.
2. **Śledź skoki**. Zapamiętaj, gdzie królik wyląduje po ostatnim skoku. Gdy zniknie, stuknij w to miejsce. Przycisk **Powtórz skoki** odtwarza tę samą trasę.
3. **Rozpoznaj ślady**. Gloria zostawia okrągłe łapki, Bobik pary długich odcisków. Wskaż przedmiot, przy którym kończy się króliczy trop. Możesz powtórzyć pokaz śladów.

Po błędzie Gloria sprawdzi kryjówkę, a gra przygasi ją i oznaczy minusem. Bobik zostanie na swoim miejscu. **Pomóż, Glorio!** uruchamia węszenie. Pies biegnie we właściwym kierunku, a gra pokazuje nazwę i obrys kryjówki.

Każde odnalezienie Bobika za pierwszym razem bez pomocy Glorii daje gwiazdkę. Powtórzenie animacji nie kosztuje gwiazdki. Po trzech rundach wybierz **Jeszcze raz** lub **Trudniej**. W trudniejszej wersji widać krótszy fragment uszu, Bobik wykonuje pięć szybszych skoków zamiast trzech, a część mylących tropów zaczyna się jak jego ślady. W obu trybach masz dowolnie dużo czasu na odpowiedź.

![Bobik wystawia uszy w sześciu różnych kryjówkach](images/build-97/kryjowki.png)

## Co zmieniło się na podwórku

Menu zawiera frisbee, tor na czas i chowanego. Pozostałe postacie, wizyty, zaproszenia i gry zespołowe są czasowo ukryte. Działają komendy Akademii, a w dzienniku i na zdjęciach pozostają wcześniejsze wspomnienia. Drobne zwierzęta w tle nadal są dekoracją.

Gra przechowuje wyłącznie rekord ukończonej zabawy osobno dla obu poziomów w sekcjach `bobik_seek` i `bobik_seek_sprytny` pliku `.games.cfg`. Wyjście przed wynikiem nie nadpisuje rekordu. Dane sąsiadów i ulubione zabawy domowe Bobika pozostają w zapisie. Przełącznik `GameSession.friends_enabled` pozostaje domyślnie wyłączony. Starsze zestawy testów włączają go jawnie, żeby nadal sprawdzać działanie wcześniejszych gier.

## Inspiracje

- W [Hidden Folks](https://adriaan.itch.io/hidden-folks) otoczenie reaguje na dotknięcia, a gracz może poprosić o wskazówkę. W YuFriend to Gloria sprawdza wskazane miejsce i pomaga węszeniem.
- [Pango Hide & Seek](https://apps.apple.com/us/app/pango-hide-seek-for-kids/id806173507) pozwala badać scenę we własnym tempie. Tu gracz może obejrzeć skoki ponownie i spokojnie podjąć decyzję.
- [Hidden Cats in Paris](https://store.steampowered.com/app/1919550/Hidden_Cats_in_Paris/) wykorzystuje częściowo zmienne położenie celów w trybie zaawansowanym. W chowanym przy rewanżu zmieniają się układ rekwizytów i trasa skoków. W jednej grze każda runda kończy się w innym miejscu.

## Sprawdzenie

[Mechanika](../scripts/systems/bobik_seek.gd), [plansza](../scripts/ui/seek_garden.gd) i [grafiki kryjówek](../scripts/ui/seek_props.gd) działają bez połączenia z siecią. Do gry wracają animacje Glorii i Bobika w wariancie B oraz dźwięki z biblioteki YuFriend.

[Test zasad](../tests/test_bobik_seek.gd) sprawdza 500 losowań przy 15, 30, 60 i 120 klatkach na sekundę. [Test dotyku](../tests/ui_bobik_seek.gd) korzysta z osobnych zapisów na ekranach 320 × 640, 390 × 844 i 430 × 932. Obejmuje też przerwanie gestu, drugi palec, zamknięcie gry, ponowne otwarcie i Akademię. Animacja powyżej pochodzi z wyeksportowanego pakietu gry uruchomionego na Macu na syntetycznym zapisie. W pokazanej rozgrywce od startu do wyniku minęło około 15 sekund. Nie jest to pomiar czasu potrzebnego graczowi.
