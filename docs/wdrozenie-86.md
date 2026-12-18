# Pięć gier w domu

YuFriend 0.1.0 (86) · 18 grudnia 2026 · zapis v19

Wybierz **Dom → Pobaw się**. Każdy z pięciu przycisków otwiera od razu planszę. Kolejność pozostaje stała. Jeżeli Gloria ma ulubioną zabawę, może ją zasugerować nad listą. Kiedy jest zmęczona, podpowiada spokojny trop. Przy pilnej potrzebie najpierw mówi, co jej pomoże.

## Co się zmieniło

| Menu | Trzy podania | Przeciąganie liny |
| --- | --- | --- |
| ![Pięć gier w pokoju](images/build-86/menu.png) | ![Podgląd łuku i punkt trafienia](images/build-86/passes.png) | ![Sygnał do puszczenia węzła](images/build-86/tug.png) |
| **Trop smakołyka** | **Sprytne kubki** | **Psi freestyle** |
| ![Gloria pokazuje pierwszy krok](images/build-86/cups.png) | ![Smakołyk przed tasowaniem](images/build-86/cups2.png) | ![Moment trafienia w rytm](images/build-86/freestyle.png) |

Zrzuty pochodzą z Godota na Macu. Do zdjęć użyto testowych postaci o imieniu Gloria.

- **Trzy podania.** Pierwsza obręcz stoi, druga lekko się kołysze, a trzecia przemierza dłuższy odcinek. Przeciągnij piłkę i obserwuj kropkowany łuk. Zielona obręcz oznacza celny rzut w chwili puszczenia palca. Pole trafienia odpowiada widocznemu kołu także na prostokątnej planszy. Gloria odkłada piłkę na dywan. Po trzech rzutach widać wynik i liczbę trafień w sam środek.
- **Przeciąganie liny.** Po krótkim pokazie czas rusza od pierwszego chwycenia węzła. Przeciągnij go do kółka i przytrzymaj. Ukłon, napis „PUŚĆ!” i dźwięk sygnalizują moment puszczenia. Kółka na dywanie pokazują wynik każdej z pięciu wymian. Po rundzie bez trafień można wrócić do pokazu.
- **Trop smakołyka.** Schowaj przysmak pod jedną z trzech poduszek. Zapamiętaj ślady łapek i dotknij poduszek w tej samej kolejności. Kolejne tropy mają dwa, trzy i cztery kroki. Każdy kończy się przy wybranej kryjówce. Po pomyłce Gloria powtarza sekwencję wolniej. Po dwóch powtórkach podpowiada kolejne kroki. Na końcu pochwal Glorię. Rekord liczy samodzielnie rozwiązane sekwencje.
- **Sprytne kubki.** Masz czas obejrzeć kryjówkę, zanim wybierzesz „Tasuj”. Pierwsza zamiana zawsze porusza właściwy kubek. Pomoc pozwala odrzucić jeden pusty kubek lub poprosić Glorię o wskazanie odpowiedzi. Jest pięć poziomów. Po ponownym wejściu gra proponuje najwyższy odblokowany poziom. Przed tasowaniem można wybrać łatwiejszy.
- **Psi freestyle.** Ruch przypada co 2,5 sekundy. Kiedy kółko dotrze do linii, stuknij w planszę lub wybierz „W rytm!”. Gloria reaguje na celność, a gra liczy serię. Układy trwają 10, 20 lub 30 sekund zależnie od liczby poznanych sztuczek. Szczeniak bez wyuczonych sztuczek może zacząć od przechylania głowy i machania ogonem. Rozgrzewka ma osobny rekord i nie podnosi opanowania komend.

### Niespodzianka w pokoju

Przesuń palcem w lewo, żeby zobaczyć prawą część pokoju. Stuknij w gryf lub pudło [gitary obok drzwi](images/build-86/gitara.png). Zobaczysz dwie nutki i usłyszysz krótką [melodię](../assets/audio/sfx/guitar.wav). Dźwięk można wyciszyć w ustawieniach efektów. Przesuwanie widoku nie uruchamia melodii. Gitara nie zmienia potrzeb, więzi ani wyników Glorii.

## Pozostałe zabawy i zapis

Na podwórku nadal działają **Wszystkie zabawy**, **Nowe warianty** i **Znajomi**. Zapamiętany układ znajduje się w **Trening → Pokaz**. Piłka na podłodze pozostaje zabawką, którą można rzucić od ręki. „Dziś” dobiera ulubioną grę do miejsca pobytu Glorii.

Format zapisu pozostaje bez zmian. Trzy podania korzystają z wcześniejszej pamięci zabaw piłką. Trop smakołyka zachowuje historię szukania przysmaków, a Sprytne kubki korzystają z dotychczasowych poziomów. Rekordy tańca są nadal przypisane do układów po 4, 8 i 12 sztuczek. Dawne nazwy sekcji z czasami 20, 40 i 60 sekund pozostają w pliku z wynikami. Rekordy gier ukrytych w domu również pozostają w plikach.

