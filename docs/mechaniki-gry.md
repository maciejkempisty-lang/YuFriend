# Mechaniki gry YuFriend

[Mapa dokumentacji](README.md)

## Pocieszanie i codzienne zajęcia Bobika · wersja 109

[Chwila bliskości](wdrozenie-109.md) daje wybór między przytuleniem, posiedzeniem razem i noskami z Bobikiem. Podczas smutku Gloria odzyskuje apetyt po pierwszych siedmiu sekundach siedzenia, a ochotę na zabawę po drugim etapie. Przy sytości do 25% przyjmuje posiłek od razu. Podanie leku, wody i kocyka można rozpocząć także z opisu samopoczucia.

Bobik sam wybiera obroty, serię podskoków i wizyty przy sianku. Przy zwykłym spacerze może dołączyć do Glorii po krótkim namyśle. Te animacje nie zmieniają potrzeb ani wyników.

## Pięć gestów w treningu · wersja 108

[Wersja 108](wdrozenie-108.md) uzupełnia trzy ćwiczenia o **Turlaj się** i **Ukłon**. Pierwsze mierzy przejście śladu palca przez gwiazdki, drugie odległość motyla od środka kwiatka przy dotknięciu. Każdy z trzech wariantów ma własny rekord do trzech gwiazdek. Po osiągnięciu 100% opcjonalny **Bis dnia** łączy trzy warianty jednej komendy i przywraca formę raz, po ostatnim ruchu. Scenka **Gwiazda salonu** pozwala przećwiczyć obrót, turlanie i ukłon po kolei.

## Trening i sztuczki w domu · wersja 107

W [pakietach 105–107](wdrozenie-107.md) trzy lekcje na dywanie rozliczają naukę w chwili udanego gestu. W Domu gracz może poprosić o dowolną z dziewięciu opanowanych komend, przypiąć trzy skróty i złożyć ruchy w scenki z Bobikiem. Formę przywraca ukończony ruch lub cała scenka. Oglądanie powitania jest bezpłatne i bez nagród. Opisane dalej losowanie i okno nagrody dotyczą starszych ćwiczeń.

[Wydanie 61 z 14 grudnia 2026](wdrozenie-59-61.md) dodaje wybór ulubionego miejsca i zmienia powrót, drzemkę oraz przejścia do zabaw. Aktualne zasady dolegliwości są w [opisie opieki](samopoczucie-i-dolegliwosci.md).

Wartości bazowe poniżej opisują prototyp z 15 listopada 2026. Są parametrami do dalszego sprawdzenia w rozgrywce. Ich źródłami są [NeedsSystem](../scripts/systems/needs_system.gd), [TrainingSystem](../scripts/systems/training_system.gd), [GameSession](../scripts/systems/game_session.gd) i [PetState](../scripts/model/pet_state.gd).

## Potrzeby

Wysoki wskaźnik oznacza zaspokojoną potrzebę. Zmiany zachodzą proporcjonalnie do czasu `delta`, a nie liczby klatek.

| Potrzeba | Klucz danych | Wartość początkowa | Pasywny spadek na godzinę |
|---|---|---:|---:|
| Sytość | `fullness` | 78 | 7 |
| Energia | `energy` | 76 | 5 |
| Czystość | `hygiene` | 85 | 3 |
| Zabawa | `play` | 58 | 7 |
| Bliskość | `contact` | 65 | `5 × (0,7 + 0,6 × sociability)` |

Pasywna aktualizacja ogranicza potrzeby do 15–100. Jednorazowe efekty czynności są ograniczane do 0–100, więc dolna granica pasywnej aktualizacji nie jest globalną walidacją każdej zmiany. Gra nie usuwa psa ani umiejętności przy niskich potrzebach.

Podczas nieobecności symulowane jest najwyżej 8 godzin. Zasady czasu i wznowienia opisuje [zapis danych](model-danych-i-zapis.md).

## Działania opiekuna

Karmienie, odpoczynek i zabawa zaczynają się od dojścia do przedmiotu. Pies idzie do miski, zanim dostanie sytość; do legowiska, zanim zacznie regenerować energię; goni toczącą się piłkę, zanim dostanie efekt zabawy. Po dojściu jedzenie i zabawa trwają 2 sekundy, a wtedy zaczyna się ich czas ponownego użycia. Animator kończy aktualne przejście przed zmianą klipu. Czesanie działa w miejscu przez 2 sekundy. Przejście aplikacji w tło anuluje niedokończone dojście bez naliczania efektów.

Ikony opieki w zakładce Dom i dotknięcia przedmiotów korzystają z reguł sesji. Przycisk „Pobaw się” otwiera listę pięciu gier w domu lub czterech na podwórku. Krótkie stuknięcie piłki w pokoju zachowuje prosty pościg opisany w tabeli. Głaskanie od razu reaguje na kolejne dotknięcie, również podczas zwykłego spaceru lub zaproszenia psa. Przyrost bliskości, zabawy, więzi oraz zdarzenie w historii są naliczane najwyżej raz na 4 sekundy. Sama reakcja nie wymaga czekania na ten licznik; trening, posiłek i sen nadal mają pierwszeństwo.

| Działanie | Klucz | Efekt | Ponowne użycie |
|---|---|---|---:|
| Jedzenie | `feed` | Sytość +22 | 10 s |
| Głaskanie | `pet` | Bliskość +18, zabawa +3, więź +0,6 | Reakcja od razu; efekty co 4 s |
| Zabawa | `play` | Zabawa +24, bliskość +8, energia −5, czystość −3 | 8 s |
| Czesanie | `clean` | Czystość +25, bliskość +5 | 12 s |
| Odpoczynek / budzenie | `rest` | Ustawia `resting` po dojściu do legowiska; budzenie kończy odpoczynek | Bez osobnego czasu ponownego użycia |

Pies sam przesypia około 18 godzin doby: noc 22–06 i drzemki między jednogodzinnymi oknami czuwania o 06, 09, 12, 15, 18 i 21 (godziny przesuwa istniejący rytm nawyków). W zaplanowanym śnie odzyskuje 13 energii na godzinę netto, a pozostałe potrzeby maleją z 35% zwykłego tempa. Pełna energia nie kończy snu; otwarcie aplikacji nie budzi psa. Po pobudce dymek pokazuje aktualne potrzeby. Ręczne obudzenie pozwala na dziesięć minut wspólnego czasu. Krótki dodatkowy odpoczynek w oknie czuwania zachowuje szybką regenerację 0,8 punktu na sekundę pomniejszoną o pasywny ubytek. Nieobecność nadal zmienia potrzeby najwyżej przez osiem godzin. Szczegóły: [cykl zachowań](cykl-zachowan.md).

Trening i wykonywana opieka chronią swoje czynności przed nakładaniem. Zaproszenia wynikające z potrzeb lub nawyków oraz zwykły spacer można od razu przerwać opieką, treningiem lub nowym celem na podłodze. Dotyczy to spaceru samodzielnego i zleconego przez gracza. Dojście do wybranej stacji oraz rozpoczęty trening pozostają chronione. Śpiącego psa trzeba obudzić przed opieką i treningiem. Przy problemie z odczytem zapisu zmiany stanu są zablokowane.

Przy sytości, zabawie lub czystości co najmniej 95 odpowiadająca opieka daje komunikat o zaspokojeniu potrzeby, bez dojścia, efektów ani wpisu do historii. Dotyczy to także zabawy przy koszu. Głaskanie nie ma takiego progu. Dotknięcie psa podczas jedzenia wyjaśnia, że właśnie je, i nie przerywa posiłku. Przy zbliżeniu piłka odsuwa się poza obszar łap.

## Dymek Glorii

W zakładce Dom, pod przyciskiem „Cały pokój”, znajduje się dymek z imieniem psa i krótkim tekstem w pierwszej osobie. To nakładka interfejsu: nie zmienia kadru, skali ani pozycji przedmiotów w pokoju.

Dymek najpierw opisuje trwającą czynność lub sen. Gdy pies jest wolny, wybiera najniższą potrzebę poniżej 40%. Energia poniżej 28% lub zmęczenie co najmniej 75 dają pierwszeństwo odpoczynkowi przed zabawą. Następne w kolejności jest aktywne zaproszenie psa, a przy zaspokojonych potrzebach — myśl zależna od nastroju, odkrytego dziwactwa albo wspomnienie rzeczywistego wydarzenia z albumu. Spokojna treść zmienia się co 45 sekund widoczności lub po zmianie kontekstu, np. zapisaniu nowego wspomnienia; zwykłe odświeżenie interfejsu jej nie losuje.

Przycisk uruchamia odpowiadającą opiekę, wybór zabawy, przyjęcie zaproszenia lub album. Podlega istniejącym regułom sesji i czasom oczekiwania; samo pokazanie dymka niczego nie nagradza. Zaproszenie ma też „Później”, a jego licznik odpowiedzi zatrzymuje się, gdy pilniejsza potrzeba zajmuje dymek. Dymek znika w treningu, albumie, dialogach, widoku całego pokoju i w tle aplikacji. Krótkie komunikaty po działaniach nadal pojawiają się przy psie.

## Zabawy dotykiem

W domu **Pobaw się** otwiera [cztery gry](wdrozenie-101.md). Kafelki zajmują stałe miejsca. Gloria może podpowiedzieć jedną zabawę na podstawie wspólnej historii lub zmęczenia. Przed startem i powtórką gra sprawdza sen, samopoczucie i potrzeby psa. Trwającą rundę można dokończyć.

| Zabawa | Co robisz | Wynik |
| --- | --- | --- |
| Sprytne kubki | Śledź ciastko z łapką, a w trudniejszych trybach również serduszko. Obserwuj zamiany i stuknij w kubek. Gloria może wykluczyć pusty kubek. | Trzy rundy, pięć poziomów. Gwiazdkę daje samodzielny sukces, serce oznacza trafienie z pomocą. Możesz obejrzeć trasę ciastka. |
| Przeciąganie liny | Przeciągnij kółko w prawo. Puść przy ukłonie. Można również stuknąć w uchwyt, a potem w planszę. | Pięć wymian. Pierwszą możesz powtarzać do skutku. Gra rozróżnia zbyt wczesną i spóźnioną reakcję. |
| Trop smakołyka | Wybierz poduszkę, dotknij „Pokaż trop” i powtarzaj po Glorii kolejne kroki. Na końcu wybierz „Brawo!”. | Trzy sekwencje po 2, 3 i 4 kroki. Wynik liczy tropy odtworzone bez pomocy przy pierwszym podejściu. |
| Skarpetki do pary! | Stukaj po kolei w dwie jednakowe skarpetki albo przeciągnij jedną na drugą. W drugim i trzecim koszu sprawdź też pyszczek Glorii. | Trzy kosze po 3, 4 i 5 par. Pomyłka lub podgląd przerywa serię. Zdobyte pary zostają w koszu. |

**Trudniejszy rewanż** przełącza kubki, linę lub skarpetki na kolejny tryb. Z trybu Mistrz można wrócić do spokojnej gry. Trzy podania i Psi freestyle są ukryte. Ich rekordy i wyuczone sztuczki pozostają dostępne dla przyszłych wersji.

