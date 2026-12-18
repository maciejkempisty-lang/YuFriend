# Gloria i Bobik

YuFriend 0.1.0 (92) · 18 grudnia 2026 · zapis v19

W domu lub na podwórku wybierz **Pobaw się → Bobik**. Kiedy oboje mają ochotę na zabawę, możesz też dotknąć króliczka. Jeśli właśnie zaprasza do konkretnej gry, przejdziesz do niej od razu. W pozostałych przypadkach zobaczysz trzy propozycje. Zwykłe listy [pięciu gier w domu](wdrozenie-86.md) i [pięciu na podwórku](wdrozenie-89.md) zachowują kolejność i dotychczasowe rekordy.

| Powitanie | Wybór zabawy | Pamiątka |
| --- | --- | --- |
| [[[![Powitanie noskami](images/build-92/hello.png)](images/build-92/hello-iphone.png) | ![Trzy wspólne gry](images/build-92/menu.png)](images/build-92/menu-iphone.png) | ![Zdjęcie po udanej grze](images/build-92/together.png)](images/build-92/together-iphone.png) |

Kliknij miniaturę z Maca, żeby otworzyć zrzut z iPhone’a 15 Pro Max. Wszystkie ilustracje z rozgrywki pochodzą z osobnych zapisów testowych.

## 90 · Zostawiłam ci piłkę

Patrz, co zrobi Gloria, gdy Bobik wychyli się z tunelu i trąci piłkę. Przetocz ją delikatnie w prawo w chwili, gdy królik czeka na odpowiedź. Możesz też zaczekać i zobaczyć, czy Gloria sama odpowie łapką. Gra rozróżnia gest gracza, ruch łapy i trącenie noskiem. Sam upływ czasu nie wystarcza do zaliczenia podania.

Z czasem Gloria może przejąć inicjatywę. Jej temperament wpływa na to, czy dłużej poczeka, uda podanie albo sama przyniesie piłkę. Kiedy Bobik odpoczywa, Gloria może odłożyć piłeczkę przy wejściu i odejść. Przy kolejnym spotkaniu Bobik może wypchnąć ją na dywan. Jeśli wcześniej zabierzesz piłkę, zaproszenie wygaśnie. Po zamknięciu i ponownym otwarciu gry nadal jest tylko jedna piłka.

## 91 · Nasze małe rytuały

- **Przy oknie** Bobik nadstawia uszy o poranku lub gdy pojawi się ptak. Kilka wspólnych chwil może zmienić ulubione miejsce zwierzaków.
- **Po powrocie z podwórka** zwierzaki witają się noskami. Przy kolejnych powitaniach Bobik podskakuje dwa razy, a Gloria robi ukłon. W ogródku mogą też razem obserwować motyla.
- **Po udanym „Zostań”** Bobik obwąchuje łapkę. Przy kolejnych spotkaniach Gloria potrafi sama ją wysunąć. Wynik ćwiczenia pozostaje bez zmian.
- **Podczas drzemki i gorszego samopoczucia** Bobik potrafi położyć się obok Glorii. Po wspólnej drzemce ziewa i przeciąga się. Królik sam dba o siebie. Gdy Gloria potrzebuje opieki, wspólne zabawy poczekają.
- **Po melodii z gitary** Bobik może odpowiedzieć tupnięciem. Pojawia się też zaproszenie do wspólnego grania. Ułożony rytm może wrócić przy kolejnym powitaniu.

Po wyjątkowej chwili wybierz **Wspólne zdjęcie → Zachowaj zdjęcie**. Możesz też wrócić do ostatniej propozycji w wyborze zabaw. Na ekranie końcowym gry zdjęcie zapiszesz bezpośrednio. Dla każdej sceny lub gry można zapisać jedną taką pamiątkę. Podgląd nie zajmuje miejsca w Albumie. Jeśli masz już 24 fotografie, gra zachowuje wszystkie i pomija propozycję.

![Nowe klatki w arkuszu Bobika](images/build-92/bobik-sprity.png)

[Arkusz w grze](../assets/sprites/bobik/bobik.png) zawiera 24 klatki po 44 × 44 piksele. Zachowano pierwszych 12 klatek i skalę miniaturowego królika. [Źródło grafiki](../tools/draw_bobik.gd) pozwala edytować każdą pozę.

## 92 · Gramy we troje

| Piłka przez tunel | Dwoje detektywów | Łapka, tup, nuta |
| --- | --- | --- |
| [[[![Celowanie w wejście do tunelu](images/build-92/aim.png)](images/build-92/aim-iphone.png) | ![Wskazówki uszu i nosa](images/build-92/clues.png)](images/build-92/clues-iphone.png) | ![Własny rytm](images/build-92/compose.png)](images/build-92/compose-iphone.png) |

1. **Piłka przez tunel.** Przeciągnij piłkę do wejścia i puść, gdy pojawi się ✓. Bobik odsyła ją pod kątem. Po chybieniu Gloria przynosi piłkę. Możesz też użyć przycisku „Delikatne podanie”.
2. **Dwoje detektywów.** Ucho Bobika wskazuje stronę, nos Glorii wskazuje rząd. Jeśli widzisz „Prawo” i „Blisko”, wybierz dolną prawą kępkę. Zamiast dotykać trawy możesz wybrać podpisany przycisk. Po pomyłce zwierzaki powtórzą wskazówki. Można grać bez dźwięku.
3. **Łapka, tup, nuta.** Powtórz kolejne układy dwóch, trzech i czterech ruchów. „Powtórz” odtwarza pokaz ponownie. Potem ułóż własną odpowiedź z dwóch do czterech dźwięków. Przy czterech zagrają automatycznie. Krótszą sekwencję zatwierdzisz przez „Zagraj”.

„Wróć” przerywa grę. „Jeszcze raz” uruchamia nową rundę. Przejście w tło anuluje niedokończoną zabawę. Wspólne chwile nie dodają zadań, osobnych potrzeb królika ani punktów za opiekę.

## Zapis i sprawdzanie zmian

[Wspomnienia Bobika](../scripts/systems/bobik_memory.gd) rozszerzają opcjonalne pole `social.bobik`. Działają zarówno wcześniejsze zapisy bez królika, jak i zapisy z jego pierwszym wspomnieniem z wersji 89. Trwające rundy, gesty i niezapisane podglądy pozostają w pamięci sesji.

- [Testy mechaniki](../tests/test_bobik.gd) obejmują wymiany przy 30, 60 i 120 klatkach na sekundę, powrót do piłki po odczycie, odmowę, pierwszeństwo opieki i trzy gry. Uruchom przez `python3 tools/run_game_tests.py`.
- [Testy dotyku](../tests/ui_bobik.gd) korzystają z odrębnych zapisów i rozmiarów 320 × 640, 390 × 844 i 430 × 932. Uruchom przez `python3 tools/run_game_tests.py --ui`.
- [Test iOS](test-ios.md) opisuje podpis, kopie i weryfikację aktualizacji. [Pierwotny plan pakietów](plan-90-92.md) zawiera też propozycję osobnych prób z graczami.