Zamknięcie lub wysłanie aplikacji w tło anuluje niedokończoną rundę. Sam pokaz, przekroczenie czasu bez próby i wyjście po jednym rzucie nie dają nagrody. Gra zapisuje ukończoną rundę tylko raz. Nadal obowiązuje wspólny odstęp 30 sekund pomiędzy nagrodami za zabawę.

## Testy jakości

| Sprawdzenie | Wynik |
| --- | --- |
| Pełny zestaw logiki | 57 z 57 zestawów przeszło. Cztery celowo wywołują błędy zapisu lub odczytu, żeby sprawdzić ochronę danych. |
| Wybrane testy interfejsu po dodaniu gitary | 12 z 12 zestawów przeszło, łącznie 1554 sprawdzenia. Obejmują gry, opiekę, przejścia między miejscami, trening i spotkania ze znajomymi. |
| Podpisany pakiet iOS uruchomiony w Godocie na Macu | Przeszło 2885 sprawdzeń logiki pięciu gier, 573 sprawdzenia interfejsu i 131 sprawdzeń dźwięku. Test gitary ujawnił, że przy pierwszym układaniu tekstu panel więzi potrafił zasłonić pokój. Po poprawce panel dopasowuje wysokość po ułożeniu tekstu. |
| Dotyk | Testowe zdarzenia przechodzą przez okno gry. Pełne rundy, powtórki, powrót do menu, drugi palec i anulowanie gestu sprawdzono przy rozmiarach 320 × 640, 390 × 844 i 430 × 932. Czas liny i tańca sprawdzono przy krokach symulacji odpowiadających 24, 30, 60 i 120 klatkom na sekundę. |
| Zapis wersji 85 | Na odizolowanej kopii po pięciu rundach i autozapisie zachowały się identyfikator psa, wszystkie 100 wcześniejszych osiągnięć, 9 umiejętności, wpis zdjęcia, dotychczasowe rekordy i co najmniej wcześniejszy poziom więzi. |
| Instalacja | Aplikacja i widget mają numer 86 oraz zgodne podpisy i grupę danych. Po aktualizacji z wersji 85 na iPhonie sumy SHA-256 wszystkich 49 plików danych pozostały identyczne. |

Testy gier są w plikach [test_home_games.gd](../tests/test_home_games.gd) i [ui_home_games.gd](../tests/ui_home_games.gd). [Sterowanie i nagrody](mechaniki-gry.md#zabawy-dotykiem) · [Testy iOS](test-ios.md).

### Wyniki na iPhonie 15 Pro Max

Na iOS 27.3 przeszło **191 ze 191 sprawdzeń**. Wariant testowy używał tych samych 113 skryptów gry i osobnego zapisu w katalogu tymczasowym. Zdarzenia dotykowe przechodziły przez interfejs gry, a test sterował czasem rund. Po próbie na telefon wróciła zwykła wersja 86. Główny zapis i rekordy Glorii pozostały bez zmian podczas rund testowych.

| Zrzut z urządzenia | Wynik próby |
| --- | --- |
| [Trzy podania](images/build-86/iphone-passes.png) | 3 z 3 rzutów w środek obręczy |
| [Przeciąganie liny](images/build-86/iphone-tug.png) | 5 z 5 udanych wymian |
| [Trop smakołyka](images/build-86/iphone-cups.png) | 3 z 3 tropów bez pomocy |
| [Sprytne kubki](images/build-86/iphone-cups2.png) | Pierwszy poziom z podpowiedzią, 2 z 3 gwiazdek i dostęp do kolejnego poziomu. Osobna próba z błędną odpowiedzią pokazała kryjówkę. |
| [Psi freestyle](images/build-86/iphone-freestyle.png) | 8 z 8 punktów i seria czterech trafień |
| [Gitara](images/build-86/gitara.png) | Dwa szybkie dotknięcia dały jedną odtwarzaną ścieżkę o długości 2,85 s i widoczne nutki. |

### Próba z graczem przed rozszerzeniem zestawu

1. Rozegrać każdą grę bez instrukcji zewnętrznej. Sprawdzić, czy pierwsza czynność i powód pomyłki są zrozumiałe.
2. Grając kciukiem, sprawdzić widoczność ruchomej obręczy, węzła i sygnału do puszczenia. Powtórzyć po wyciszeniu dźwięków.
3. Porównać wolne i szybkie tasowanie, przejść długi trop z pomocą i bez niej oraz sprawdzić zgranie dotknięcia, dźwięku i animacji w tańcu.
4. Przerwać rundę, wznowić grę i porównać rekordy po autozapisie. Odnotować, do których gier gracz spontanicznie wraca i w których traci zainteresowanie.

Do czasu takiej oceny zestaw domowy pozostaje ograniczony do tych pięciu pozycji.