Ukończona udana runda zwiększa zabawę o 18, bliskość o 6 i więź o 0,35, zużywając 3 energii i 1 czystości. Przyrosty mają wspólny odstęp **30 sekund**, zachowywany po restarcie. W tym czasie można grać dalej i poprawiać rekordy. W Tropie smakołyka runda kończy się dopiero po pochwale. Zamknięcie lub wstrzymanie aplikacji anuluje niedokończoną zabawę. Drugi palec nie przejmuje gestu.

W osobnej sekcji **Pobaw się → Bobik** znajdziesz [Piłkę przez tunel](wdrozenie-102.md). Po każdym z trzech podań pomóż Glorii odebrać piłkę wracającą od Bobika. Po partii możesz wybrać rewanż z ruchomym tunelem. Oba warianty zachowują osobne rekordy.

W domu w **Pobaw się → Bobik → [Razem na kocyk!](wdrozenie-104.md)** jeden gest przesuwa obie postacie. Celem jest jednoczesne zajęcie pól łapki i uszu. Bobik przeskakuje poduszki i korzysta z tunelu pod stolikami. Gloria pcha złotą poduszkę. Do otwarcia bramki oboje muszą jednocześnie stanąć na przypisanych guzikach. Wybierz **Plansze**, żeby wrócić do dowolnej zagadki lub zagrać w zagadkę dnia. Ukończenie zapisuje osobisty rekord, a najkrótsza droga daje gwiazdkę.

W tej samej sekcji wybierz [Łapka, tup, nuta](wdrozenie-103.md), żeby zagrać na bębenkach razem z Glorią i Bobikiem. Powtórz kolejność uderzeń. Trafienie w tempo daje dodatkową gwiazdkę. Po trzech rundach możesz ułożyć i zapisać własny rytm, a w Duecie odtworzyć go z przyjaciółmi po jednej nucie na zmianę.

Bezpośrednio w pokoju można nadal przeciągnąć piłkę i puścić ją po łuku. Poza piłką przeciągnięcie przesuwa kamerę. Na podwórku w menu **Pobaw się** znajdziesz **Frisbee**, **Tor na czas**, **Chowany z Bobikiem** i **[Hop w liście!](wdrozenie-99.md)**. Żeby zagrać w kubki albo przeciągnąć linę, wróć do pokoju i wybierz **Pobaw się**. Zapamiętany układ sztuczek otwiera **Trening → Pokaz**.

Gloria sama zaprasza do piłki, liny, szukania smakołyka lub bliskości i zapamiętuje reakcje. Zasady wyboru i odstępów opisuje [własna inicjatywa](osobowosc.md#własna-inicjatywa-i-pamięć-reakcji--etap-2).

## Stacje i oglądanie pokoju

Pokój ma rozmiar 1440 × 360 jednostek świata, a ruch pozostaje boczny w pasie głębokości 42 jednostek. Kamerę można przesunąć palcem lub myszą; przeciąganie nie uruchamia głaskania ani chodzenia. „Cały pokój” pokazuje wszystkie stacje naraz; dotknięcie miejsca na panoramie przybliża ten fragment bez uruchamiania czynności. „Do pieska” przywraca śledzenie. Podczas głaskania i treningu kamera przybliża psa, potem wraca do skali pokoju.

| Stacja | Reakcja | Efekt działania gracza |
|---|---|---|
| Legowisko | Dojście i sen | Regeneracja energii według zasad drzemki |
| Miska | Jedzenie / prośba przy głodzie | Sytość +22 |
| Piłka | Toczenie, pościg, ukłon | Standardowy efekt zabawy |
| Kosz z zabawkami | Ukłon i zaproszenie do zabawy | Zabawa +6, bliskość +2 |
| Okno | Zaciekawienie i obserwacja | Zabawa +3 |
| Drzwi | Nasłuchiwanie / szczeknięcie | Bliskość +3 |

Kosz, okno i drzwi mają 30 sekund przerwy między efektami gracza. Samodzielne wizyty pokazują zachowanie bez automatycznego naliczania tych efektów. To pierwsza scena z sześcioma stacjami; woda, nowe potrzeby oraz odblokowywanie przedmiotów nie zostały dodane do obecnego schematu danych.

## Temperament i zachowania samodzielne

Przy tworzeniu psa każda cecha jest losowana w zakresie 0,25–0,85 na podstawie zapisanego ziarna. Wczytanie korzysta z zapisanych wartości, zamiast losować je ponownie. Cechy powoli zmieniają się pod wpływem opieki, a powtarzane wzorce stają się nawykami; reguły opisuje [osobowość i nawyki](osobowosc.md).

| Cecha | Wpływ |
|---|---|
| `curiosity` — ciekawość | Szansa rozpoczęcia spaceru podczas decyzji o samodzielnej aktywności |
| `patience` — cierpliwość | Czas reakcji podczas ćwiczenia oraz długość okna nagrody |
| `sociability` — towarzyskość | Tempo spadku zaspokojenia potrzeby bliskości |
| `sensitivity` — wrażliwość | Siła rozproszenia powodowanego zmęczeniem przy samodzielnej próbie |

Osobno losowana jest ulubiona nagroda: `treat`, `praise` albo `play`. Preferencja nie zmienia się w obecnej wersji. Interfejs ujawnia ją dopiero po poprawnej próbie nagrodzonej tym sposobem; `favorite_reward` w `milestones` zachowuje odkrycie po restarcie i wyróżnia właściwy przycisk nagrody.

Pierwsza decyzja o samodzielnej aktywności następuje po 8 sekundach bezczynności, kolejne co 9–15 sekund bezczynności. Gdy energia jest poniżej 28, pies idzie do legowiska i zasypia. Przy sytości poniżej 30 podchodzi do miski i szczeka; przy zabawie poniżej 30 podchodzi do piłki, trąca ją i robi ukłon. Każde z tych dwóch zaproszeń ma 60 sekund przerwy, bez samodzielnego naliczania jedzenia lub zabawy. Po pilnych potrzebach może wystawić nowe zaproszenie zgodnie z zasadami pamięci reakcji. Gdy nie ma okazji do takiej propozycji, wybiera nawyk lub eksplorację zależnie od ciekawości: podejście do okna/drzwi albo spacer w świecie. Nawyk Łobuziak prowadzi do kosza z zabawkami. Te decyzje nie przerywają opieki ani treningu.

## Warunki rozpoczęcia klasycznej próby

Trening wymaga obudzonego psa, energii co najmniej 25, sytości co najmniej 25 i zmęczenia poniżej 75. Nie może jednocześnie trwać inna próba ani czynność. Podanie łapy wymaga dodatkowo opanowania siadu na poziomie co najmniej 25%.

| Komenda | Identyfikator | Prezentacja udanej próby |
|---|---|---|
| Przyjdź | `come` | Chód około 150 jednostek od aktualnej pozycji w świecie, z ograniczeniem do pasa podłogi |
| Siad | `sit` | Przejście do siadu |
| Podaj łapę | `paw` | Przejście do siadu, jeśli potrzebne, i `give_paw` |

Każda zaakceptowana próba zwiększa `attempts`, dodaje 12 punktów zmęczenia i odejmuje 2 punkty energii. Dotyczy to także próby później nieudanej lub przerwanej. Samo rozpoczęcie nie zwiększa opanowania.

## Wynik i czas klasycznej próby

Naprowadzanie gestem gwarantuje poprawne wykonanie po spełnieniu warunków rozpoczęcia. Samodzielna próba jest losowa. Szansa jest wyliczana ze stanu sprzed doliczenia kosztu bieżącej próby:

```text
rozproszenie = fatigue × (0.0008 + sensitivity × 0.0012)
szansa = clamp(0.16 + mastery × 0.007 + min(bond, 100) × 0.001 − rozproszenie, 0.12, 0.96)
```

`mastery`, `min(bond, 100)` i `fatigue` mają skalę 0–100 w tym wzorze, a `sensitivity` 0–1. Przykład: opanowanie 50, więź 20, zmęczenie 20 i wrażliwość 0,5 dają szansę 50,2%. Nawet 100% opanowania nie oznacza wykonania przy każdej samodzielnej próbie.

Minimalny czas reakcji wynosi `2 + (1 − patience) × 0,4` sekundy; dla łapy bazą jest 2,8 zamiast 2. Gra czeka także na zakończenie animacji, a przy przywołaniu na dotarcie do celu. Dłuższa animacja nie zużywa wcześniej okna nagrody.

Fazy treningu to `idle` → `attempt` → `reward` → `idle`. Niewykonanie komendy wraca bezpośrednio z `attempt` do `idle`. Nieudana próba pokazuje zaciekawienie zamiast właściwej sztuczki. Wstrzymanie aplikacji anuluje bieżącą próbę.

## Nagrody i postęp

Po udanej próbie okno nagrody trwa `2,7 + patience × 0,7` sekundy. Można nagrodzić tylko raz, w fazie `reward`. Zbyt wczesne, późne lub powtórzone kliknięcie nie nalicza postępu. Niewykorzystana okazja wygasa bez zmiany opanowania.

| Sposób próby | Zwykła nagroda | Ulubiona nagroda |
|---|---:|---:|
| Z naprowadzaniem | Opanowanie +8, więź +1 | Opanowanie +10, więź +1,5 |
| Samodzielnie | Opanowanie +12, więź +1 | Opanowanie +14, więź +1,5 |

Smakołyk dodatkowo zwiększa sytość o 2, pochwała bliskość o 4, a zabawa potrzebę zabawy o 4. Opanowanie jest ograniczone do 100. Więź rośnie także powyżej 100; jej wpływ na szansę samodzielnej komendy jest ograniczony do 100. Udana nagroda zwiększa licznik `successes`; jest to licznik **nagrodzonych prób**, nie wszystkich poprawnych ruchów psa.

Interfejs opisuje opanowanie jako „Poznaje gest” poniżej 25%, „Ćwiczy z Tobą” od 25% do wartości poniżej 75% oraz „Coraz pewniej” od 75%. Pierwsza nagrodzona próba i przekroczenie 75% dodają jednorazowe wspomnienia.

## Zmęczenie i więź

Zmęczenie rozpoczyna się od 0 i spada o 0,08 punktu na sekundę, a podczas odpoczynku o 0,35. Przy przeliczaniu nieobecności używane są te same stawki na sekundę, z ograniczeniem czasu do 8 godzin. Wskaźnik „Skupienie” w interfejsie wynosi `100 − fatigue`.

Więź zaczyna się od 12. Rosną ją głaskanie i nagrody; obecna wersja nie zmniejsza więzi za nieobecność. Zmęczenie nie usuwa zdobytych umiejętności.

## Polecenia tekstowe i wspomnienia

[LocalCommands](../scripts/services/local_commands.gd) ignoruje wielkość liter, usuwa zewnętrzne białe znaki, polskie znaki diakrytyczne oraz znaki `! ? . ,`. Potem porównuje cały zwrot ze słownikiem:

| Komenda | Rozpoznawane zwroty |
|---|---|
| Przyjdź | przyjdź, do mnie, chodź, chodź tutaj |
| Siad | siad, usiądź, siadaj |
| Podaj łapę | łapa, daj łapę, podaj łapę |

Wpisanie zwrotu uruchamia samodzielną próbę z tymi samymi warunkami co przycisk. Dłuższa swobodna wypowiedź, np. „proszę, usiądź obok mnie”, nie jest obecnie interpretowana.

Dziennik obejmuje powitanie, pierwsze czynności opieki, pierwsze nagrodzone próby i osiągnięcia 75%. Zachowuje do 200 trwałych osiągnięć i 10 najnowszych wpisów powtarzalnych, we wspólnym porządku od najnowszego. Identyfikatory w `milestones` zapobiegają duplikatom i chronią wspomnienia przed wyparciem przez relacje z nieobecności.

## Rozwój sztuczek — 17 listopada 2026

Lista sztuczek pokazuje opanowanie, odznakę „Umiem!” oraz wymagania odblokowania. Przyjdź i Siad są dostępne od początku; Podaj łapę nadal wymaga 25% siadu. Leżeć odblokowuje się po 100% siadu, Ukłon po 100% leżenia, a Głos po 100% podania łapy. Wcześniej ćwiczone komendy pozostają dostępne.

Pierwsze przekroczenie 100% wyświetla gratulacje i kolejne odblokowanie oraz zapisuje trwałe wspomnienie. Powtórzenia nie uruchamiają ponownie celebracji. Starsze sztuczki na 100% od razu mają odznakę i odblokowują następne. Nowe komendy korzystają z istniejących animacji i zasad nagradzania; minigry pozostają następnym etapem.

Zapis v6 uzupełnia trzy nowe komendy zerowym postępem, zachowuje dotychczasowe dane i archiwizuje starszy plik przed aktualizacją. Adapter widgetu obsługuje v4, v5 i v6.

## Gesty i propozycje treningu — etap 2

„Zostań” odblokowuje się po 100% siadu. W treningu z podpowiedzią „Leżeć” wymaga przeciągnięcia smakołyka w dół po torze, a „Zostań” przytrzymania koła przez dwie sekundy i puszczenia w kolejnej sekundzie. Poprawny gest rozpoczyna gwarantowane wykonanie komendy; potem gracz nagradza psa w dotychczasowym oknie. Bez podpowiedzi pozostaje klasyczna próba zależna od opanowania. Pozostałe komendy zachowują wcześniejsze sterowanie.

Pomyłka, drugi palec, wyjście poza tor, zamknięcie okna lub przejście w tło nie przyznają postępu. Energia i zmęczenie są naliczane dopiero po poprawnym geście, przy faktycznym rozpoczęciu próby. Okno można zamknąć przyciskiem „Wróć”. Utrata skupienia anuluje gest.

„Na dziś” pokazuje do trzech dostępnych komend, wybranych według lokalnej daty i aktualnych odblokowań. Początkowo były to wyłącznie propozycje; poprawka v9 opisana poniżej dodaje trwałe wykonanie, serię i nagrodę. Nowe sprite’y nie były potrzebne: Leżeć używa `lie_down`, a Zostań przejścia do siadu i siedzącej pozy.

Zapis v7 dodaje komendę `stay` bez zmiany wcześniejszych postępów; widget przyjmuje także v7. Testy: `tests/test_training_gesture.gd` i `tests/ui_training.gd`.

## Podwórko — etap 3, 17 listopada 2026

Przycisk Podwórko w Domu lub dotknięcie drzwi otwiera osobną scenerię w tym samym przewijanym świecie. Przycisk Dom przywraca wnętrze. Pies musi być obudzony; wejście nie przerywa trwającego treningu ani opieki. Powrót może anulować rozpoczęte szukanie lub pościg bez przyznawania nagrody. Karmienie, czesanie i odpoczynek z przycisków najpierw przywracają wnętrze. Po ponownym uruchomieniu gra otwiera dom.

Na zewnątrz przeciągnięcie piłki wyznacza rzut, a dotknięcie piłki daje krótki rzut. Przycisk **Pobaw się** otwiera menu również na podwórku. Pościg korzysta z nowej animacji `run` i większej prędkości. Dopiero dotarcie do piłki kończy rundę; nagrody zachowują dotychczasowy wspólny odstęp 30 sekund. Pies nadal może chodzić do wskazanego miejsca i samodzielnie spacerować.

Węsz i szukaj prowadzi kolejno do trzech krzaków. Po dojściu pies węszy przez trzy sekundy (`sniff`). Pierwsze odkrycia — Gładki kamyk, Złoty liść, Ulubiony patyk — trafiają jako trwałe wspomnienia do Albumu. Każdy pierwszy skarb daje +5 zabawy i kosztuje 2 energii; powtórki nie dublują wpisów ani efektów. Przerwanie lub wstrzymanie aplikacji nie daje znaleziska. Węszenie wymaga co najmniej 25 energii.

Kolekcja używa istniejących `milestones` i `journal`, więc etap 3 nie zmienia formatu zapisu v7. Dotychczasowe umiejętności, osobowość i historia pozostają bez zmian. Nowe pliki: `sheets/yard-run-sniff-v1.png` oraz opis promptu w `assets/sprites/puppy/pixel/YARD-GENERATION.md`. Pakiet ma teraz 24 klipy / 150 klatek. Tło podwórka jest rysowane na istniejącej siatce pokoju. Brudzenie i kąpiel pozostają kolejnym etapem.

Test integracyjny podwórka: `tests/ui_yard.gd` (syntetyczny zapis w /tmp). Obejmuje anulowanie przed dotarciem, wszystkie znaleziska, brak duplikatów, bieg za piłką, powrót do domu i odczyt zachowanych umiejętności oraz kolekcji.

## Łazienka i kąpiel · aktualizacja w wersji 64

Gdy pies jest gotowy, w Domu i na podwórku pojawia się skrót **Kąpiel**. Podczas snu, przy czystej sierści, niskiej energii albo małej sytości w Domu znajdziesz **Pielęgnację** z wyjaśnieniem i progami. Nadal można używać **Wyczesz**. Trwająca opieka, trening, węszenie i zabawa muszą się najpierw zakończyć. Kąpiel pokazuje pieska w wannie i trzy oznaczone obszary sierści. Gracz przesuwa gąbkę po wszystkich obszarach, potem prysznic, a następnie ręcznik. Wypełnienie wszystkich trzech obszarów i puszczenie palca przełącza etap. Samo trzymanie palca oraz drugi palec nie naliczają ruchów.

Po wycieraniu i udanym zapisie czystość rośnie o 45 punktów do maksymalnie 100%, energia spada o 5, a sytość o 2. Pies dostaje jednorazowe wspomnienie „Pierwsza kąpiel”, otrzepuje się i merda ogonem. Powtarzanie kąpieli nie dodaje punktów więzi. Jeśli zapis się nie uda, gra przywraca wcześniejsze wartości i pozwala ponowić zapis bez powtarzania gestów. Zamknięcie łazienki lub przejście aplikacji w tło anuluje nieukończoną kąpiel bez poprawy czystości. Kolejne wejście zaczyna od namydlania. Postęp gestów jest chwilowy; umiejętności, znaleziska, tożsamość i historia psa pozostają zachowane.

Każde ukończone węszenie na podwórku obniża czystość o 8. Nagrodzona runda piłki na podwórku kosztuje dodatkowe 9 punktów czystości oprócz dotychczasowego kosztu zabawy; obowiązuje wspólny limit nagród co 30 sekund. Niedokończone aktywności nie naliczają brudu. Widoczny brud narasta poniżej 80% czystości jako warstwa koloru na nieprzezroczystej sylwetce, bez modyfikowania arkuszy. Czesanie nadal pozostaje szybką pielęgnacją.

[Wnętrze Japandi](../assets/art/bath/README.md) ma osobne warianty na dzień i na spokojne pory dnia. Piana przyrasta w umytych miejscach, znika pod prysznicem, a po spuszczeniu wody ręcznik osusza pozostałe krople. Brud wynika z `needs.hygiene`, a pierwsza kąpiel trafia do `milestones` i `journal`. W wersji 63 format zapisu pozostaje v19. [Źródło animacji otrzepywania](../assets/sprites/puppy/pixel/BATH-GENERATION.md).

Weryfikacja: `tests/test_bath.gd` sprawdza wejście, anulowanie i wiele palców; `tests/ui_bath.gd` sprawdza pełny cykl, duplikaty, przerwania, brudzenie, zapis i wąski ekran. Próby używają własnych danych w /tmp. Dotyk na fizycznym iPhonie pozostaje do sprawdzenia po instalacji.

## Kolejne sztuczki, zdjęcia i dekoracje — etap 5, 17 listopada 2026

„Kręć się” (`spin`) odblokowuje się po 100% ukłonu, a „Turlaj się” (`roll`) po 100% leżenia. Korzystają z nowych animacji oraz dotychczasowych zasad prób i nagradzania. Nagroda czeka na ukończenie ruchu. Lista dziewięciu sztuczek przewija się na telefonie. Polecenia tekstowe rozpoznają także „kręć się”, „obrót”, „turlaj się” i „turlaj”.

Foto w nagłówku zapisuje bieżący kadr domu lub podwórka bez przycisków UI. Można najpierw ustawić kamerę, również widok całego pokoju. Album pokazuje miniatury, podpis z imieniem i miejscem, datę oraz przycisk otwarcia zdjęcia. Zrób zdjęcie w Albumie wraca do widoku domu i wykonuje kadr. To zdjęcia sceny gry, bez dostępu do aparatu urządzenia. Na tym etapie nie ma fotografowania łazienki ani eksportu do systemowej galerii.

Fotografie są lokalnymi PNG w `photos/` obok zapisu psa. Album mieści 24 zdjęcia i po zapełnieniu nie zastępuje starszych. Usuwanie zdjęć i udostępnianie nie są jeszcze dostępne. Brakujący plik pokazuje komunikat w miejscu miniatury bez blokowania odczytu psa. Kopia bezpieczeństwa kolekcji wymaga zachowania całego katalogu danych, nie tylko pet.json. Metadane są dodawane po udanym zapisie PNG; nieudany zapis danych wycofuje nowy wpis i jego plik.

Dekoracje są dostępne z Albumu i Ustawień. Dywan z łapką jest dostępny od początku, słonecznik po pierwszym znalezisku (`yard_find_0`), a półka z trofeum po dowolnej sztuczce opanowanej na 100%. Każdą można ustawić lub schować. Mają stałe miejsca w pokoju, nie zmieniają potrzeb, ruchu ani podwórka. Wybór zapisuje się razem z psem; po błędzie zapisu wraca poprzedni wybór.

Zapis v8 dodaje `photos`, `decor`, `spin` i `roll`. Migracja starszych wersji zachowuje istniejące pola, umiejętności, tożsamość, kąpiel i znaleziska oraz chroni oryginalny plik kopią wersjonowaną. Widget akceptuje v8. Nowe zdjęcia mają walidowane identyfikatory zamiast dowolnych ścieżek. Pakiet animacji ma 27 klipów / 166 klatek. Grafiki i prompty: `assets/sprites/puppy/pixel/STAGE5-GENERATION.md`.

Weryfikacja: `tests/test_keepsakes.gd` (migracja rzeczywistego pliku v7, odblokowania, zapis zdjęć, walidacja ścieżek, limit albumu i tryb tylko do odczytu), `tests/ui_keepsakes.gd` (obie sztuczki, dekoracje, kadry domu/podwórka, Album i układ 320×640). Dane testowe są odizolowane w /tmp. Fizyczny iPhone wymaga osobnej instalacji i sprawdzenia.


## Poprawki po przeglądzie — 17 listopada 2026, lokalny zapis v9

Opanowanie sztuczki pozostaje trwałe: osiągnięte 100%, wspomnienia i odblokowania nie znikają. Osobna **forma** każdej sztuczki wynosi 50–100%. Po pełnym dniu bez jej nagrodzonego wykonania spada o 10 punktów; udana, nagrodzona próba przywraca 25 punktów (maksymalnie 100%). Dzień pierwszego uruchomienia po aktualizacji jest okresem ochronnym. Przy formie 50% czas na nagrodę jest o 20% krótszy niż przy 100%; nie dodajemy losowych porażek do poprawnych gestów.

„Na dziś” utrwala do trzech dostępnych sztuczek na cały lokalny dzień. Nowe odblokowanie nie zmienia rozpoczętej listy. Wykonane pozycje są oznaczone, a ukończenie całej listy daje raz dziennie +2 więzi i dzień serii. Pominięcie dnia zeruje serię, zachowując łączną liczbę ukończonych dni. Ponowne uruchomienie, powtórzenie nagrody i cofnięcie zegara nie odnawiają dziennego bonusu. Sama próba bez poprawnej nagrody nie zalicza ćwiczenia. Początkujący pies może mieć tylko dwie dostępne komendy, więc lista nie wymaga zablokowanej sztuczki.

Noc, zgodna z indywidualnym rytmem psa, blokuje wejście na podwórko komunikatem „Za ciemno, pora spać”. Jeśli noc zastanie psa na zewnątrz, po 30 sekundach bezczynności wraca do domu i idzie spać. Trwająca zabawa i węszenie mogą się zakończyć; dotyk gracza odnawia czas bezczynności. Limit dojścia 90 sekund oraz podążanie za oglądanym miejscem działają także na podwórku. Komunikat spaceru mówi teraz o podwórku, nie pokoju.

`practice` jest jedynym nowym polem schematu v9. Migracja v8 zachowuje wszystkie wcześniejsze pola i tworzy `pet.json.v8`; starsze kopie, w tym `pet.json.v5`, pozostają. Widget odczytuje v9. Wersje v6 i v7 są zachowane jako pośrednie formaty rozwojowe. Build 15 nie odczytuje v8 ani v9, a build 16 nie odczytuje v9 — powrót wymaga odpowiedniej kopii starszego zapisu, nie samej instalacji aplikacji. Test migracji na roboczej kopii rzeczywistego zapisu Glorii v8 potwierdził zachowanie wszystkich istniejących pól. Telefon nie został zaktualizowany w ramach tych poprawek.

Naprawiony `test_life` porównuje trzy umiejętności istniejące w wejściowym v2, dzięki czemu wykonuje ponownie wszystkie 46 sprawdzeń. `test_practice` obejmuje spadek i odzyskiwanie formy, serie, bonus tylko raz, restart, cofnięcie zegara, wygaśnięcie próby i migrację v8. `test_rhythm` oraz `ui_yard` sprawdzają blokadę wejścia, powrót, odtworzenie wnętrza i rzeczywistą animację snu.

### Kolejna rozbudowa podwórka — propozycja, jeszcze niewdrożona

Stałe miejsca: polana do aportu, krzaki do chowanego, ogródek, piaskownica i płot. Proponowana kolejność: aport z zamachem i rekordem, chowany, ogródek rosnący w czasie rzeczywistym, dobrowolne wyjście na potrzebę. Następnie kopanie z nową animacją i kolekcją. Trening na trawie powinien korzystać ze wspólnej formy i dziennej listy. Bańki, goście, kałuże, tor przeszkód i pory roku pozostają dalszymi rozszerzeniami. Aktualne poprawki nie dodają tych aktywności.

Otwarte uwagi: gesty tylko dla Leżeć i Zostań; balans kosztu kąpieli względem czesania; brud od pasywnego spadku higieny i ocena migotania plam na telefonie; usuwanie zdjęć po zapełnieniu 24 miejsc.

Wynik lokalnej regresji po poprawkach: logika 120, powroty 46, rytm 135, forma/trening dnia 29, zabawa 94, dźwięk 33, towarzysz 23, przypomnienia 10, sprite’y 38 — bez błędów. Zestawy kąpieli, gestów i pamiątek również przechodzą. Interfejs: główny 241, dymki 786, przypomnienia 52, towarzysz 34, zabawa 30, rytm 17 oraz osobne zestawy treningu, kąpieli, pamiątek i podwórka — bez błędów. Widget: 1526 sprawdzeń, 252 projekcje zgodne z Godotem. Sprawdzono obrazy panelu treningu; nowe poprawki nie były jeszcze testowane na fizycznym iPhonie.


## Stałe miejsca i aport z zamachem — 17 listopada 2026

Podwórko ma pięć stałych punktów: furtkę **Dom**, polanę **Aport** i trzy ponumerowane krzaki. Furtka przywraca wnętrze, polana skupia kamerę na piłce, a krzak rozpoczyna węszenie dokładnie w wybranym miejscu. Zachowano dotychczasowe trzy znaleziska oraz przycisk Węsz, który prowadzi do kolejnego nieodkrytego skarbu. Punkty mają ikony i etykiety; podgląd całego podwórka pokazuje kompaktowe przyciski o polu dotyku 44×44, także na ekranie 320 punktów. Furtka i chorągiewki polany są rysowane w istniejącym stylu pixel art. Używane są dotychczasowe animacje biegu i zabawy — nie potrzeba nowych sprite’ów.

Przeciągnięcie piłki wyznacza kierunek i siłę rzutu. Podgląd pokazuje tor, procent siły i planowaną odległość. Długość ruchu jest przeliczana na świat gry z uwzględnieniem przybliżenia, z limitem 600 jednostek świata; płytka głębia sceny ogranicza pionowy kierunek do trawnika. Jednostka wyniku „m” to umowna skala gry: 100 jednostek świata. Krótkie dotknięcie piłki nadal wykonuje prosty rzut. Anulowanie gestu nie rzuca piłki, a drugi palec nie przejmuje zamachu.

Po dobiegnięciu pieska pojawia się złoty pierścień i komunikat nad przyciskami opieki. Przez 0,85 s można dotknąć psa, otrzymując **+1 więzi** ponad zwykłą nagrodę za zabawę. Premia podlega temu samemu limitowi nagród co pozostałe zabawy: raz na 30 sekund. Bez trafionego dotknięcia pies kończy aport bez premii. Wielokrotne dotknięcia i spóźnione potwierdzenia dojścia nie powielają nagrody.

Rekord mierzy rzeczywistą odległość od miejsca piłki do ograniczonego krawędziami trawnika celu. Aktualizuje się dopiero po ukończeniu rundy, także gdy gracz nie trafił w okno premii. Krótszy rzut go nie obniża; wyjście, przejście w tło i przekroczenie limitu dojścia nie przyznają wyniku za przerwaną rundę. Rekord jest stale widoczny nad opieką na podwórku.

Zapis **v10** dodaje wyłącznie `yard_record`. Migracja zachowuje istniejące pola, w tym formę, listę dnia, sztuczki, fotografie i kolekcje, oraz zabezpiecza oryginał plikiem `.v8` lub `.v9` odpowiednio do wersji wejściowej. Widget akceptuje v10. Migracja roboczej kopii rzeczywistego zapisu Glorii v8 zachowała wszystkie 23 poprzednie pola; raport `exports/ios-stage5-v16/migration-v10-yard.json`. Aktualizacja nie została jeszcze zainstalowana na telefonie.

Weryfikacja: 30 sprawdzeń `test_yard_fetch`, rozszerzony `ui_yard` (rzeczywisty gest i dotknięcie, zapis wyniku, drugi palec, anulowanie, lokalizacja krzaków, wszystkie punkty na wąskim ekranie i nocny sen). Regresja logiki, głównego UI (241), dymków (786), rytmu, zabaw, kąpieli i pamiątek przechodzi; widget: 1526 sprawdzeń i 252 zgodne projekcje. Ręczny test dotyku na fizycznym iPhonie pozostaje przed kolejnym wydaniem. Chowany, ogródek, potrzeby fizjologiczne, kopanie i uciekanie z piłką pozostają poza tą zmianą.

![Stałe miejsca na podwórku](images/podworko-miejsca.png)

![Okno premii za złapanie](images/aport-zlapanie.png)


## Chowany na podwórku — 17 listopada 2026

Przycisk **Krzaki** otwiera trzy możliwości: dotychczasowe węszenie za skarbami, **Schowaj smakołyk** i **Znajdź pieska po ogonie**. Bez aktywnej zabawy dotknięcie etykiety krzaka nadal prowadzi do zwykłego węszenia. W czasie chowanego te same trzy miejsca służą do schowania smakołyka lub wskazania kryjówki psa. Przycisk Krzaki zmienia się wtedy w **Przerwij**.

**Smakołyk:** gracz wybiera jeden z trzech krzaków, wskazując jego etykietę albo sam krzak w widoku podwórka. Pies czeka podczas wyboru. Po schowaniu rusza sprawdzać krzaki w losowej kolejności, fizycznie dochodzi do każdego i węszy przez dwie sekundy. W błędnym miejscu rusza dalej; w prawidłowym kończy rundę i cieszy się. Nie można przenieść smakołyka w trakcie szukania. Samo rozpoczęcie ani dotarcie bez węszenia nie daje nagrody.

**Piesek:** na początku znika cała sylwetka wraz z cieniem. Po krótkiej chwili z jednego krzaka wystaje machający ogon w kolorach psa, narysowany na tej samej siatce pixel art. Kamera zaczyna zawsze w środkowej części podwórka, przy zwykłym przybliżeniu — nie wskazuje losowej kryjówki. Gracz przesuwa widok i dotyka krzaka z ogonem. Błędny wybór daje wskazówkę bez kary. Prawidłowy odsłania psa przy właściwym krzaku i kończy rundę. Dymki, przyrosty potrzeb oraz przycisk Do pieska nie wskazują ukrytej sylwetki.

Pierwsze ukończenie każdego wariantu zapisuje osobne wspomnienie w Albumie. Udana runda daje +12 zabawy, +6 kontaktu i +0,5 więzi, kosztuje 2 energii; nagrody podlegają wspólnemu limitowi raz na 30 sekund, również z aportem. Ponowne ukończenie podczas tego limitu nadal kończy zabawę, ale nie powiela punktów. W tej wersji nie ma osobnego poziomu węchu, zużywania zapasu smakołyków ani nowych losowych znalezisk.

Rundę można przerwać przyciskiem lub wyjściem do domu. Przejście aplikacji w tło przywraca psa i anuluje chowanego bez nagrody. Limit rundy wynosi 120 sekund; porzucona zabawa nie blokuje bez końca nocnego powrotu. W nocy nie można rozpoczynać nowej rundy.

Format zapisu pozostaje **v10**. Stan bieżącej rundy jest chwilowy, a wspomnienia korzystają z istniejącego Albumu. Sztuczki, dzienna forma i wykonanie listy, rekord aportu, fotografie, dekoracje i stare znaleziska pozostają zachowane. Nie instalowano aktualizacji na iPhonie.

Weryfikacja: `test_yard_hide` **62/62** (kolejność szukania, dojścia i węszenie, złe wybory, nagroda tylko raz, wspólny limit, przerwania, noc i zapis wcześniejszych postępów); `ui_yard_hide` **33/33** (menu, obie rundy, widoczność i ruch ogona, dotyk faktycznego krzaka, układy 390 i 320 punktów, tło i rzeczywisty ponowny odczyt). Przechodzą także testy logiki gry, treningu, aportu oraz zestawy interfejsu, w tym główny 241, dymki 786 i podwórko 44. Dotyk na fizycznym telefonie wymaga osobnego sprawdzenia.

![Chowany — wybór zabawy](images/chowany-menu.png)

![Szukanie smakołyka](images/chowany-smakolyk.png)

![Ogon zdradzający kryjówkę](images/chowany-ogon.png)

## Stabilizacja formy i aportu — wdrożenie po audycie

Ta sekcja zastępuje wcześniejsze parametry formy i więzi z aportu. Forma obniża się wyłącznie dla sztuczek opanowanych na 100%; jeszcze uczone i zablokowane mają efektywną formę 100. Nowo opanowana sztuczka zaczyna od pełnej formy. Lista dnia priorytetyzuje najniższą formę, potem najdłuższą przerwę, z deterministycznym rozstrzyganiem remisów. Wykonywanie całej listy przez 28 dni utrzymało wszystkie dziewięć opanowanych sztuczek na poziomie co najmniej 80%. Trwająca lista i wykonane pozycje pozostają stabilne do następnego dnia.

Forma nie skraca już okna nagrody. Mnoży dotychczasową szansę wykonania bez podpowiedzi przez `0.5 + 0.5 * forma/100`: przy formie 50% pozostaje 75% bazowej szansy. Poprawne ćwiczenie z podpowiedzią nadal gwarantuje wykonanie. Niepowodzenie mówi „Hmm, jak to szło? Spróbuj z podpowiedzią”. Powtórka opanowanej sztuczki pokazuje faktyczny przyrost formy oraz licznik dnia, zamiast „+0 Siad”.

Aport na podwórku daje dziennie maksymalnie trzy bazowe przyrosty więzi po 0,35 oraz trzy premie za precyzyjny chwyt po 1: razem najwyżej 4,05. Liczniki są osobne: wykorzystanie nagród bazowych nie blokuje późniejszego zdobycia niewykorzystanej premii za chwyt. Nadal obowiązuje wspólny odstęp 30 sekund; chwyt w okresie odpoczynku nie zużywa dziennej premii. Kolejne rundy zachowują zabawę, reakcję psa i rekord. Cofnięcie dnia nie odnawia budżetu. Inne zabawy zachowują dotychczasowe zasady — limit 4,05 dotyczy aportu na podwórku, nie całej dziennej więzi.

Trwały licznik `fetch_rewards` wprowadza schemat **v11**. Zachowano migrację istniejących v10 i odczyt v1–v11; widget obsługuje v4–v11. Uzupełniana jest wyłącznie nowa struktura, a źródło pozostaje w wersjonowanej kopii. Robocza kopia zapisu Glorii v8 została przetestowana przez migrację, zapis i ponowny odczyt: wszystkie 23 wcześniejsze pola pozostały identyczne. Telefon nie był aktualizowany.

Weryfikacja: 16 zestawów logiki i 11 interfejsu przechodzi, nowy `test_balance` zawiera 64 sprawdzenia (w tym 28 dni, nowo opanowaną sztuczkę, 20 kwalifikujących się nagród, limit w rzeczywistej ścieżce zakończenia aportu, restart, cofnięcie daty i migrację v10). Testy kwalifikujących się nagród sprawdzają budżet bez czekania 10 minut; nie są pomiarem dziesięciominutowej sesji gracza. Widget: 1526 sprawdzeń, 252 zgodne projekcje. Obejrzano komunikat treningu na 320 px.


## Pozostałe poprawki stabilizacyjne — build 17

Zmęczenie poniżej 28 energii powoduje powrót z podwórka do domu i podejście do legowiska. Trwająca zabawa kończy się najpierw; bezczynny pies nie czeka na noc. Dotarcie do legowiska uruchamia odpoczynek.

W Albumie dotknięcie miniatury otwiera zdjęcie. **Usuń z Albumu** pojawia się w podglądzie, również przy brakującym pliku. **Zachowaj** wraca do podglądu. Dopiero **Usuń wpis** i udany zapis zwalniają miejsce w limicie 24 zdjęć. W razie błędu wpis wraca. Plik PNG pozostaje w danych aplikacji dla kopii `.bak` i `.vN`. Pozostałe zdjęcia i postępy psa są zachowane.

Kąpiel wymaga co najmniej 35 energii i 30 sytości oraz czystości poniżej 80. Czystszemu psu wystarcza czesanie. Dopiero pełne namydlenie, spłukanie i wytarcie dodaje 45 czystości (do limitu 100), odejmuje 5 energii i 2 sytości. Anulowanie nie daje efektów ani kosztów, a powtórne potwierdzenie nie nalicza ich drugi raz. Widoczny brud nadal jest wyliczany z higieny; osobne trwałe pole błota nie zostało dodane.

Na wąskim ekranie podpisy ikon mieszczą się we własnych polach przez dopasowanie rozmiaru tekstu. Podgląd całego podwórka wypełnia dostępną wysokość tłem nieba i trawnika, zachowując proporcje świata oraz dostęp do wszystkich miejsc. Nie rozciąga grafiki ani psa w pionie.

Zapis pozostaje v11. Nowy `test_stabilization` przechodzi 17 sprawdzeń; zestawy UI obejmują rzeczywiste ukończenie kąpieli i anulowanie/potwierdzenie usunięcia fotografii. Świeża kopia Documents Glorii z telefonu została sprawdzona przez migrację v8 → v11, zapis i odczyt — wszystkie 23 wcześniejsze pola zachowano.


## Ogródek i wyjście na potrzebę — po buildzie 17

Decyzją użytkownika wdrażane bez oczekiwania na koniec tygodnia testów. Osobny `YardRoutines` przechowuje reguły obu czynności; sesja obsługuje dojście, krótką pauzę i powrót do zwykłych aktywności. Nowe miejsca są dostępne na mapie podwórka, także na 320 px.

- **Na potrzebę:** rano pies może podejść do drzwi i poprosić o wyjście. Na podwórku dostępny jest przycisk „Na potrzebę” oraz miejsce przy płocie. Pies podchodzi, przyjmuje siedzącą pozę, a przez 4 sekundy pojawia się animowana kupa w stylu pixel art. Ukończenie zapisuje dzisiejsze wyjście i `yard_routines.mess = true`. Kupa pozostaje do zebrania także po wyjściu z podwórka, restarcie i zmianie dnia. Dotknięcie kupy, jej miejsca albo „Sprzątnij” zbiera ją do animowanego woreczka i daje +0,5 więzi tylko raz. Kolejny cykl jest dostępny następnego lokalnego dnia, po posprzątaniu poprzedniego. Przerwanie przed końcem animacji nie zalicza wyjścia. Błąd zapisu cofa zmianę; dwukrotne dotknięcie nie powiela nagrody. Cofnięcie daty nie odnawia premii. Brak kary i automatycznych wypadków podczas nieobecności; nocny zakaz wejścia na podwórko pozostaje.
- **Ogródek:** jedna grządka, stokrotka, mak lub lawenda. Po posadzeniu trzeba podlać. Woda wystarcza na 24 godziny rzeczywistego wzrostu; nie można jej gromadzić wielokrotnymi kliknięciami. Pełny wzrost wymaga 72 podlanych godzin. Bez wody roślina czeka i nie ginie. Wzrost po nieobecności nalicza tylko okres objęty podlewaniem. Cofnięcie zegara nie nalicza ponownie czasu; przestawienie zegara w przyszłość może wykorzystać dostępną dobę wody, bez dodatkowych nagród.
- **Kwiaty:** zebranie dojrzałego kwiatu zapisuje gatunek w kolekcji i pierwsze osiągnięcie w Albumie. Odblokowuje istniejącą dekorację słonecznika, bez zabierania dotychczasowych odblokowań. Grządka jest wtedy wolna pod kolejne nasiona. Posadzonej rośliny nie można przypadkowo zastąpić.
- **Zapis:** v12 dodaje wyłącznie `yard_routines`. Migracja v11 zachowuje wcześniejsze pola i archiwum. Brak tego pola w pliku deklarującym v12 jest traktowany jako uszkodzenie. Widget akceptuje v12.

Grafika grządki, sadzonek i kwiatów jest rysowana w kodzie w stylu istniejącego podwórka. Pies używa obecnego chodu i węszenia. Nie dodano animacji fizjologicznej ani rozkopywania roślin.


## Poziomy więzi i kopanie — build 19

Więź nie jest resetowana: progi 0 / 25 / 50 / 75 / 100 oznaczają Poznajecie się, Zaufanie, Przyjaźń, Bliskość i Nierozłączni. Przy 25 odblokowuje się poduszka przyjaźni, przy 50 girlanda, przy 75 spokojna chwila (+8 potrzeby bliskości raz dziennie, bez dodatkowej więzi). Dotychczasowe zabawy i odblokowania pozostają dostępne. Poziomy są widoczne z karty pieska; dekoracje w Albumie.

Piaskownica to ósme stałe miejsce podwórka. Pies dochodzi na miejsce i kopie przez 4 sekundy nową animacją. Ukończenie kosztuje 4 energii i 10 czystości, daje 8 zabawy oraz jedno znalezisko; wymagane co najmniej 35 energii, dzień i zakończenie poprzedniej czynności. Maksymalnie trzy ukończone próby na dzień. Przerwanie przed końcem niczego nie nalicza. Cofnięcie daty i ponowne uruchomienie nie odnawiają limitu.

Kolekcja w Albumie obejmuje 12 przedmiotów: sześć pospolitych (waga 6), cztery niezwykłe (waga 3), dwa rzadkie (waga 1). Losowanie zależy od ziarna pieska i trwałego licznika ukończonych prób, więc anulowanie nie zmienia kolejnego wyniku. Duplikat daje jeden punkt wymiany, trzy punkty pozwalają wybrać brakujący skarb. Nie ma płatnej waluty ani premii więzi za kopanie.

Schemat v13 dodaje `exploration` z kolekcją i limitami. Starsze dane migrują bez zmiany wcześniejszych pól. `YardActivities`, `BathCare` i `OutdoorPanels` wydzielają istniejącą logikę z sesji i głównego widoku; `DiggingSystem`, `BondLevels` i `ProgressionPanels` obsługują nowe funkcje.


## Sztuczki w zabawach i kwiatowe dekoracje — pakiet po buildzie 19

Po aporcie pojawia się opcjonalne „Przyjdź” (oferta do 25 sekund). Pies wraca do punktu rzutu z piłką; zaliczenie wymaga faktycznego dojścia oraz pochwały w oknie nagrody. Kolejna zabawa może zastąpić niewykorzystaną ofertę. W chowanym ze smakołykiem, przed wskazaniem krzaka, można użyć „Zostań”. Przez około 2 sekundy pies pozostaje na miejscu, po czym gracz go chwali i wybiera kryjówkę. Wariant, w którym chowa się pies, pozostaje bez „Zostań”. Oba kroki można pominąć.

Przycisk komendy zastępuje na chwilę przycisk kąpieli na podwórku, utrzymując trzy pola dotykowe także przy 320 px. Można wybrać samą komendę lub komendę z gestem. Bez podpowiedzi obowiązuje zwykła szansa zależna m.in. od opanowania i formy; z gestem wykonanie jest pewne. Obowiązują odblokowania i gotowość treningowa. Próba ma standardowy koszt energii i zmęczenia, a pochwała daje standardowy postęp sztuczki. Nieudana lub przerwana próba nie daje zaliczenia ani nagrody; można spróbować ponownie, jeśli pies jest gotowy. Po pochwalonym „Zostań” ta runda chowanego nie oferuje drugiego ćwiczenia.

Udana, pochwalona komenda wywołuje ten sam `PracticeSystem.record` co zakładka Trening: +25 formy do 100 i zaliczenie, jeśli sztuczka należy do listy dnia. Ukończenie listy daje tę samą pojedynczą premię +2 więzi i serię, bez osobnych liczników dla podwórka. Nauka, osiągnięcie 100% i odblokowania także korzystają z `TrainingSystem`. Wyjście do domu, przerwanie ruchu, tło aplikacji i upływ czasu unieważniają oczekującą próbę. Błąd zapisu cofa nagrodę w pamięci.

Zebrana stokrotka odblokowuje wazon ze stokrotkami, mak wazon z makami, a lawenda doniczkę lawendy. Wcześniej zebrane gatunki działają od razu. Dekoracje ustawia się w Albumie; wszystkie trzy mogą być widoczne jednocześnie. Nie zużywają kwiatów. Dotychczasowy słonecznik i pozostałe dekoracje pozostają dostępne na wcześniejszych zasadach.

Schemat v14 nie dodaje pól do pieska: rozszerza dozwolone identyfikatory dekoracji. Granica wersji zapobiega potraktowaniu nowego zapisu jako uszkodzonego przez wcześniejszą aplikację. Widget w kodzie obsługuje v14. Oryginał v13 jest archiwizowany przy migracji.


## Animacja drzwi i furtki — build 20

Dotknięcie Podwórka lub drzwi rozpoczyna podejście pieska do wyjścia. Kamera podąża za psem; drzwi otwierają się po dojściu. Krótkie przyciemnienie łączy sceny, po czym pies wychodzi przez furtkę. Powrót przyciskiem Dom lub przez furtkę działa odwrotnie i kończy się przy drzwiach w pokoju. Animacja korzysta z istniejącego biegu i chodu, z osobnym przejściowym tempem ruchu; nie wymaga nowych sprite’ów.

W trakcie przejścia panel blokuje ponowne akcje. Podejście można anulować. Zmiana miejsca następuje dopiero przy przekroczeniu progu, a nocna blokada wyjścia jest sprawdzana także w tym momencie. Faktyczne przejście aplikacji w tło przerywa animację i usuwa przyciemnienie. Zwykła utrata fokusu okna na komputerze nie anuluje przejścia. Stan animacji pozostaje wyłącznie w pamięci i nie zmienia schematu ani postępów pieska. Automatyczny powrót w tle oraz techniczne przełączenia scen nadal korzystają z bezpośredniej zmiany miejsca.

## Goście przy płocie — kod po buildzie 20

Ptak, motyl i kot sąsiada odwiedzają stały fragment płotu na zmianę. Pierwsza wizyta następuje po 35 sekundach wolnego czasu na oglądanym podwórku; następne po 100 sekundach. Chód, zabawy, trening, otwarte panele i widok całego podwórka zatrzymują odliczanie. Gość nie przejmuje oczekującej komendy po aporcie. Potrzebne są co najmniej 35 energii i pora poza nocą. Spotkanie trwa do 30 sekund; jego pominięcie nie niesie kary.

Reakcja korzysta z istniejącej ciekawości, cierpliwości, towarzyskości i wrażliwości. Wrażliwy, mało towarzyski pies cofa się od kota lub ptaka; motyl jest łagodniejszym bodźcem. Pobudliwy pies szczeka, ciekawski podchodzi i węszy, spokojny obserwuje z machaniem ogona. „Spokojnie” zatrzymuje ruch i wycisza reakcję przez 2,5 sekundy. „Przyjdź” prowadzi psa do bezpiecznego miejsca bliżej gracza; dopiero dojście kończy spotkanie. To przywołanie opiekuńcze, dostępne także początkującemu psu, bez nagrody treningowej, formy i dodatkowej więzi. Komenda treningowa po aporcie zachowuje swoje dotychczasowe zasady.

Na czas spotkania „Spokojnie” i „Przyjdź” zastępują pozostałe akcje obok przycisku Dom. Kamera pokazuje płot, znaczniki miejsc nie zasłaniają gości. Ptaki podskakują, motyle poruszają skrzydłami, kot macha ogonem; grafika jest rysowana w kodzie, z dotychczasowymi animacjami psa. Powrót do domu, tło aplikacji, noc i spadek energii poniżej 28 kończą wizytę. Nocny powrót i odpoczynek nadal działają.

`YardVisitors` obsługuje stan spotkania, a `FenceVisitorView` animuje gości bez ciągłego przerysowywania tła. Stan wizyt istnieje tylko w pamięci. Schemat pozostaje v14; brak nowych pól, migracji i zmian wcześniejszych postępów. Testy: `test_visitors.gd` i `ui_visitors.gd`.

## Pamięć gości i ilustracja Albumu — kod po buildzie 21

Pierwsza wizyta ptaka, motyla i kota dodaje osobną pamiątkę do Albumu. Następne wizyty rozpoznają tego samego gościa. Ukończone uspokojenie albo rzeczywiste dojście po przywołaniu zapisuje spokojny dzień znajomości, maksymalnie raz dziennie dla każdego gościa. Trzy różne dni dają pełne oswojenie. Cofnięta data nie daje kolejnego punktu; przerwanie, ignorowanie, wyjście do domu, noc i zmęczenie nie zaliczają spokojnego spotkania i nie odbierają wcześniejszej znajomości. Powtórzenia po trzecim dniu nie mnożą wpisów.

Znajomość łagodzi reakcję na konkretnego gościa bez zmieniania cech osobowości. Ostrożny pies po pierwszym spokojnym dniu obserwuje zamiast się cofać. Po kolejnych dniach może reagować spokojnie; pies o skrajnej wrażliwości nadal zachowuje ostrożność. Pobudliwy pies ma mniejszą skłonność do szczekania, ale nie każda osobowość zareaguje identycznie. Brak nagród więzi, kosztów potrzeb i osobnego zaliczenia sztuczki.

Album zawiera ilustrację trzech gości oraz statusy od „Jeszcze się nie poznali” do „Dobrze znany gość · 3/3”. Grafika i pełny prompt znajdują się w `assets/art/visitors/`; wygenerowano ją wbudowanym image_gen. Animacje gości na płocie pozostają rysowane w kodzie.

`VisitorMemory` zapisuje najwyżej 12 zwykłych pamiątek: pierwsze spotkanie i trzy spokojne dni na gościa. Dzień lokalny jest częścią klucza pamiątki, a jej data pozostaje rzeczywistym czasem UTC. Istniejący model journal/milestones zachowuje te wpisy i rozumie je także build 21. Nie dodano pól ani migracji: schemat nadal v14. Błąd zapisu cofa nowe wpisy w pamięci. Stare postępy, historia, cechy i kolekcje pozostają zachowane.

## Małe przygody dnia — kod po buildzie 22

Opcjonalna przygoda jest dostępna z Albumu i menu „Pobaw się”. Każdy lokalny dzień proponuje jeden z trzech zestawów po dwie czynności: ogródek + sztuczka („Ogród pełen sztuczek”), sztuczka + skarb („Tropem łapek”) albo ogródek + skarb („Skarby wśród kwiatów”). Nie trzeba przyjmować zadania; zwykła gra zalicza je automatycznie. Widok odświeża się także przez północ.

Ogródek zalicza udane sadzenie, podlewanie, zbiór albo „Obejrzyj grządkę”, dostępne gdy roślina jest już podlana. Sztuczka wymaga poprawnego wykonania i nagrody w Treningu lub pochwały po komendzie w zabawie na podwórku. Skarb wymaga ukończenia węszenia lub kopania; znajome znaleziska też się liczą. Rozpoczęcie, anulowanie, spóźniona nagroda i wymiana duplikatów nie zaliczają zadania. Powtarzanie jednej kategorii nie zastępuje drugiej.

Po dwóch czynnościach pamiątka automatycznie trafia do Albumu. Pierwsze ukończenie każdego z trzech zestawów daje stały wpis z ikoną iskierki. Kolejne ukończenia mają jeden odświeżany wpis ostatniej przygody, więc nie zapełniają pamięci. Przygody nie dają dodatkowej więzi, potrzeb, waluty ani serii dni. Następnego dnia jest świeży plan; niewykonanych zadań nie trzeba nadrabiać, zdobyte pamiątki pozostają. Zwykłe zasady potrzeb i formy sztuczek nie zmieniają się.

`DailyAdventure` przechowuje tylko dzień, maksymalnie dwa zaliczone zadania i flagę nagrody. Cofnięcie daty nie pozwala ponownie odebrać nagrody. Postęp i nagroda są zapisywane wspólnie z wykonaną czynnością; błąd zapisu cofa transakcję. W tym celu także nagrody treningowe i węszenie zyskały wycofanie zmian po błędzie zapisu. `AdventurePanel` pokazuje zadania, wyjaśnienia, skróty i kolekcję pamiątek.

Schemat v15 dodaje `adventure` z pustym planem; nie przyznaje zadań wstecz. Migracja zachowuje wcześniejsze pola i oryginał v14. Widget obsługuje v4–v15. Build 22 nie odczyta zapisu v15; telefon pozostaje na buildzie 22, dopóki nie zostanie wykonana osobna instalacja.


## Spokojniejszy dzień — 17 listopada 2026

Ta zmiana zastępuje opisane wyżej liczniki w interfejsie jednym panelem **Dziś**. Za dnia pokazuje dwie istniejące propozycje przygody oraz swobodne pobycie z pieskiem; nocą proponuje odpoczynek i Album. Wszystkie propozycje są opcjonalne. Panel odświeża się po zmianie dnia, nie zapisuje nowego postępu i nie dodaje zadań po wykonaniu wcześniejszych. Nie ma sumy do ukończenia, serii ani przypomnienia o brakujących zadaniach. Dzienna lista treningowa kieruje teraz do tego samego panelu. Zdjęcia są nadal dostępne w Albumie; na górnym pasku zamiast Foto jest Dziś.

Dotychczasowe nagrody, pamiątki, ograniczenia premii, forma sztuczek i dane serii pozostają zgodne ze starszym zapisem. Interfejs nie pokazuje liczników treningu, spokojnych spotkań ani wykorzystanych premii aportu. Limity ochronne działają wewnętrznie; kopanie po ich wyczerpaniu proponuje powrót jutro. Historyczne wpisy spokojnych spotkań wyświetlane są bez ułamka, bez przepisywania zapisanych wspomnień.

Goście czekają co najmniej 60 sekund oglądania wolnego podwórka na pierwszą wizytę i 240 sekund na następną. Maksymalnie dwie wizyty przypadają na pobyt od wejścia do wyjścia; panele, zabawy i ukryte podwórko nie odliczają oczekiwania. Pierwszy rzut, wybór chowanego, kopania, węszenia, podlewania, opieki lub innej dostępnej czynności przerywa wizytę i wykonuje tę czynność. Przerwanie nie odbiera znajomości i nie przyznaje spokojnego spotkania. Ruch psa i opóźniona odpowiedź gościa są anulowane. Przyciski zabaw i miejsca podwórka pozostają dostępne; odpowiedzi gości mają własny rząd nad panelem opieki.

Podlewanie jest dostępne raz na lokalny dzień kalendarzowy. Przykład: po podlewaniu o 18:00 można ponownie podlać o 08:00 następnego dnia. Woda obejmuje maksymalnie następne 24 godziny wzrostu, bez kumulowania zapasu; pełny wzrost nadal wymaga 72 podlanych godzin, a sucha roślina nie więdnie. Data podlewania pozostaje po restarcie, a cofnięcie daty nie odnawia dostępności. Nieudany zapis cofa wzrost, wodę, datę i ewentualną nagrodę.

Schemat pozostaje v15. Opcjonalne pole `yard_routines.watered_day` przechowuje numer lokalnego dnia. Stare zapisy bez pola są poprawne; pierwsza czynność ogródka wyprowadza poprzedni dzień z `water_until - 86400`, używając bieżącego przesunięcia lokalnego zegara, i utrwala go razem z zapisem. Kolejne podlewania używają już zapisanej daty, niezależnie od 23- lub 25-godzinnej doby. Widget akceptuje wersje od 4 wzwyż tylko po walidacji własnego zestawu pól. Gra nadal odrzuca nieobsługiwane przyszłe schematy pełnego zapisu.


## Żywe otoczenie — kod po buildzie 24

Motyl przelatuje łukiem nad grządką i przysiada na rosnącej roślinie; nad pustą grządką tylko przelatuje. Wróbel sfruwa na trawę, podskakuje, dziobie i odlatuje, gdy pies się zbliża. Ślimak pełznie przy brzegu trawy przez około 24 sekundy, a wiewiórka przebiega po niższej belce płotu i przystaje na dwie sekundy. Niższa belka pozostawia postać widoczną pod przyciskami miejsc także na małym ekranie. W pokoju mały ptak przysiada za szybą, w dolnej prawej części okna. Zdarzenia pojawiają się tylko w oglądanej części sceny, za dnia i podczas bezczynności. Pierwsze oczekiwanie to 12–54 sekundy zależnie od postaci, kolejne 40–75 sekund; zdarzenia trwają około 8–24 sekund. Deszcz zatrzymuje zdarzenia na podwórku.

To wyłącznie dekoracja. Nie ma zadań, dziennych liczników, nagród, wpisów w Albumie ani nowych pól zapisu. Zwierzęta nie sterują psem, nie przejmują kamery i nie blokują czynności. Rozpoczęcie ruchu, zabawy lub opieki usuwa dekorację w około 0,8 sekundy: ptaki i motyl odlatują, ślimak chowa się w muszli i znika, wiewiórka ucieka wzdłuż belki. Prawdziwy gość przy płocie ma pierwszeństwo. Przejście między scenami, otwarcie panelu, noc lub tło aplikacji usuwa dekoracyjne zdarzenie i zatrzymuje jego animację.

Jednocześnie są najwyżej dwie postacie na podwórku albo jeden ptak za oknem. `AmbientLife` przechowuje wyłącznie stan ulotny, a `AmbientLifeView` animuje małe sprite’y 16 × 16 z dwiema klatkami motyla, czterema ptaka oraz trzema ślimaka i wiewiórki. Wszystkie korzystają ze wspólnej palety i siatki otoczenia. Tekstury powstają raz; ruch wykorzystuje siatkę pikseli otoczenia. Nie zmienia to pamięci prawdziwych gości ani schematu v15.

Rozszerzenie o ślimaka i wiewiórkę z 17 listopada 2026 sprawdzono lokalnie; nie jest jeszcze częścią zainstalowanego buildu 26. To mały zakres: bez sezonowości, rzadkich zdarzeń, nowych reakcji psa ani przebudowy animacji prawdziwego kota przy płocie.


## Spójność reguł — 18 listopada 2026

Trening w domu, komendy na podwórku i Zostań na torze zapisują wspólnie zdarzenia rozpoczęcia, zmęczenia, nagrody oraz nieudanych/przegapionych prób dla modelu charakteru. Ukończone pluski i kopanie liczą się jako zabawa, kąpiel jako pielęgnacja.

Głaskanie zachowuje reakcję niezależnie od nagrody. Pierwszych pięć naliczeń dziennie daje po 0,6 więzi, następnych pięć po 0,1; dalsze nie zwiększają więzi. Obowiązuje dotychczasowy czterosekundowy odstęp. Limit korzysta z istniejącej historii i przetrwa restart oraz cofnięcie zegara. Istniejąca więź i pozostały postęp nie są obniżane; schemat pozostaje v15.

Ustawienia i okna dynamiczne wspólnie blokują uwagę gracza i przyciemniają tło. Nie zatrzymuje to całej symulacji potrzeb.


## Etap 2 — pierwsze spotkanie i czytelność

Nowy zapis otwiera pierwsze spotkanie z nadaniem imienia (1–24 znaki po obcięciu skrajnych spacji). Po zapisaniu imienia pies zaprasza do powitania dotykiem. Niedokończone spotkanie wraca po ponownym uruchomieniu; stan ten jest lokalną preferencją `tutorial/naming_pending` w `ui.cfg`. Istniejące zapisy bez tej flagi omijają powitanie. Imię można nadal zmienić w karcie psa. Schemat 15 i wszystkie dane postępu pozostają bez migracji.

Kadr pionowy umieszcza psa bliżej opieki, zachowując widoczność psa, miski i piłki oraz ograniczając pustą ścianę nad oknem. Zwykłe myśli i wspomnienia ustępują bieżącej odpowiedzi na wszystkich szerokościach; wracają po jej wygaśnięciu. Dialogi chowają dymek odpowiedzi i etykietę przyrostu.

Na podwórku przyciski znajdują się pod opisem bieżącej czynności w dolnym panelu. Karmienie i czesanie są dostępne w domu. Podczas zajęcia, zaproszenia lub wizyty ogólne przyciski opieki znikają; pozostają przyciski kontekstowe. Zaproszenie nazywa akcję, np. „Do kałuży”. Opis zabawy wodą, toru, odpoczynku i zaproszenia zastępuje powtarzający go dymek. Odmowy przy wolnym podwórku pozostają widoczne.

Opcjonalna flaga `yard_routines.mess` jest zgodna ze schematem 15. Jej brak w starym zapisie oznacza czyste podwórko; sam odczyt nie dopisuje pola i nie zmienia wcześniejszego `outday`, imienia, tożsamości ani postępu.


## Uporządkowanie interfejsu — build 31

W domu dolny panel zawiera **Podwórko**, **Pielęgnację** lub gotową **Kąpiel** oraz **Cały pokój**. Pies jest prezentowany o 15% większy; współrzędne świata i zapisy pozostają takie same. Panel ponownie dopasowuje szerokość po zmianie widocznych akcji, także po powrocie z zaproszenia na podwórku.

Dziś ma jeden współdzielony przycisk: na górze Domu i Treningu, a w Albumie w jego pasku akcji. Usunięto dodatkowe wejścia z wyboru zabaw i listy treningowej. Pierwsze spotkanie, menu zabaw i katalog sztuczek są kartami z własnym nagłówkiem i przyciskiem na dole, bez systemowego paska tytułu. Katalog nadal przewija dziewięć sztuczek. Pierwsze spotkanie uwzględnia wysokość klawiatury i nie pozwala pominąć nadania imienia.

Przejrzano trwałość sprzątania, ograniczenie nagrody, przerwanie czynności, błędy zapisu i plan powiadomień. Zmiany napięcia potrzeb, ekonomii treningu, gestów pozostałych sztuczek i architektury stanów nie wchodzą w to wydanie.


### Prototyp znacznika i „Siad” — build 32

Ekran Treningu oraz wpisana komenda „Siad” używają nowego przebiegu:
naprowadzenie → oznaczenie siadu przyciskiem „Klik!” → spokojny wybór nagrody.
Poniższe reguły zastępują dla tego przebiegu opisane wyżej losowanie wykonania
oraz ograniczone czasowo okno podania nagrody. Pozostałe sztuczki zachowują
wcześniejsze zasady; komendy na podwórku nie są tym prototypem.

- Poniżej 40% opanowania: pełna ścieżka smakołyka, płynnie przez 0,7–3 s.
- Od 40% do poniżej 80%: domyślnie krótszy sygnał, przez 0,25–1,5 s.
- Od 80%: domyślnie sama komenda. „Pełny gest” pozwala wrócić do ćwiczenia.
- Zbyt szybki, powolny lub urwany gest wymaga powtórzenia. Energia i zmęczenie
  zmieniają się dopiero po rozpoczęciu wykonania sztuczki.
- Początek pomiaru wyznacza klatka 3 animacji `sit_down` (pierwszy kontakt pupy
  z podłogą). Znacznik reaguje na naciśnięcie, bez czekania na puszczenie.
- „Idealnie”: do 180 ms od kontaktu, +10 punktów opanowania; „Dobrze”: do
  650 ms, +6 punktów. „Łagodny czas” poszerza te granice do 300 i 1000 ms.
- Kliknięcie przed kontaktem albo po oknie nie daje nagrody ani przyrostu,
  ale nie odejmuje opanowania. Brak kliknięcia również kończy próbę.
- Przyrost jest zatwierdzany po podaniu nagrody, najwyżej raz na próbę.
  Wybór nagrody nie ma kolejnego odliczania. Ulubiona nagroda nadal wpływa
  na więź, lecz nie zwiększa wyniku opanowania zależnego od znacznika.
- Opanowanie kończy się na 100%; znane sztuczki zachowują dotychczasowy stan.
  Nadal obowiązują koszty zmęczenia, potrzeby oraz korzyści powtórek dla formy.
- Wyjście z Treningu albo utrata aktywności aplikacji anuluje niezakończoną
  próbę; nie zapisujemy rozgrzebanego okna znacznika między uruchomieniami.

To prototyp jednej sztuczki: gest ma ilustrację i ścieżkę, a wykonanie siadu
odbywa się w głównej scenie. Nie dodaje jeszcze alternatywnych zachowań psa
ani osobnych minigier pozostałych sztuczek. Progi czasowe wymagają oceny gracza
na telefonie. Format zapisu pozostaje bez zmian; nie resetujemy danych Glorii.

Testy: `test_sit_marker.gd` sprawdza granice czasu, przyrosty, brak utraty
postępu, anulowanie, wielokrotne nagrody i tempo gestu; `ui_sit_marker.gd`
łączy prawdziwą animację z kliknięciem, nagrodą i zapisem oraz sprawdza
390 i 320 px. `ui_smoke.gd` przechodzi nową sekwencję w teście całej gry.


## Kolejne serca więzi — zapis v16

Więź nigdy nie spada za nieobecność. Dotychczasowe progi 0/25/50/75/100 i ich odblokowania pozostają. Przy 100 zaczyna się „Nierozłączni ♥1”; kolejne serca wymagają 40, 50, 60, 70, a potem zawsze 80 punktów. Progi sumaryczne: 100, 140, 190, 250, 320, 400, 480… Pasek od początku gry pokazuje postęp w bieżącym etapie. Po awansie zaczyna następny etap od zera, zachowując całą łączną więź. Pod nim widnieje cel, procent i „dziś +…” z jednym miejscem po przecinku; przed osiągnięciem progu procent nie zaokrągla się do 100.

Wszystkie przyrosty przechodzą przez `BondLevels.add`: głaskanie, zabawy dotykowe, aport i chwyt, chowany, trening w domu i na podwórku, tor oraz bonus „Na dziś” i sprzątanie po wyjściu. Dotychczasowe kwoty, dzienne budżety i odstępy pozostają. Nie ma obietnicy awansu co konkretną liczbę dni: inne zabawy i trening nie mają wspólnego dziennego limitu więzi. Wzór szansy treningu korzysta z `min(bond, 100)`, więc kolejne serca nie zwiększają szansy powodzenia.

Nagrody:
- ♥2: nowa myśl w zwykłej rotacji dymka oraz wspomnienie w Albumie.
- ♥3: „Blisko serca”, trzy warianty tekstu spokojnej chwili wybierane według dnia. Nadal +8 kontaktu raz dziennie, bez dodatkowej więzi.
- ♥4: opcjonalna ramka „Nasze serca” przy robieniu nowego zdjęcia. Zostaje w zapisanym PNG; dotychczasowe fotografie nie są modyfikowane.
- ♥5: dekoracja pokoju „Serce przyjaźni”, włączana w Albumie.
- Od ♥6: każde serce aktualizuje jedną trwałą pamiątkę ostatniego awansu. Myśli korzystają z rotujących wariantów. Nie ma nieograniczonego tworzenia nowych osiągnięć ani obietnicy nowego przedmiotu na każdym poziomie: cała seria zużywa najwyżej pięć kluczy wspomnień.

Zapis v16 dodaje `bond_progress` z lokalnym dniem i sumą rzeczywiście przyznanych punktów. Restart zachowuje sumę; odczyt kolejnego dnia pokazuje zero bez odejmowania więzi. Cofnięcie zegara nie resetuje sumy: nowe punkty dopisywane są do ostatniego zapisanego dnia, a dla wcześniejszej daty ekran pokazuje zero. Odczyt v16 z uszkodzonym licznikiem podlega zwykłemu odzyskiwaniu z kopii, zamiast cichego zerowania pola.

Migracja v15 → v16 dodaje pusty licznik, zachowuje tożsamość, więź, umiejętności, osobowość, historię, zdjęcia, kolekcje i cały pozostały postęp. Zapis z więzią 100 pozostaje na 100 (♥1, droga do ♥2). Nie odtwarza się dawnych nadwyżek ani dzisiejszych punktów sprzed aktualizacji. Istniejący mechanizm przechowuje oryginalny plik jako `.v15` (lub wariant z hashem przy kolizji). Starsza wersja gry odrzuca nagłówek v16 zamiast obciąć więź. Widżet nadal korzysta z osobnego kontraktu bez więzi.

Weryfikacja wdrożenia: 33/33 zestawy testów logiki (w tym 214 sprawdzeń nowych serc), 7/7 zestawów UI: serca, kopanie, Album, dymki, trening, znacznik Siad i smoke. Widżet: 1546 sprawdzeń, 252 projekcje zgodne z Godotem. Migracja osobnej kopii rzeczywistego zapisu Glorii z buildu 32 zachowała wszystkie 29 dotychczasowych pól, identyczną kopię v15 i przyrost ponad 100 po ponownym odczycie v16. Oryginalna kopia zapisu pozostała niezmieniona. Weryfikacja UI obejmuje komputerowe okno Godota; ta zmiana nie została jeszcze zainstalowana na iPhonie.


### Pokaz pierwszego „Siad” — build 33

Pierwsze naciśnięcie „Zacznij od pokazu” otwiera próbę pokazową. Animacja jest
zwolniona i zatrzymuje się na tej samej klatce kontaktu co rzeczywisty znacznik.
Napis „TERAZ — klik!” wskazuje moment oznaczenia. Zbyt wczesne kliknięcie
wyjaśnia, że trzeba poczekać; nie kończy pokazu błędem. Po oznaczeniu gracz
podaje pokazową nagrodę, bez odliczania. Zakończenie wyjaśnia, że w prawdziwym
treningu ruch będzie szybszy i bez zatrzymania. „Do treningu” zamyka pokaz;
rozpoczęcie rzeczywistej próby wymaga osobnego naciśnięcia „Ćwicz Siad”.

Pokaz nie uruchamia TrainingSystem, nie zmienia energii, zmęczenia, opanowania,
więzi ani liczników. Zapamiętuje ukończenie wyłącznie w `ui.cfg`, pod kluczem
`tutorial/sit_marker_demo`. Przerwanie nie oznacza ukończenia. „Jak ćwiczyć?”
pozwala wrócić do pokazu; jest dostępne także podczas przerwy od treningu.

Instrukcja dopasowuje się do opanowania: poniżej 40% wyjaśnia prowadzenie
smakołyka, od 40% krótki gest, a od 80% informuje, że pies zna Siad i wystarczy
komenda. Przy Glorii ze 100% ekran pokazuje jej imię, poziom i powód pominięcia
gestu. Nie resetujemy umiejętności ani nie uruchamiamy migracji zapisu psa.


### Tempo „Siad” — build 34

Po rozpoczęciu rzeczywistej próby, również po naprowadzeniu, gracz ma 1,2 s
na przygotowanie. Przycisk pokazuje „Przygotuj się…” i jest nieaktywny;
instrukcja kieruje uwagę na pupę pieska. Dopiero po przygotowaniu sesja
uruchamia animację i udostępnia „Klik!”. Nie poszerza to okna oceny: nadal
liczy się czas od rzeczywistej klatki kontaktu z podłogą.

Dotknięcie podczas przygotowania nie oznacza pomyłki. Zbyt wczesny klik
podpowiada, żeby poczekać na kontakt pupy z podłogą; zbyt późny — kliknąć
przy siadaniu, zamiast gdy pies już siedzi. Brak kliknięcia ma osobny komunikat.
Te wyjaśnienia pozostają w panelu przez 8 s, zamiast dotychczasowych 4 s.
Przerwanie animacji nie jest opisywane jako pomyłka gracza.

Przygotowanie nie dolicza energii, zmęczenia ani prób; istniejący koszt jest
naliczany raz, przy rozpoczęciu treningu. Wyjście z treningu lub anulowanie
uniemożliwia późniejszy start ruchu. Schemat zapisu i wcześniejsze opanowanie
pozostają bez zmian. Testy obejmują granicę 1,2 s, pojedyncze uruchomienie ruchu,
ignorowanie starych sygnałów animacji, anulowanie i rozróżnienie komunikatów.


## Miejsca na podwórku bez plakietek — 22 listopada 2026

W zwykłym widoku podwórka nie ma już podpisanych plakietek nad miejscami. Gracz dotyka samego przedmiotu: krzaka, kałuży, ogródka, piaskownicy, cienia drzewa, furtki, tabliczki toru, lewej chorągiewki aportu, zraszacza lub słupka wyjścia na potrzebę. Obszary dotyku są zapisane jako `bounds` w `RoomLayout.YARD_STATIONS`. Małe przedmioty mają cel dotyku co najmniej 44×44 punkty, a duże krzaki zachowują własny rozmiar. Kolejność sprawdzania zaczyna się od małych przedmiotów, więc tabliczka wygrywa z trawnikiem za nią. Pies, piłka, chwyt aportu i sprzątanie mają pierwszeństwo przed miejscem pod nimi. Dotknięcie poza przedmiotami nadal prowadzi psa w wybrane miejsce.

Miejsce jeszcze niewypróbowane ma nad sobą mały migoczący złoty błysk (`YardSparkle`), który nie przyjmuje dotyku. Po pierwszym użyciu błysk znika na stałe; lista wypróbowanych miejsc jest w `ui.cfg`, w sekcji `yard_seen`, a nie w zapisie psa. Błyski znikają też podczas toru, zabaw w wodzie, okna chwytu i chowanego.

„Całe podwórko” nadal pokazuje mapę dwunastu przycisków o polu 44×44, bez nakładania się. Przyciski z podpisem pod ikoną (`IconActionButton`) i wskaźniki potrzeb nie mają już podpowiedzi wyświetlanych po najechaniu, bo powtarzały widoczny tekst. Opis dla czytników ekranu pozostaje w `accessibility_name`.

Test: `tests/ui_yard_places.gd` sprawdza brak plakietek, błyski, dotknięcie krzaka i tabliczki, zapamiętanie po restarcie oraz mapę w podglądzie. `ui_visitors` dotyka widocznej części piaskownicy zamiast plakietki. Pozostałe zestawy podwórka mają te same wyniki co wersja bez tej zmiany. Na dzień zmiany część z nich nie przechodzi niezależnie od niej, bo równoległa przeróbka snu nie pozwala psu w testach wyjść na podwórko. Zmiany nie sprawdzono jeszcze na iPhonie.


## Pojawianie się NPC — build 35

Pierwszy gość przy płocie może przyjść po 15 sekundach obserwacji podwórka; kolejni po 75 sekundach od zakończenia spotkania. Jedno wejście dopuszcza trzech gości. Kolejka ptak → motyl → kot jest zapisywana razem ze spotkaniem w opcjonalnym `yard_routines.visitor_next`; restart nie zaczyna jej od ptaka. Starszy zapis bez tego pola pozostaje poprawny. Nieudany zapis nie zużywa spotkania ani kolejki. Czas spokojnego spaceru odlicza oczekiwanie, a gość podchodzi po zakończeniu ruchu. Rozpoczęta czynność, gra, trening i sen mają pierwszeństwo.

Motyl nad grządką pojawia się po 4–8 sekundach, ślimak po 10–14 sekundach widocznej, spokojnej sceny. Zostają odpowiednio do 20 i 40 sekund. Zwykłe chodzenie psa, rozglądanie i głaskanie nie usuwają całego otoczenia. Zabawy nadal płoszą zwierzęta, a wróbel odlatuje przy zbyt bliskim psie. Pogoda, noc, widoczność miejsca i limit dwóch zwierząt tła pozostają respektowane.

`test_npc_schedule.gd` obejmuje kolejkę wszystkich trzech gości podczas jednego wejścia, restart, ruch, limit, uszkodzone dane i błąd zapisu. `ui_npc_schedule.gd` obserwuje prawdziwe automatyczne pojawianie się, bez wywoływania `start()` zwierząt, na ekranach 390 i 320 px.
