# Test YuFriend na iPhonie

## Wersja 107 · Gloria, pokaż!

19 grudnia 2026 · [Zasady i widoki](wdrozenie-107.md) · YuFriend 0.1.0 (107) · zapis v19

Na Macu przeszło 68 zestawów testów logiki. Nowy zestaw ma 123 kontrole. W pierwszym przebiegu testów interfejsu przeszło 49 z 64 zestawów. Po korekcie położenia skrótu i przycisku Akademii oraz powtórzeniu przerwanych prób ze stałym krokiem 30 klatek na sekundę przeszło również pozostałych 15. Dodatkowa próba objęła wykonanie wszystkich dziewięciu komend i sześciu scenek, odtwarzanie ustawień, dostęp do edytora i sen. Sprawdzono układy 320 × 640, 390 × 844, 430 × 932 i 844 × 390.

### Wynik na iPhonie 15 Pro Max

Aplikacja i widget 107 zachowały identyfikatory oraz grupę aplikacji z wersji 104. Wersja kontrolna i zwykła mają identyczne 145 skryptów gry. Test na iPhonie z symulowanym dotykiem trwał 30 sekund. Przeszły 64 kontrole na osobnym profilu tymczasowym. Obejmowały wykonanie znanej komendy, zwolnienie palca poza planszą, zapis 92–100% przed nagrodą, obrót w obie strony, osobiste powitanie i zachowanie zdjęcia.

Porównanie plików bezpośrednio przed każdą z dwóch instalacji i po niej wykazało zgodność wszystkich 49 plików. Po teście zmieniły się tylko pamięć podręczna grafiki i metadane przypomnień. Zwykła wersja otworzyła główny profil. Dwa kolejne autozapisy nastąpiły po 24,945 i 24,976 s. Skrót SHA-256 poprzedniego zapisu w obu przypadkach odpowiadał kopii zapasowej następnego. Potwierdzono ponowne uruchomienie, zachowane umiejętności, osiągnięcia, więź, rekordy, zdjęcia oraz brak aktywnej próby. Kopie sprzed aktualizacji, po drugim autozapisie i po restarcie przeszły po 887 kontroli. Pliki użytkownika pozostają poza repozytorium.

### Kontrola aktualizacji

1. Zweryfikuj podpis, urządzenie docelowe i zgodność identyfikatorów z wersją 104. Przed aktualizacją zachowaj Documents i porównaj dwie kopie po zakończeniu bieżącego zapisu.
2. Uruchom test ruchów na oddzielnym profilu tymczasowym. Sprawdź trudniejszy obrót, anulowanie, zapis 92–100% przed nagrodą, ponowny odczyt, powitanie, zdjęcie i utratę aktywności.
3. Zainstaluj zwykłą wersję w miejscu poprzedniej. Porównaj pliki z kopią, uruchom grę i potwierdź dwa automatyczne zapisy w odstępie około 25 sekund. Poprzedni plik powinien odpowiadać kopii zapasowej następnego.
4. Po ponownym otwarciu sprawdź tożsamość pieska, umiejętności, historię treningu, więź, rekordy, osiągnięcia, zdjęcia oraz brak aktywnej próby. Oddziel codzienną zmianę formy i rotację dziesięciu ostatnich relacji od trwałych osiągnięć.

## Wersja 104 · Razem na kocyk!

18 grudnia 2026 · [Zasady i widoki gry](wdrozenie-104.md) · YuFriend 0.1.0 (104) · zapis v19

Na Macu przeszło 67 zestawów testów logiki. Wśród nich 1367 kontroli układanki objęło 53 919 osiągalnych ustawień. Test dotykowy przeszedł po 372 kontrole w układach 320 × 640, 390 × 844 i 430 × 932. Zawiera gest kończący się poza planszą, przerwany gest, drugi palec, cofnięcie po wygranej, wybór planszy i odczyt rekordów po powrocie do menu.

Gra i widget mają zgodne z wersją 103 identyfikatory, podpis zespołu i grupy aplikacji. Porównanie pakietów potwierdziło te same 142 skrypty gry w wersji zwykłej i testowej. Uruchomienie pakietu testowego w Godocie na Macu dało 373 poprawne kontrole. Pakiet zwykły przeszedł 887 kontroli na odrębnej kopii zapisu wersji 103.

Osobny test na kopii z wersji 103 przeszedł 947 kontroli. Po dodaniu 31 wyników układanki wszystkie 26 poprzednich wartości w pliku rekordów pozostało bez zmian. Dwa autozapisy nastąpiły po 24,79 i 25,00 s. Za każdym razem suma SHA-256 pliku pet.json.bak odpowiadała poprzedniemu plikowi pet.json. Po ponownym uruchomieniu na kopii potwierdzono poprawność danych. Źródłowa kopia pozostała bez zmian.

### Kontrola na urządzeniu

Na iPhonie 15 Pro Max wersja 104 przeszła 373 kontrole z symulowanymi dotknięciami na osobnym profilu. Ukończono wszystkie 30 plansz najkrótszą drogą i rozwiązano zagadkę dnia w sześciu ruchach. Sprawdzono też odczyt rekordów po powrocie do menu. Test nie zmienił zapisu pupila ani wcześniejszych wyników gier.

Przy instalacji zwykłej wersji wszystkie 49 plików w folderze Documents miało identyczne sumy SHA-256 przed aktualizacją i po niej. Autozapisy nastąpiły po 24,95 s i 25,01 s. Każda kopia zapasowa odpowiadała dokładnie poprzedniemu zapisowi. Po ponownym uruchomieniu potwierdzono zgodność osiągnięć, więzi, umiejętności, zdjęć, dziennika i rekordów z ostatnim zapisem wersji 103. Tryb próby pozostał wyłączony. Kopia pobrana po ponownym uruchomieniu przeszła 887 kontroli.

### Powtórzenie testu

1. Zweryfikuj sumy dwóch świeżych kopii folderu Documents i zgodność identyfikatora pupila. Zachowaj kopię poza projektem.
2. Aktualizuj grę w miejscu. Na oddzielnym profilu testowym otwórz **Pobaw się → Bobik → Razem na kocyk!**. Sprawdź wszystkie 30 plansz i zagadkę dnia, a następnie porównaj dokumenty właściwego profilu sprzed testu i po nim.
3. Uruchom zwykłą wersję 104. Po dwóch kolejnych autozapisach sprawdź, czy kopia zapasowa odtwarza poprzedni zapis. Po ponownym otwarciu porównaj osiągnięcia, więź, sztuczki, zdjęcia, dziennik, rekordy gier i stan próby.

## Wersja 103 · Łapka, tup, nuta

18 grudnia 2026 · [Zasady i zrzuty z iPhone’a](wdrozenie-103.md) · YuFriend 0.1.0 (103) · zapis v19

Po autozapisie wersji 102 porównano sumy SHA-256 dwóch kopii wszystkich 49 plików. Pakiet wersji 103 przeszedł na kopii 887 kontroli. Potwierdzono zgodność podpisów, identyfikatorów i grup danych gry i widgetu. W wariancie testowym i docelowym wszystkie 137 skryptów gry było identycznych.

Na iPhonie 15 Pro Max test z symulowanymi dotknięciami trwał 41,68 s. Przeszło 109 kontroli. Sprawdzono reakcje na dotknięcie i puszczenie poza bębenkiem, proporcje postaci, trzy rundy, rekord, edycję i odczyt melodii, bis oraz Duet z zamianą ról. Automat wykrył uruchomienie pięciu efektów dźwiękowych. Nie mierzono sygnału z głośnika. Test używał osobnego katalogu tymczasowego. Po teście pliki gry w głównym profilu były identyczne z kopią, odświeżyły się jedynie metadane przypomnień.

Wersję użytkową zainstalowano bez usuwania aplikacji. Gra zapisała stan przy przejściu w tło. Po powrocie na ekran odnotowano dwa kolejne autozapisy po 24,90 s i 25,01 s w tym samym procesie. W obu przypadkach suma SHA-256 pliku `pet.json.bak` odpowiadała poprzedniemu `pet.json`. Po ponownym uruchomieniu potwierdzono zachowanie tożsamości, więzi, osiągnięć, Albumu, umiejętności, relacji, ogrodu i rekordów. Próba opieki pozostała nieaktywna. Kopia po drugim autozapisie przeszła 887 kontroli. Prywatne kopie znajdują się poza repozytorium.

## Wersja 102 · Piłka przez tunel z Bobikiem

18 grudnia 2026 · [Zasady i zrzuty z iPhone’a](wdrozenie-102.md) · YuFriend 0.1.0 (102) · zapis v19

Po świeżym zapisie wersji 101 pobrano dwie identyczne kopie 49 plików. Wersja 102 przeszła na kopii 887 kontroli wczytywania i zapisu. Sprawdzono podpisy, identyfikatory oraz grupy danych gry i widgetu. W pakiecie testowym i użytkowym 136 skompilowanych skryptów gry było identycznych.

Na fizycznym iPhonie automat użył osobnego zapisu i symulowanych gestów. Przed rozpoczęciem pierwszej partii przywrócono aplikację z tła. Przeszło 47 kontroli. W obu trybach automat uzyskał po trzy odbiory „W punkt!”. Zwykła partia trwała 16,31 s, a rewanż z ruchomym tunelem 13,87 s. Sprawdzono też puszczenie poza planszą, proporcje postaci, oba rekordy i powrót do spokojnej gry. [Odbiór piłki](images/build-102/odbior-iphone.png) i [wynik rewanżu](images/build-102/rewanz-iphone.png) pochodzą z zapisu testowego.

Bezpośrednio przed każdą instalacją i po niej porównano sumy SHA-256 wszystkich 49 plików. Były zgodne. Po uruchomieniu wersji użytkowej Gloria spała. W głównym zapisie potwierdzono dwa pełne cykle autozapisu, po 24,77 s przed restartem oraz 24,94 s po restarcie. W każdym cyklu poprzedni plik główny odpowiadał nowemu plikowi zapasowemu. Przy późniejszych dwóch zapisach w odstępie 0,58 s zweryfikowano również stan pośredni. Zmiany dotyczyły wyłącznie czasu, potrzeb i emocji.

Zachowano tożsamość, więź, osiągnięcia, dziennik, zdjęcie, umiejętności, relacje, ogród i rekordy. Próba opieki pozostała wyłączona. Ostatnia kopia przeszła ponownie 887 kontroli. Prywatne kopie z sumami SHA-256 są poza repozytorium.

## Wersja 101 · Zabawy domowe

18 grudnia 2026 · [Zasady i zrzuty z iPhone’a](wdrozenie-101.md) · YuFriend 0.1.0 (101) · zapis v19

Po autozapisie wersji 99 pobrano dwie identyczne kopie 49 plików. Wczytanie i ponowny zapis na odrębnej kopii przeszły 887 kontroli. Potwierdzono zgodność podpisów, grup danych gry i widgetu oraz 135 skompilowanych skryptów gry w pakiecie testowym i użytkowym.

W pierwszym przebiegu na iPhonie zniknął panel podczas próby odtworzenia trasy. Nie potwierdzono przyczyny. W kolejnym przebiegu automat poczekał na ustabilizowanie okna i wykonał na świeżym, osobnym zapisie 309 kontroli bez błędów. Obejmowały cztery gry, pomoc, odtwarzanie trasy, gesty z drugim palcem i powtórki. W czasie rzeczywistym w trybie Mistrz automat trafił 3/3 kubki bez pomocy i zakończył 5/5 wymian liną „W punkt!”. Dobrał 12 par skarpetek. Dane gry w głównym zapisie nie zmieniły się podczas prób. Odświeżyły się dwa pliki przypomnień i pamięć podręczna grafiki.

Przed instalacją wersji użytkowej i bezpośrednio po niej wszystkie 49 plików było identycznych. Po uruchomieniu wykonano dwa autozapisy, po 24,93 i 24,98 s. Za każdym razem poprzedni plik główny odpowiadał nowemu plikowi zapasowemu. Po ponownym uruchomieniu sprawdzono tożsamość, więź, osiągnięcia, wpisy, zdjęcie, umiejętności, relacje, ogród i rekordy. Próba opieki jest wyłączona. Kopie z sumami SHA-256 są poza repozytorium.

## Wersja 99 · Hop w liście!

18 grudnia 2026 · [Zasady i nagranie](wdrozenie-99.md) · YuFriend 0.1.0 (99) · zapis v19

**Przed aktualizacją** pobrano dwie identyczne kopie dokumentów z MagicPhone’a po świeżym zapisie wersji 98. Na odrębnej kopii wersja 99 przeszła 879 kontroli wczytywania i zapisu. Gra oraz widget zachowują identyfikatory, podpis zespołu i grupę danych. Wszystkie 128 skompilowanych skryptów gry było identycznych w obu pakietach.

**Na iPhonie 15 Pro Max** wersja testowa przeszła 80 kontroli z symulowanym dotykiem w osobnym katalogu tymczasowym. Obejmowały m.in. wejście do kubków i liny w domu, uruchomienie zabawy w liście z menu podwórka, anulowanie, drugi palec, puszczenie poza planszą, trzy skoki, listek na głowie, powtórki i zapis rekordu. Pierwszy wynik wyniósł 23 pkt. W dodatkowej rozgrywce w czasie rzeczywistym Gloria zdobyła 22 pkt i trzy gwiazdki. Rekord 23 pkt pozostał w menu testowym.

**Zwykła wersja 99** otworzyła główny zapis Glorii. Porównanie 49 sum SHA-256 bezpośrednio przed każdą instalacją i po niej potwierdziło zgodność plików. Między instalacjami odświeżyły się dwa pliki obsługi przypomnień. Kolejne autozapisy nastąpiły po 24,90 s i 25,02 s, a po ponownym uruchomieniu po 24,89 s. Za każdym razem poprzedni plik `pet.json` odpowiadał nowemu `pet.json.bak`. Zachowano tożsamość, więź, osiągnięcia, dziennik, zdjęcie, umiejętności, relacje, ogród i rekordy. Próba opieki jest nieaktywna. Kopie zapasowe zweryfikowano poza repozytorium.

**Na Macu** przeszły 62 zestawy testów logiki, w tym 6533 sprawdzenia zasad nowej gry. Testy interfejsu objęły 222 kontrole liści i 723 kontrole pięciu zabaw domowych na trzech rozmiarach ekranu. Sprawdzono też chowanego, frisbee, tor na czas, pozostałe menu i klasyczne warianty gier. Pakiet wersji 98 odczytał wszystkie trzy zapisy testowe po rozegraniu nowej gry w wersji 99.

## Wersja 98 · Proporcje Bobika w chowanym

18 grudnia 2026 · [Opis zmiany i nagranie z gry](wdrozenie-97.md) · YuFriend 0.1.0 (98) · zapis v19

**Przed aktualizacją** pobrano dwie identyczne kopie dokumentów po autozapisie wersji 97. Na odrębnej kopii przeszło 879 kontroli wczytywania i zapisu. Sprawdzono podpisy aplikacji i widgetu oraz zgodność wszystkich 124 skryptów gry w wersji testowej i zwykłej.

**Na iPhonie 15 Pro Max** (1290 × 2796) przeszło 214 z 214 kontroli z symulowanym dotykiem na osobnym zapisie. Na obu poziomach sprawdzono wskazówkę z uszami oraz skalę postaci w trakcie skoków, po odnalezieniu i na ekranie wyniku. W tych samych pozach odniesienia wysokość Bobika z uszami wynosiła około 37,7% wysokości Glorii. Na zrzutach sprawdzono też pierwszy skok po zdobyciu trzeciej gwiazdki. Dodatkowa rozgrywka w czasie rzeczywistym zakończyła się wynikiem 3/3.

**Zwykła wersja 98** uruchomiła się z głównym zapisem Glorii. Porównanie przed każdą aktualizacją i po niej potwierdziło zgodność wszystkich 49 sum SHA-256. Sprawdzono dwa kolejne autozapisy po 24,87 s i 25,02 s oraz trzeci po 24,91 s od ponownego uruchomienia gry. Za każdym razem zawartość `pet.json.bak` odpowiadała poprzedniemu `pet.json` w tej samej sesji. Po ponownym uruchomieniu potwierdzono tożsamość Glorii, więź, osiągnięcia, dziennik, zdjęcie, umiejętności, znajomych, ogród i rekordy. Próba opieki pozostała nieaktywna. Kopie zapasowe zweryfikowano poza repozytorium.

## Wersja 97 · Chowany z Bobikiem

18 grudnia 2026 · [Zasady i podgląd](wdrozenie-97.md) · YuFriend 0.1.0 (97) · zapis v19

**Przed aktualizacją** pobrano dwie identyczne kopie dokumentów po autozapisie wersji 96. Na oddzielnej kopii wersja 97 przeszła 879 kontroli wczytywania i zapisu. Gra oraz widget zachowały identyfikatory, zespół podpisujący i grupę danych. Wszystkie 124 skompilowane skrypty gry w wersji testowej i zwykłej były identyczne.

**Na iPhonie 15 Pro Max** (1290 × 2796) przeszły 202 z 202 kontroli z symulowanym dotykiem na tymczasowym zapisie. Sprawdzono trzy wejścia do gry, uszy, skoki, ślady, oba poziomy trudności, pomyłkę, pomoc Glorii, powtórkę, zapis rekordu, przerwanie gestu i wyjście z gry. Dodatkowa rozgrywka w czasie rzeczywistym zakończyła się wynikiem 3/3. Test nie zmienił zapisu Glorii. Usługa przypomnień odświeżyła dwa pliki pomocnicze.

**W zwykłej wersji 97** sprawdzono dwa kolejne autozapisy po 24,91 s i po dalszych 25,01 s oraz kolejny po 24,96 s od ponownego uruchomienia gry. W każdym przypadku suma SHA-256 pliku `pet.json.bak` odpowiadała poprzedniemu `pet.json` w tej samej sesji. Bezpośrednio przed każdą instalacją i po niej zgadzało się 49 z 49 sum plików. Zachowały się tożsamość Glorii, więź, osiągnięcia, dziennik, zdjęcie, umiejętności, znajomi, ogród i rekordy. Próba opieki pozostała wyłączona. Kopie zapasowe zweryfikowano poza repozytorium.

**Proporcje w chowanym** różnią się od tych w pokoju. Dla stojącej Glorii (`tail_wag_stand`) i Bobika w pozie 13 wysokość widocznej sylwetki królika z uszami wynosi około 34% wysokości Glorii w pokoju, 79% po odnalezieniu i 62% na ekranie wyniku. Pomiar wykorzystuje grafiki z wersji 97 oraz skale odczytane podczas testu na telefonie.

## Wersja 96 · Bobik w wariancie B, frisbee i Tor na czas

18 grudnia 2026 · [Zasady i podgląd](wdrozenie-96.md) · YuFriend 0.1.0 (96) · zapis v19

**Przed aktualizacją.** Po zapisie wersji 95 pobrano dwie identyczne kopie dokumentów. Na odrębnej kopii sprawdzono wczytanie, zapis i ponowne otwarcie w wersji 96. Przeszło 879 kontroli. Aplikacja i widget zachowały identyfikatory, zespół i grupę danych. Wszystkie 121 skompilowanych skryptów gry było identycznych w obu wariantach wersji 96.

**iPhone 15 Pro Max.** Na ekranie 1290 × 2796 przeszło 326 z 326 sprawdzeń z symulowanym dotykiem i sterowanym czasem na oddzielnym zapisie tymczasowym. Obejmowały Bobika, frisbee oraz bieg, ćwiczenie i dłuższy slalom. Po testach dane gry były identyczne. Usługa przypomnień zaktualizowała znacznik czasu.

**Zwykła wersja 96.** Obie instalacje wykonano na miejscu. Bezpośrednio przed i po każdej z nich zgadzało się 49 z 49 sum SHA-256. W zwykłej grze sprawdzono dwa kolejne automatyczne zapisy po 12,81 s i po dalszych 24,96 s. Za każdym razem plik `pet.json.bak` odpowiadał poprzedniemu `pet.json`. Po ponownym uruchomieniu potwierdzono tożsamość Glorii, więź, osiągnięcia, dziennik, zdjęcia, umiejętności, stan ogrodu i rekordy. Próba opieki pozostała nieaktywna. Kopie sprzed aktualizacji, po drugim zapisie i po ponownym uruchomieniu zweryfikowano poza repozytorium.

## Wersja 95 · Gesty, historie i zabawy z Bobikiem

18 grudnia 2026 · [Zasady gier i zdjęcia z testów](wdrozenie-95.md) · YuFriend 0.1.0 (95) · zapis v19

**Przed aktualizacją.** Pobrano pełną kopię dokumentów Glorii. Po kolejnym autozapisie wersji 92 wykonano dwie identyczne kopie i sprawdzono odczyt, dwa zapisy oraz ponowne otwarcie na osobnej kopii. Przeszło 871 sprawdzeń. Gra i widget zachowały identyfikatory, zespół podpisujący oraz wspólną grupę danych. Wszystkie 120 skompilowanych skryptów gry było identycznych w aplikacji do testów i zwykłym wydaniu.

**iPhone 15 Pro Max.** Najpierw zainstalowano wariant uruchamiający testy w osobnym katalogu tymczasowym. Na ekranie 1290 × 2796 przeszły 233 z 233 sprawdzeń z symulowanym dotykiem i sterowanym czasem. Obejmowały klasyczne gry, odbiór piłki, podmuch, duet z zamianą ról, wybór miejsca na listek, powrót do niego i ślady łapek. Zapis główny i jego kopia pozostały identyczne. Usługa przypomnień odświeżyła dwa pomocnicze pliki bez zmiany ustawień.

**Zwykła wersja 95.** Obie instalacje wykonano na miejscu. Bezpośrednio przed i po każdej z nich zgadzało się 49 z 49 sum SHA-256. Gra uruchomiła główny zapis. Po dwóch kolejnych autozapisach uruchomiono ją ponownie i sprawdzono jeszcze jeden autozapis. Czasy wyniosły 24,89 s, 25,02 s i 24,87 s. Za każdym razem plik `pet.json.bak` odpowiadał poprzedniemu `pet.json` w tej samej sesji.

We wszystkich sprawdzonych zapisach zachowały się identyfikator Glorii, więź 224,5, 100 osiągnięć, wszystkie 110 wpisów w Albumie, zdjęcie, 9 umiejętności, znajomi, ogród i rekordy. Próba opieki pozostała wyłączona, a jej archiwum nie zmieniło się. Wersja 92 zapisała 2 podejścia podczas snu. Bobik ponownie położył się obok Glorii po restarcie. Licznik pozostał równy 2 także po następnym autozapisie. Odświeżyły się czas, potrzeby, emocje i rytm dnia. W pamięci Bobika przybyło wyłącznie oznaczenie bieżącej drzemki.

**Pozostałe testy.** Na Macu przeszło 59 z 59 zestawów logiki i 57 z 57 zestawów interfejsu. W przyspieszonym przebiegu 29 zestawów interfejsu zgłosiło przy zamykaniu zasoby niewycofane z pamięci. Powtórzenie ośmiu zestawów w zwykłym tempie, w tym testów Bobika, gier podwórkowych i przejścia przez furtkę, zakończyło się bez takich komunikatów. Osobny test Bobika wykonał 954 sprawdzenia przy 30, 60 i 120 klatkach na sekundę. Obejmował także obie kolejności prowadzenia przy kałuży, występy po zabawie z Figą, zmianę snu poza aplikacją i ochronę pełnego Albumu. Testy widgetu obejmowały 7035 sprawdzeń i 1055 porównań z Godotem. Przeszły również testy planowania i obsługi przypomnień.

## Wersja 92 · Gloria i Bobik

18 grudnia 2026 · [Zasady gier i nowe klatki](wdrozenie-92.md) · YuFriend 0.1.0 (92) · zapis v19

**Próba przed aktualizacją.** Podpis gry i widgetu zachowuje identyfikatory, zespół i grupę danych z wersji 89. Gra do prób na urządzeniu korzysta z osobnego katalogu tymczasowego. Porównanie pakietów potwierdziło zgodność wszystkich 118 skompilowanych skryptów gry.

**Kopia z iPhone’a.** Zabezpieczono 49 plików i porównano sumy SHA-256. Na kopii roboczej z użyciem pakietu danych z wersji 92 przeszło 871 sprawdzeń, w tym dwa odczyty i symulowane autozapisy. W odrębnej próbie dopisano wspomnienia Bobika, w tym rytm i piłkę przy tunelu. Po odczycie zachowały się osiągnięcia, zdjęcie, więź, umiejętności, rekordy i pliki archiwalnej próby. Nowa relacja z nieobecności zastąpiła najstarszą zgodnie z limitem dziesięciu wpisów cyklicznych. Kopia sprzed testu pozostała niezmieniona.

**Aktualizacja z 89 do 92 na iPhonie 15 Pro Max.** Po wznowieniu wersji 89 gra zapisała jedną nową relację o nieobecności. Zachowano obie kopie, sprzed wznowienia i bezpośrednio sprzed instalacji. Wariant testowy i zwykłą wersję 92 instalowano na miejscu, każdorazowo po porównaniu dokumentów z kopią. Przed pierwszym otwarciem po każdej z instalacji zgadzało się 49 z 49 sum SHA-256.

**Próba trzech gier.** Na ekranie 1290 × 2796 przeszło 128 ze 128 sprawdzeń z symulowanym dotykiem i sterowanym czasem na oddzielnym zapisie. Obejmowały powitanie, piłkę, dotknięcie gitary, gry, ponawianie rund, zdjęcie, przerwanie gry i odczyt wspomnień. Zapis główny i zapasowy Glorii pozostawały podczas próby identyczne. Usługa przypomnień odświeżyła dwa pliki pomocnicze. Ustawienia się nie zmieniły. [Podglądy na urządzeniu](wdrozenie-92.md) pokazują wyłącznie zapis testowy.

**Zwykła wersja 92.** Po otwarciu głównego zapisu potwierdzono dwa kolejne autozapisy po 24,93 i 25,01 s. Po ponownym uruchomieniu potwierdzono jeszcze dwa po 24,89 i 25,00 s. W każdym z czterech przypadków suma SHA-256 pliku `pet.json.bak` odpowiadała poprzedniemu `pet.json` w tej samej sesji. Po restarcie gra odnowiła oba pliki. Ich dane o postępach odpowiadały drugiemu autozapisowi, a czas, potrzeby, emocje i rytm dnia były już aktualne.

We wszystkich kontrolach zachowały się identyfikator Glorii, więź 224,5, 100 osiągnięć, wszystkie 110 wpisów w Albumie z chwili instalacji, zdjęcie, 9 umiejętności, znajomi, ogród, liczniki i rekordy. Próba opieki pozostała wyłączona, a jej archiwum bez zmian. Bobik położył się obok śpiącej Glorii i gra zapisała pierwsze wspomnienie. Po restarcie królik ponownie podszedł do legowiska. Wewnętrzny licznik spotkań przy drzemce rejestruje oba podejścia, nawet podczas tego samego snu. Nie zmienia to potrzeb ani więzi.

## Wersja 89 · Bobik i pięć gier na podwórku

18 grudnia 2026 · [Gry, sterowanie i zrzuty ekranów](wdrozenie-89.md) · YuFriend 0.1.0 (89) · zapis v19

**Aktualizacja z 86 do 89.** Zbudowano grę i widget z lokalnego projektu na gałęzi `main`. Zespół podpisujący, identyfikatory aplikacji i wspólna grupa danych pozostały takie same. Zabezpieczono prywatną kopię dokumentów Glorii. Obie instalacje wykonano na miejscu, każdą poprzedzając osobną kopią. W obu porównaniach przed pierwszym otwarciem zgadzało się 49 z 49 sum SHA-256.

**Próba na iPhonie 15 Pro Max.** Wariant testowy używał osobnego katalogu tymczasowego. Porównanie pakietów potwierdziło identyczną treść 114 skompilowanych skryptów gry. Na ekranie 1290 × 2796 przeszło 131 ze 131 sprawdzeń z symulowanym dotykiem i sterowanym czasem. Sprawdzono spotkanie z Bobikiem, pięć zabaw, rewanże i odczyt wyników. Po próbie właściwy zapis Glorii i jego kopia były identyczne jak przed nią. Usługa przypomnień odświeżyła dwa pliki pomocnicze. Zmieniły się czas obserwacji i kolejność kluczy w pliku stanu, ustawienia zostały takie same.

**Zwykła wersja 89.** Po przywróceniu zwykłego uruchamiania potwierdzono zapis przy przejściu w tło oraz dwa pełne automatyczne zapisy w osobnych przedziałach obserwacji. Trwały odpowiednio 24,9 i 25,0 s. Za każdym razem suma pliku `pet.json.bak` odpowiadała poprzedniemu `pet.json`. Po zamknięciu i ponownym uruchomieniu gry kopia wciąż dokładnie odpowiadała drugiemu autozapisowi. Zachowały się identyfikator Glorii, więź 224,5, 100 osiągnięć, 110 wpisów w albumie, zdjęcie, 9 umiejętności, znajomości, ogród, liczniki i rekordy. Próba opieki jest wyłączona. Zmieniły się czas, rytm dnia, potrzeby, samopoczucie i czas ostatniej propozycji zabawy. W grze podczas drzemki było widać Bobika obok legowiska.

**Po ponownym uruchomieniu** potwierdzono jeszcze dwa kolejne autozapisy bez przechodzenia w tło. Odstępy wyniosły 24,93 s i 25,02 s. W obu przypadkach plik zapasowy był identyczny z poprzednim głównym zapisem. Licznik przytuleń wzrósł o jedno względem kopii sprzed instalacji. Oba autozapisy zachowały nową wartość. Pozostałe liczniki aktywności, osiągnięcia i wpisy w albumie pozostały bez zmian.

**Dodatkowa kontrola na Macu.** Podpisany pakiet na prywatnej kopii danych po ponownym otwarciu przeszedł 871 kontroli. Testy widgetu obejmowały 7035 sprawdzeń i 1055 porównań z Godotem. Obserwacja widżetu na ekranie początkowym oraz ocena gry przez niezależnych graczy pozostają poza tym testem.

## Wersja 86 · pięć gier w domu

18 grudnia 2026 · [Gry, zrzuty ekranów i scenariusz próby na telefonie](wdrozenie-86.md) · YuFriend 0.1.0 (86) · zapis v19

**Aktualizacja z 85 do 86.** Xcode podpisał grę i widget. Zweryfikowano zespół, identyfikatory, grupę danych, profile i zgodność z iPhonem 15 Pro Max. Przed aktualizacją zabezpieczono prywatną kopię dokumentów. Po instalacji bez odinstalowywania wszystkie 49 plików miało te same sumy SHA-256 co przed nią. Główny zapis v19 zawierał 100 osiągnięć, 110 wpisów w albumie, 9 umiejętności, jedno zdjęcie i 224,5 punktu więzi. Próba opieki pozostała nieaktywna.

**Testy na Macu.** Podpisany pakiet gry przeszedł 871 kontroli w dwóch uruchomieniach na kopii danych z iPhone’a. Zapisana Gloria spała. Po obudzeniu na osobnej kopii udało się ukończyć pięć rund, wykonać autozapis i odczytać wyniki. Sprawdzono także 2885 warunków logiki minigier, 573 warunki interfejsu oraz 131 warunków dźwięku. Dodatkowa próba w Godocie przy rozmiarze 1290 × 2796 przeszła 195 kontroli, w tym przeciąganie widoku, dźwięk po dotknięciu gitary, wyciszenie i zmianę miejsca. Testy używały symulowanych zdarzeń dotykowych.

**Próba na iPhonie.** Po odblokowaniu na iOS 27.3 uruchomiono wersję 86 i potwierdzono dwa kolejne autozapisy. Następnie wariant testowy tej samej wersji rozegrał pięć rund na osobnym profilu w katalogu tymczasowym. Wszystkie 113 skryptów gry w obu pakietach miało identyczne sumy SHA-256. Przeszło [191 ze 191 kontroli](wdrozenie-86.md#wyniki-na-iphonie-15-pro-max) z automatycznymi gestami i sterowanym czasem. Po podwójnym dotknięciu gitary był aktywny jeden odtwarzacz i pojawiły się nuty. Balansu dźwięku z głośnika oraz wygody ręcznego sterowania nie oceniano. Przez cały test rozgrywek główny zapis i jego kopia na iPhonie pozostały identyczne.

**Po przywróceniu zwykłej wersji 86** i ponownym uruchomieniu aplikacja zapisała dane o 14.53.11, 14.53.36 i 14.54.01. Po obu autozapisach suma SHA-256 pliku `pet.json.bak` odpowiadała poprzedniemu `pet.json`. Zachowały się identyfikator Glorii, cały album, zdjęcie, umiejętności, osiągnięcia, więź, rekordy i liczniki gier. Próba opieki jest wyłączona. Dane po drugiej serii autozapisów zabezpieczono w oddzielnej kopii. Jej dwukrotny odczyt i próbne zapisy przeszły 871 kontroli.

W eksporcie pozostały ostrzeżenia znane z wersji 85. Godot dopasował rozmiar ikony i zgłosił brak opcji ekranu startowego. Skrypt tworzący portrety widgetu czyta pliki PNG bezpośrednio podczas przygotowania projektu. Xcode zgłosił dyrektywę w nagłówku szablonu oraz puste opisy uprawnień do aparatu, zdjęć i mikrofonu. Pięć gier domowych nie korzysta z tych uprawnień.

## Wersja 85 · dłuższa przerwa w opiece, widget i gry

18 grudnia 2026 · [Zasady i audyt wersji 85](wdrozenie-85.md) · YuFriend 0.1.0 (85) · zapis v19

**Instalacja na iPhonie 15 Pro Max.** 18 grudnia po ponownym podłączeniu przez USB potwierdzono wersję 81. Przed aktualizacją pobrano prywatną kopię całego katalogu Documents, zaczekano na świeży autozapis i zweryfikowano dwie identyczne kopie. Na oddzielnej kopii zapisu przeszło 871 kontroli wersji 85. Po aktualizacji w miejscu telefon zgłosił YuFriend 0.1.0 (85). Przed pierwszym startem zgadzały się sumy SHA-256 wszystkich 49 plików.

**Autozapis na urządzeniu.** Przy pierwszym i ponownym uruchomieniu zaobserwowano po dwa zapisy w odstępach około 25 sekund. W każdej z czterech par plik `pet.json.bak` miał taką samą sumę jak poprzedni `pet.json`. Dla zapisu z 18 grudnia potwierdzono 100 osiągnięć, 110 wpisów w albumie, zdjęcie, 9 umiejętności, stan więzi, rekordy, relacje oraz nieaktywną próbę. W danych psa zmieniały się czas, potrzeby i stan emocji. Wykonano i zweryfikowano prywatne kopie po autozapisach.

**Widget na ekranie początkowym.** Średni widget zweryfikowano dwukrotnie na fizycznym iPhonie. Po przejściu do tła proces gry pozostał aktywny w systemie, a stan widgetu zmienił się zgodnie z zapisem. Odczyty z obu ekranów pokryły się ze wszystkimi pięcioma wartościami obliczonymi z odpowiadających im plików gry. W obu przypadkach widoczne były imię, nastrój „Smutna” i prośba „Posiedzisz ze mną?”. Smutek występował już w zapisie wersji 81 przed instalacją.

| Godzina widgetu | Sytość | Energia | Czystość | Zabawa | Bliskość |
| --- | --- | --- | --- | --- | --- |
| 12:39 | 77% | 86% | 97% | 94% | 89% |
| 12:43 | 77% | 85% | 96% | 94% | 88% |

**Diagnostyka.** CoreDevice odmówił bezpośredniego eksportu pliku grupy aplikacji. Podczas dodatkowej diagnostyki LLDB na Macu uległ awarii i pierwszy proces gry przestał być widoczny. Ponowne uruchomienie bez debuggera, autozapisy oraz przejście do tła przebiegły prawidłowo. W dostępnych raportach awarii telefonu nie znaleziono wpisu YuFriend. Ostatnia kopia po wyjściu na ekran początkowy przeszła ponownie 871 kontroli. Test urządzenia obejmował widget średni.

**Zapis.** Test wykorzystał prywatną kopię z 16 grudnia. Suma SHA-256 każdego z 49 plików źródłowych pozostała bez zmian. Na odizolowanej kopii przeszły 863 kontrole po dwóch uruchomieniach gry, automatycznych zapisach i wznowieniach. Zachowały się identyfikator, 99 osiągnięć z wpisami, 9 umiejętności, zdjęcie, stan więzi oraz liczniki gier. Próba pozostała nieaktywna. Porównanie z wersjami 81 i 84 potwierdziło tę samą zmianę dziennej formy po zmianie daty. Logika widgetu i gra dały zgodne wyniki dla 9 długości nieobecności.

**Testy na Macu.** Przeszło 56 zestawów logiki. W pierwszym przebiegu UI 53 z 54 zestawów przeszły. Test komunikatów wykrył rozbieżność między opisem samopoczucia a ekranem „Dziś”. Po ujednoliceniu treści przeszedł także ten zestaw (23/23). Scenariusze powrotu na ekranach 320 × 640, 390 × 844 i 430 × 932 przeszły 60/60 kontroli. Testy korzystają z odrębnych katalogów danych. Dodatkowo na Macu załadowano zasoby i skrypty bezpośrednio z podpisanego pakietu iOS. Przeszło 20 zestawów logiki oraz 12 zestawów interfejsu, w tym zabawy grupowe, trening, kąpiel i powroty po długiej przerwie.

**iOS.** Logika widgetu przeszła 7035 kontroli obejmujących 1055 porównań z Godotem. Planista i kontroler przypomnień przeszły odpowiednio 3453 i 32 kontrole. W symulatorze iOS 27.2 wyrenderowano 18 podglądów SwiftUI w trzech rozmiarach na syntetycznych danych. Podglądy nie potwierdzają terminów wyświetlania na ekranie urządzenia.

## Wersja 84 · talenty, Mika i zabawy grupowe

16 grudnia 2026 · [Pakiety 82–84](wdrozenie-82-84.md) · YuFriend 0.1.0 (84) · zapis v19

**Stan urządzenia.** Przed pracami potwierdzono wersję 81 na iPhonie 15 Pro Max. Wykonano prywatną kopię wszystkich 49 plików `Documents` i potwierdzono sumy SHA-256. Telefon przestał być dostępny przed instalacją wersji 84. Aktualizacja i sprawdzenie autozapisu na urządzeniu pozostają do wykonania po ponownym podłączeniu i pobraniu bieżącego zapisu.

**Na kopii danych** z telefonu pakiet przeszedł 447 kontroli dwukrotnego wczytania i zapisu. Na osobnej kopii przeszło 481 kontroli obejmujących m.in. zabawy, znajomość z Miką, wspólne spotkanie i zapis toru. Zachowano wszystkie 99 osiągnięć, wcześniejsze wpisy, zdjęcie i umiejętności. Próba pozostała nieaktywna. Wyniki symulacji pozostały na Macu.

**Na Macu** przeszło 55/55 zestawów logiki. Cztery celowo wywołują błędy odczytu lub zapisu. W pełnym przebiegu interfejsu przeszło 51/52 zestawów. Powtórzenie testu kąpieli zakończyło się powodzeniem w 69 kontrolach. Dodatkowy test profilu przeszedł 30 kontroli na ekranach 320 i 430 px. Obejmuje pierwszeństwo raportu po pobudce, trzy możliwe odpowiedzi po schowaniu piłki oraz sześć talentów. Poza grą sprawdzono 6625 warunków widżetu i 1011 porównań z Godotem oraz 3454 warunki planera przypomnień i 32 kontrolera.

**W podpisanej aplikacji** sprawdzono podpisy gry i widżetu, identyfikatory, zespół, grupę danych oraz zgodność profili z telefonem. W pakiecie `YuFriend.pck` uruchomionym na Macu przeszło 18/18 zestawów logiki i 11/11 zestawów interfejsu. Piksele [planszy z 20 ujęciami](images/yu84-postacie.png) zgadzają się z renderem wykonanym bezpośrednio z tego pakietu. Nowa seria obejmuje 1316 kontroli logiki i 486 interfejsu w rozmiarach 320 × 640, 390 × 844 i 430 × 844. W teście Akademii dodano oczekiwanie na aktywację okna po zmianie rozmiaru. Gra wczytuje 42 nagrania, test dźwięku przeszedł 126 kontroli. Balans na głośniku telefonu wymaga odsłuchu.

## Wersja 81 · charakter, historie z wyborem i zabawa w trójkę

16 grudnia 2026 · [Pakiety 79–81](wdrozenie-79-81.md) · YuFriend 0.1.0 (81) · zapis v19

**Na iPhonie 15 Pro Max** potwierdzono aktualizację wersji 78 do 81 bez usuwania aplikacji. W czasie prac doszło spotkanie z Brunem, więc najnowsza kopia sprzed instalacji zawierała już 99 osiągnięć. Po instalacji, przed uruchomieniem, wszystkie 49 plików w `Documents` miało identyczne sumy SHA-256 jak w tej kopii. Wersję, podpisy, zespół, grupę danych, identyfikatory gry i widżetu oraz zgodność profili z urządzeniem sprawdzono przed instalacją.

**Uruchomienie i autozapis.** Po odblokowaniu telefonu uruchomiono grę i potwierdzono jej działanie na pierwszym planie. Ekran pokazał Glorię, nastrój „Radosna” i poziom więzi „Nierozłączni ♥ 3”. W działającym procesie potwierdzono dwa zapisy po ok. 24,99 s od poprzednich zmian. Pomiędzy nimi nastąpił dodatkowy zapis dotyczący interakcji. Przy każdej z tych trzech zmian `pet.json.bak` odpowiadał bajt w bajt poprzedniemu `pet.json`. Tożsamość psa, więź, komplet 99 osiągnięć, 109 wpisów, 9 umiejętności, zdjęcie, stan Akademii, postępy znajomości z Figą i Brunem, cechy oraz ogródek zostały zachowane. Próba pozostała nieaktywna. Kopie danych z telefonu znajdują się poza repozytorium.

**Na Macu** przeszły 54/54 zestawy logiki. W ostatnim pełnym przebiegu interfejsu przeszło 48/51 zestawów. Powtórzone osobno testy głaskania, gier w parze i w trójkę zakończyły się powodzeniem (38, 490 i 730 kontroli). Testy okien na Macu bywają niestabilne. W części przebiegów panel zamknął się w trakcie rozgrywki. Gry w parze i trójkę przeszły też bez powtórek w podpisanym pakiecie. Cztery testy logiki celowo wymuszają awarie odczytu lub zapisu. Widżet przeszedł 6625 sprawdzeń i 1011 porównań z Godotem, planer przypomnień 3454 kontrole, a kontroler 32. Pełne rozgrywki, wybory fabularne i gesty testowano na Macu. Na telefonie sprawdzono instalację, ekran główny oraz rzeczywisty zapis.

**W podpisanym pakiecie** uruchomionym na Macu przeszło 16/16 zestawów logiki oraz 13/13 zestawów interfejsu. Nowe zestawy zawierają 1237 kontroli logiki i 730 kontroli interfejsu na ekranach 320 × 640 i 390 × 844. Sprawdzono m.in. oba warianty pięciu przygód, wszystkie składy drużyny, grę bez punktów, odmowę zapisu, dotyk, przerwanie gestu, tryb obserwowania i podpisy zdjęć. Wczytano dotychczasowe 31 efektów dźwiękowych. Automatyczne testy nie oceniają brzmienia głośnika telefonu.

**Na izolowanych kopiach danych** wykonano po 447 kontroli przed aktualizacją, po instalacji i po autozapisie na telefonie. Dodatkowe 444 kontrole objęły historię Figi, drużynowe agility, piłkę w trójkącie i wspólną zabawę. W osobnej symulacji 90 kolejnych dni po 15 dniach zmieniano dominującą zabawę. Gra przechodziła przez wszystkie sześć stylów, zachowała wcześniejsze wpisy, zdjęcia oraz poziomy komend, a trzy znajomości osiągnęły najwyższy poziom. Przeszło 757 kontroli. Symulacja obejmowała aktywności i ponowny odczyt danych. Wyniki pozostały na Macu.

## Wersja 78 · charakter, historie i swobodna zabawa

16 grudnia 2026 · [Pakiety 76–78](wdrozenie-76-78.md) · YuFriend 0.1.0 (78) · zapis v19

**Na Macu** przeszły 53/53 zestawy logiki i 50/50 zestawów interfejsu. Cztery dotychczasowe testy wywołują celowe błędy odczytu i zapisu. Widżet przeszedł 6625 sprawdzeń i 1011 porównań z Godotem, planer przypomnień 3454, a kontroler 32. Po poszerzeniu przycisku na ekranie wyniku w widoku 320 px powtórzono pełną serię logiki i testy interfejsu w podpisanym pakiecie.

**W podpisanej aplikacji** sprawdzono identyfikatory, podpisy gry i widżetu, grupę danych oraz zgodność z poprzednią instalacją. Plik `YuFriend.pck` uruchomiony na Macu przeszedł 15/15 zestawów logiki oraz 12/12 zestawów interfejsu. Nowe zestawy obejmują 586 sprawdzeń logiki i 490 interfejsu w rozmiarach 320 × 640 i 390 × 844. Sprawdzono m.in. 15 rozdziałów, reakcje znajomych, rozwój charakteru, nowe gry w parze, pomoc, przerwanie gestu, anulowanie, brak podwójnego zapisu, cofnięcie zmian po błędzie, przejście od drzwi do wybranego psa i fotografowanie sceny. Gra wczytała wszystkie 31 nagrań. Test audio przeszedł 71 kontroli. Testy automatyczne nie oceniają balansu dźwięku na głośniku telefonu.

**Na osobnej kopii zapisu** przeszło 439 kontroli dotyczących odczytu, zapisu, wznowienia, zasobów i nieaktywnej próby. Druga kopia posłużyła do rozegrania piłki z Figą, slalomu, pierwszego rozdziału przygody Figi i spontanicznego odpoczynku z Luną. Zapis główny i zapasowy przeszły 435 kontroli, w tym odczyt nowych cech, rozdziału i wspomnienia. Wyniki symulacji pozostały na Macu.

**Na iPhonie** zainstalowano aktualizację z wersji 75 do 78 bez odinstalowania aplikacji. Bezpośrednio przed instalacją poprzednia wersja wykonała jeszcze autozapis. Zachowano obie kopie danych, w tym tę sprzed wymiany najstarszej z dziesięciu relacji o nieobecności. Po aktualizacji, przed uruchomieniem, wszystkie 49 plików w `Documents` miało identyczne sumy SHA-256 jak w najnowszej kopii. Na ekranie startowym widoczne były imię, poziom więzi z sercem, nastrój i wspomnienie podawania łapki. Scenariusze minigier i gesty sprawdzano na Macu. Podczas gry na telefonie zaobserwowano również trwającą rundę przeciągania liny.

**Kontrola autozapisu na telefonie.** Potwierdzono dwa cykle autozapisu po 25,012 s i 24,996 s od poprzednich zmian. Pomiędzy tymi zapisami trwała rozgrywka. Weryfikacja obejmowała tożsamość psa, wcześniejsze osiągnięcia i wpisy, zdjęcie, umiejętności, przyrosty liczników, postęp treningu, stan rośliny i nieaktywną próbę. W obu przypadkach kopia `pet.json.bak` odpowiadała bajt w bajt poprzedniemu plikowi `pet.json`. Podczas gry przybył wpis o Fidze, a w zapisie pojawiły się cechy charakteru i zaufanie do nowej znajomej. Wszystkie wcześniejsze wpisy Albumu były nadal obecne. Po treningu kopia zapisu przeszła 443 kontrole w podpisanym pakiecie na Macu. Kopie danych i zdjęcia z iPhone’a są poza repozytorium.

## Wersja 75 · znajomi, wspólne gry i Akademia

16 grudnia 2026 · [Pakiety 73–75](wdrozenie-73-75.md) · YuFriend 0.1.0 (75) · zapis v19

**Na Macu** przeszły 52/52 zestawy logiki i 49/49 zestawów interfejsu. Cztery dotychczasowe zestawy celowo wywołują błędy odczytu i zapisu. Widżet przeszedł 6625 sprawdzeń, w tym 1011 porównań z Godotem. Planer przypomnień przeszedł 3454 kontrole, a kontroler 32.

**Po eksporcie** podpisy gry i widżetu zweryfikowano wraz z zespołem, grupą danych, numerem wydania i identyfikatorami obu aplikacji. Bezpośrednio z pliku gry w podpisanej aplikacji na Macu przeszło 13 zestawów logiki i 10 zestawów interfejsu. Nowe zestawy obejmują 540 sprawdzeń logiki i 304 sprawdzenia interfejsu w rozmiarach 320 × 640 i 390 × 844. Sprawdzono m.in. wejście z domu na podwórko, spotkania z ośmioma gośćmi, zamianę ról, przerwanie gry, odmowę zapisu i dwukrotną pochwałę.

**Na osobnych kopiach danych** odczyt, autozapis, wznowienie sesji i zgodność z nieaktywną próbą przeszły 439 kontroli przed aktualizacją i ponownie po instalacji. W drugim teście rozegrano piłkę z Figą i slalom na kopii dotychczasowego zapisu. Po ponownym odczycie sprawdzono stan główny i zapasowy, zapis nowej przyjaźni, rekordu i etapu nauki, zachowanie dawnych osiągnięć oraz pozostałych umiejętności. Wszystkie 424 kontrole przeszły. Na iPhone’a nie przenoszono wyników testowych.

**Na iPhonie 15 Pro Max** zaktualizowano istniejącą aplikację z wersji 72 do 75. Sumy SHA-256 wszystkich 49 plików w katalogu Documents były identyczne przed instalacją oraz po niej, przed uruchomieniem. Na ekranie startowym widoczne były imię psa, serce i poziom więzi, spokojny sen oraz godzina pobudki. Piesek pozostał uśpiony. Gesty i rozgrywkę testowano na Macu.

**Po uruchomieniu** potwierdzono dwa kolejne autozapisy w odstępach 24,99 i 24,98 sekundy. Każdorazowo kopia zapasowa odpowiadała bajt w bajt poprzedniemu zapisowi głównemu. Zachowane zostały tożsamość psa, więź, wszystkie osiągnięcia wraz z wpisami, stopnie opanowania i forma sztuczek, rekordy, zdjęcia oraz dane rośliny. Nowa relacja o nieobecności zastąpiła najstarszą z dziesięciu ostatnich relacji. Archiwalna próba pozostała nieaktywna i niezmieniona. Po drugim autozapisie wykonano oddzielną kopię poza repozytorium i ponownie przeszło 439 kontroli na Macu.

## Wersja 72 · zabawy i wspólny pokaz

16 grudnia 2026 · [Pakiety 70–72](wdrozenie-70-72.md) · YuFriend 0.1.0 (72) · zapis v19

**Na Macu** przeszło 51/51 zestawów logiki i 48/48 zestawów interfejsu. Cztery testy celowo odtwarzają błędy odczytu i zapisu. Widżet przeszedł 6625 kontroli, w tym 1011 porównań z Godotem. Planer przypomnień przeszedł 3454 kontrole, a kontroler 32. Po ujednoliceniu nazwy berka w oknie i w menu ponownie przeszła pełna seria logiki oraz 56 sprawdzeń widoku wariantów.

**Po eksporcie** zweryfikowano podpisy aplikacji i widżetu oraz zgodność identyfikatorów, zespołu i grupy danych z wersją 69. Na Macu uruchomiono bezpośrednio z pliku gry w podpisanej aplikacji 12 zestawów logiki i 12 zestawów interfejsu. Wszystkie przeszły. Obejmują m.in. trening, pokazy, freestyle, tor na czas, podania, bańki, chowanego i pluskanie.

**Zgodność danych** sprawdzono na odizolowanych kopiach katalogu Documents z wersji 69. Dwa wczytania, autozapis, wznowienie sesji i kontrola archiwalnej próby przeszły 439 sprawdzeń. Na drugiej kopii ukończono pokaz, zapamiętano cztery ruchy i rozegrano trzy podania. Po dodaniu wyników psotnej liny i długiego slalomu ponowny odczyt potwierdził zachowanie siedmiu wcześniejszych rekordów, zdjęć, osiągnięć i umiejętności. Testowe wyniki pozostały w katalogu tymczasowym.

**Na iPhonie 15 Pro Max** zaktualizowano grę z wersji 69 do 72 w miejscu. Trzy kopie katalogu Documents po zapisie wersji 69 o 19:19:49 i kopia wykonana po instalacji, przed uruchomieniem, miały te same sumy SHA-256 dla wszystkich 49 plików. Po uruchomieniu gra wyświetliła główny ekran ze śpiącym pieskiem, sercem przy poziomie więzi i godziną pobudki. Piesek pozostał uśpiony. Scenariusze samych minigier sprawdzono na Macu.

**Autozapis na telefonie** wykonano o 19:20:38 i 19:21:03 po pierwszym zapisie o 19:20:13. Aplikacja działała bez restartu. Za każdym razem poprzedni plik główny miał identyczną sumę SHA-256 jak nowa kopia zapasowa. W stanie pieska zmieniły się wyłącznie czas, potrzeby, emocje i rytm dnia. Zachowano tożsamość, poziom więzi, wszystkie wpisy Albumu, osiągnięcia, zdjęcie, umiejętności, rekordy, ogród i nieaktywną próbę. Kopia pobrana po drugim autozapisie przeszła 439 kontroli na Macu. Prywatne kopie sprzed aktualizacji i po autozapisie znajdują się poza repozytorium.

## Wersja 69 · emocje, pamięć i mowa ciała

16 grudnia 2026 · [Pakiety 67–69](wdrozenie-67-69.md) · iPhone 15 Pro Max · aktualizacja w miejscu z wersji 0.1.0 (66) do 0.1.0 (69). Gra i widżet zachowały te same identyfikatory, zespół podpisujący i grupę danych.

**Na Macu** przeszło 49/49 zestawów logiki oraz 46/46 zestawów interfejsu. Cztery zestawy logiki celowo sprawdzają błędy zapisu lub odczytu. Widżet przeszedł 6625 kontroli, w tym 1011 porównań z Godotem. Planer przypomnień przeszedł 3454 kontrole, a kontroler 32. Testy obejmują pierwszeństwo leku przed głodem, powrót do karmienia po dawce i wygaszenie starego stanu wymuszającego smutek po nieobecności.

**Po eksporcie** 10 zestawów logiki z 785 sprawdzeniami i 14 zestawów interfejsu uruchomiono na Macu na pliku gry z podpisanej aplikacji iOS. Osobno sprawdzono odczyt i ponowny zapis na odizolowanych kopiach z telefonu. Każda kopia sprzed instalacji i po autozapisie przeszła 435 sprawdzeń. Scenariusze choroby, pocieszania i ruchu łap podczas snu odtworzono na testowych danych.

**Na iPhonie** dwie kopie po ostatnim autozapisie wersji 66 i kolejna kopia tuż przed instalacją miały te same sumy SHA-256. Po instalacji, przed uruchomieniem, wszystkie 48 plików pozostało identycznych. Po otwarciu widoczny był ekran „Dziś” z dotychczasowym poziomem więzi. Składnik energii używany w ocenie humoru wyrównał się z energią psa.

Gra zapisała stan o 18:21:55 i wykonała dwa kolejne autozapisy o 18:22:20 i 18:22:45. Po każdym poprzednia wersja była dostępna jako plik zapasowy. Porównanie potwierdziło zachowanie tożsamości, więzi, całego Albumu, osiągnięć, zdjęcia, umiejętności, rekordów, osobowości, ogrodu i archiwalnej próby. W danych psa zmieniły się wyłącznie czas, potrzeby, emocje i rytm dnia. Próba pozostała nieaktywna. Kopie prywatne pozostają poza repozytorium.

## Wersje 65 i 66 · pokój i podwórko Japandi

14 grudnia 2026 · [Widoki i zmiany w sterowaniu](interfejs-65.md). Przed aktualizacją na iPhonie 15 Pro Max połączone postępy Glorii były już w zapisie głównym v19. Wcześniejsza próba znajdowała się w osobnym katalogu bez znacznika aktywacji.

**Testy na Macu.** Przeszło 49/49 zestawów logiki oraz 45/45 zestawów interfejsu. Sprawdzono oświetlenie, kadrowanie na telefonach i tablecie, zegar, strefy dotyku, zaproszenia Glorii, sen i pobudkę. Widżet przeszedł 6618 kontroli, w tym 1011 porównań z grą. Planer przypomnień przeszedł 3454 kontrole, a kontroler 32.

**Testy eksportu iOS.** Pierwszy eksport ujawnił odwołanie do starego tła podwórka w widoku zabaw. Bańki, berek oraz frisbee korzystają teraz z nowych panoram. Poprawiono też ruch kamery po ukryciu powtórzonej prośby oraz szerokość panelu po powrocie z ogrodu. Na Macu uruchomiono bezpośrednio plik `YuFriend.pck` z podpisanej aplikacji. W wersji 65 przeszło 11 wybranych zestawów. W wersji 66 przeszło 12, w tym 149 kontroli scen Japandi i 26 kontroli rytmu dobowego.

**Kontrola na urządzeniu.** Obie instalacje wykonano jako aktualizacje w miejscu. Zweryfikowano podpisy aplikacji i widżetu, identyfikatory, grupy aplikacji i zgodność pakietu z eksportem. Po uruchomieniu wersji 65 i dwóch autozapisach na ekranie nocnym nadal powtarzały się godzina pobudki i przycisk „Obudź”. Znacznik legowiska nachodził na psa. Wersja 66 usuwa te powtórzenia i ukrywa znaczniki przedmiotów zasłaniające Glorię.

**Test Albumu.** Podczas pierwszego przebiegu paczki 66 okno Godota na Macu utraciło aktywność po zamknięciu okna dekoracji. Gra wstrzymała dekodowanie zdjęć, a test próbował otworzyć nieaktywną miniaturę. Po powrocie na pierwszy plan zdjęcie otworzyło się poprawnie. Test obejmuje teraz oba stany i czeka na wczytanie miniatury. Trzy osobne powtórzenia na tym samym pakiecie zakończyły się powodzeniem.

**Wynik na iPhonie.** Urządzenie potwierdziło wersję 0.1.0 (66) o 22:08. Po otwarciu widoczny był ekran główny „Dziś”, poziom „Nierozłączni ♥3”, jedna godzina pobudki i jeden przycisk „Obudź”. Znacznik legowiska zniknął znad Glorii. Nie budzono Glorii do rozgrywki. Wersje dzienne, podwórko i zabawy sprawdzono na Macu.

**Dane Glorii.** Przy obu aktualizacjach, przed pierwszym uruchomieniem, wszystkie 48 plików w `Documents` miało identyczne sumy SHA-256 jak w kopii bezpośrednio sprzed instalacji. W wersji 66 gra załadowała stan o 22:08:23. Dwa kolejne zapisy nastąpiły o 22:08:48 i 22:09:13. Poprzedni plik główny za każdym razem stawał się kopią `pet.json.bak`. Na izolowanych kopiach przed i po aktualizacji wykonano po 435 kontroli, w tym dwukrotne otwarcie zapisu w pakiecie 66.

W porównaniu ze stanem sprzed wersji 65 zachowały się wszystkie 96 osiągnięć, 106 wpisów, zdjęcie, umiejętności, więź, rekordy, dekoracje i ogródek. W danych psa zmieniły się wyłącznie czas, bieżące potrzeby, emocje i odpoczynek. Pliki próby są identyczne i próba pozostaje wyłączona. Kopie, manifesty i zrzuty z fizycznego urządzenia znajdują się poza repozytorium.

## Build 64 · uproszczenie interfejsu i instalacja na iPhonie 15 Pro Max

14 grudnia 2026 o 21:02 zainstalowano YuFriend 0.1.0 (64) na fizycznym iPhonie jako aktualizację wersji 62. Odczyt aplikacji z urządzenia potwierdził numer 64. Podpisy aplikacji i widżetu zweryfikowano przez `codesign`. Identyfikatory, zespół i grupa aplikacji odpowiadają wersji 62. Zawartość pakietu gry w podpisanej aplikacji jest identyczna z eksportem Godota.

**Zachowanie postępów.** Przed pracami i bezpośrednio przed instalacją skopiowano Documents. Po instalacji, przed uruchomieniem, pobrano katalog jeszcze raz. Trzy manifesty SHA-256 są identyczne dla 47 z 47 plików. Obejmują zapis główny v18, aktywną próbę v19, ich kopie, znacznik aktywnej próby, zdjęcia, rekordy, ustawienia i archiwa. Oryginały, kopie i dane kontrolne z telefonu pozostają poza historią Git.

**Kontrole na Macu.** Przeszło 49/49 zestawów logiki oraz 44/44 zestawy interfejsu. W pierwszym przebiegu nie przeszły próba baniek i sprawdzenie ulubionych głasków w dawnym miejscu profilu. Bańki przeszły dwukrotnie osobno i w powtórzonym pełnym przebiegu. Test profilu sprawdza widoczną informację obok ulubionej nagrody. Dwa testy przy zamykaniu sceny używają teraz wspólnej procedury zwalniania dźwięku. Widżet przeszedł 6618 kontroli, w tym 1011 porównań z grą. Planer przypomnień przeszedł 3454 kontrole, a kontroler 32.

Z pakietu podpisanej aplikacji na Macu przeszło także 371 kontroli na syntetycznych zapisach. Objęły 69 sprawdzeń kąpieli, 31 mapy, 49 uproszczeń interfejsu, 82 Albumu i pamiątek, 66 próby opieki oraz 74 wyboru gier i sterowania. Są to powtórzenia sześciu zestawów interfejsu.

Na odizolowanej kopii danych pobranych z telefonu po instalacji wykonano z tego samego pakietu 31 kontroli. Obejmują odczyt obu zapisów i obu plików zapasowych, serce w nagłówku, aktywną próbę, trening, profil, podgląd zdjęcia, symulację błędu zapisu i bezpieczny powrót po ponowieniu. W próbie otwarcia starszego zapisu na Macu zachowano oryginał v18, opanowanie dziewięciu sztuczek, więź, zdjęcia i osiągnięcia. Sprawdzono osobno, że aktualizacja formy treningowej wynika wyłącznie ze zmiany dnia. Na telefonie przy instalacji nie przełączano zapisów. [Opis interfejsu i zrzuty na danych testowych](interfejs-64.md).

**Uruchomienie i automatyczny zapis na iPhonie.** Po odblokowaniu urządzenia 14 grudnia o 21:20 otwarto wersję 64. Bezpośrednio przed uruchomieniem 47 z 47 plików nadal miało identyczne sumy SHA-256 jak przed instalacją. Dwa zrzuty z telefonu pokazują aktywną próbę, nazwę Gloria, poziom „Nierozłączni ♥3”, prośbę o przytulenie po pobudce i późniejszy odpoczynek przy miskach. Ten sam proces działał po ponad minucie.

Zapis aktywnej próby z 21:21:24 nastąpił 24,98 s po poprzednim. Poprzedni plik trafił bez zmian do `.bak`. W tym cyklu zmieniły się tylko czas, potrzeby i stan emocjonalny. W porównaniu ze stanem sprzed instalacji zachowały się oba zestawy dziewięciu umiejętności i ich forma, więź, trwałe osiągnięcia i wspomnienia, pliki zdjęć, rekordy, ustawienia, dekoracje i ogródek. Główny zapis i jego kopia są identyczne bajt po bajcie. Przy otwarciu próby nowa relacja „Kiedy Cię nie było” zastąpiła najstarszy z dziesięciu bieżących wpisów zgodnie z regułą Albumu. Odczyt stanu przypomnień wskazywał 23 oczekujące pozycje.

Po automatycznym zapisie na Macu ponownie przeszło 31 kontroli na odizolowanej kopii pobranej z urządzenia. Na telefonie sprawdzono uruchomienie, zachowanie psa na ekranie oraz zapis. Nie rozgrywano rund ani nie przełączano zapisów. Kopie, zrzuty i wyniki pozostają lokalnie w `exports/ios-64/`.

## Build 63 · łazienka i panoramy · weryfikacja lokalna

14 grudnia 2026 wykonano eksport Godota i kompilację Debug w Xcode dla urządzenia iOS z wyłączonym podpisywaniem. Zarówno aplikacja, jak i rozszerzenie widżetu wskazują wersję 63. Pakiet PCK w aplikacji był identyczny z wynikiem eksportu. Na Macu uruchomiono z niego scenariusze łazienki i mapy na tymczasowych danych. Wszystkie 102 sprawdzenia przeszły. [Wyniki audytu i porównania ekranów](audyt-interfejsu-63.md).

Wersja 63 nie została zainstalowana na iPhonie. Ostatnie potwierdzone uruchomienie na urządzeniu dotyczy wersji 62. W kolejnej próbie na telefonie warto sprawdzić powolny ruch jednym palcem, położenie narzędzi względem dłoni oraz odłożenie telefonu przed ukończeniem kąpieli.

## Build 62 · serce przy poziomie więzi

14 grudnia 2026 dodano do obu odmian Nunito znak U+2665 z [ikony serca gry](../scripts/ui/game_icons.gd). Gra używa go również w szczegółach więzi i tekstach zapisanych wcześniej w Albumie. Zmiana dotyczy wyświetlania. Wartości więzi, progi i format zapisu v19 pozostają bez zmian.

[Test interfejsu](../tests/ui_bond_hearts.gd) sprawdza dostępność znaku i kolorowe piksele serca przy bieżącym poziomie oraz następnym celu na ekranie 320 px. Z pakietu podpisanej aplikacji wykonano lokalnie 26 kontroli na odizolowanej kopii obu zapisów, w tym kontrolę widocznego serca na ekranie o szerokości 430 px. Zweryfikowano też podpis aplikacji i rozszerzenia widżetu oraz zgodność grupy danych z wersją 61.

**Wynik na iPhonie 15 Pro Max.** 14 grudnia 2026 o 20:10 zainstalowano YuFriend 0.1.0 (62) jako aktualizację wersji 61. Odczyt z telefonu potwierdził numer 62. Na zrzucie z urządzenia widać „Nierozłączni ♥3”. W obszarze serca poprzedni zrzut zawierał 0 czerwonych pikseli, a nowy 562.

Przed aktualizacją wykonano dwie niezależne kopie katalogu Documents. Sumy SHA-256 wszystkich 47 plików były identyczne w obu kopiach i bezpośrednio po instalacji. Gra otworzyła aktywną próbę opieki. Po uruchomieniu i po automatycznym zapisie około 25 sekund później potwierdzono zachowanie więzi, dziewięciu komend, osiągnięć, wpisów w Albumie, zdjęć, rekordów i ustawień w obu zapisach. Pliki głównego zapisu i jego kopii pozostały identyczne. Zmieniły się tylko zapis próby i jego kopia oraz dwa pliki stanu przypomnień. Kopie i zrzuty pozostają poza historią Git.

**Testy lokalne.** Przeszło 215 sprawdzeń więzi, 49 z 49 zestawów logiki i 43 z 43 zestawów interfejsu w końcowym przebiegu. Wcześniejsze przebiegi bez trybu okna zawsze na wierzchu wykazały niestabilność testów `ui_ambient` i `ui_stage2`. Dla `ui_ambient` odtworzono błąd podczas utraty aktywności okna. Dodatkowy test symulatora iOS 27.2 nie doszedł do uruchomienia gry. Dostarczona biblioteka Godota dla symulatora zawiera tylko kod x86_64, a ten symulator wymaga arm64. Wersję arm64 na telefon sprawdzono na fizycznym urządzeniu.

## Aktualizacja z buildu 58 do 61

14 grudnia 2026 na fizycznym iPhonie 15 Pro Max zainstalowano YuFriend 0.1.0 (61) w miejscu wersji 58, bez odinstalowania aplikacji. Informacje z urządzenia potwierdziły numer 61. Podpis, grupa aplikacji oraz identyfikator odpowiadały poprzedniej instalacji.

Przed pracami i bezpośrednio przed instalacją skopiowano Documents. Po instalacji porównano sumy SHA-256 wszystkich 47 plików, w tym dwóch zapisów, kopii, znacznika aktywnej próby, zdjęć, rekordów i ustawień. Wszystkie były identyczne. Główna gra i próba opieki pozostają rozdzielone. Widżet i przypomnienia korzystają z zapisu głównego. Kopie i logi znajdują się lokalnie poza historią Git.

Po odblokowaniu telefonu o 19:42 uruchomiono build 61. Zrzut z fizycznego urządzenia potwierdził powrót do pokoju w aktywnej próbie, planowy sen do 21:00 i brak okna wymuszającego wybór scenariusza. Po ponad minucie działał ten sam proces. Pierwszy automatyczny zapis nastąpił po około 25 sekundach.

Dwie kolejne kopie Documents po uruchomieniu zawierały wszystkie 47 plików. Plik główny i jego kopia pozostały identyczne bajt po bajcie. W aktywnej próbie zachowały się tożsamość psa, więź, dziewięć komend i ich forma, wszystkie trwałe osiągnięcia i wspomnienia, pliki zdjęć, ogródek, rekordy i ustawienia. Gra rozliczyła nieobecność. Nowa relacja z powrotu zastąpiła najstarszy z dziesięciu bieżących wpisów w Albumie. Włączone przypomnienia miały 23 oczekujące pozycje. Ich doręczenie wymaga osobnego sprawdzenia.

Na odizolowanej kopii pobranej po automatycznym zapisie przeszły 22 dodatkowe sprawdzenia w Godocie na Macu z pakietu PCK podpisanej aplikacji. Obejmowały odczyt obu zapisów i obu kopii zapasowych, profil, „Dziś”, trening, zdjęcie w Albumie i powrót do głównego psa po wymuszonej awarii zapisu. Na urządzeniu pozostawiono aktywną próbę i śpiącego psa. [Pakiety i zakres kontroli](wdrozenie-59-61.md).

**Usterka wizualna.** Na zrzucie z iPhone’a w nagłówku „Nierozłączni 3” brakuje serca przed cyfrą. Poziom jest obliczany prawidłowo. Dołączony Nunito nie zawiera znaku U+2665. Poprawkę zawiera build 62.

## Historia instalacji

15 listopada 2026 zainstalowano wersję 0.1.0 (1) na fizycznym iPhonie 15 Pro Max z iOS 27.2. Użytkownik zatwierdził zaufanie do dewelopera i potwierdził działanie gry. Odczyt kontenera aplikacji potwierdził `pet.pet_name: Gloria` i `schema_version: 2`.

- Preset: `iOS Gloria Playtest` w [export_presets.cfg](../export_presets.cfg).
- Bundle ID: `com.maciejkempisty.yufriend.playtest`, osobisty zespół `P665WUWCN4`.
- Cecha eksportu `gloria_playtest` nadaje imię wyłącznie nowemu psu. Istniejące zapisy zachowują imię i postępy.
- [Ikona](../assets/art/app/yufriend-icon-v1.png) powstała we wbudowanym ImageGen; [prompt](../assets/art/app/yufriend-icon-v1-prompt.txt) zachowano obok. Oryginał ma 1254 × 1254 px; eksporter Godota generuje wymagane rozmiary ikon, w tym 1024 × 1024.
- Szablon iOS pochodzi z oficjalnego pakietu Godot 4.7.2. Suma SHA-256 całego pobranego pakietu: `f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011`.

Eksport wymaga `textures/vram_compression/import_etc2_astc=true`. Projekt używa [oficjalnego eksportera iOS](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_ios.html).

```sh
'/Applications/Godot.app/Contents/MacOS/Godot' --headless --path . --editor --quit
mkdir -p exports/ios
'/Applications/Godot.app/Contents/MacOS/Godot' --headless --path . --export-debug 'iOS Gloria Playtest' exports/ios/YuFriend.zip
```

Otwórz `exports/ios/YuFriend.xcodeproj`, wybierz swój telefon, podpisywanie automatyczne i Run. Preset eksportuje projekt Xcode; nie tworzy sam podpisanego IPA. Do aktualizacji używaj tego samego bundle ID i zespołu, bez odinstalowywania gry. Przed ponownym eksportem zachowaj ewentualne ręczne zmiany projektu Xcode; źródłem ustawień jest preset Godota.

Bieżący profil deweloperski wygasa 22 listopada 2026 o 13:24 czasu warszawskiego. W razie potrzeby ponownie podpisz i zainstaluj aplikację jako aktualizację. Eksport zgłosił automatyczną zmianę rozmiaru ikony oraz ostrzeżenie o brakującym ustawieniu `application/boot_splash/fullsize`; kompilacja Xcode i kontrola podpisu zakończyły się powodzeniem.

Weryfikacja obejmuje instalację, uruchomienie potwierdzone przez użytkownika i odczyt zapisu Glorii, a także 104 testy logiki na Macu po zmianie. Pełny test gestów, przerw w działaniu aplikacji, powrotu następnego dnia i wyglądu na telefonie pozostaje do wykonania.

## Aktualizacja 0.1.0 (2) — płynne przesuwanie

Poprawka usuwa przesuwanie kamery co cały powiększony piksel grafiki. `RoomView` renderuje dodatkowy piksel marginesu z każdej strony, a `room_scroll.gdshader` przesuwa próbkowanie gotowego obrazu o pojedyncze piksele ekranu. Zachowane są ostre krawędzie, całkowite powiększenie i zgodność dotyku z widocznymi przedmiotami. Margines nie powiększa widocznego świata ani nie wymaga ponownego rysowania tła co klatkę.

Test pulpitu przy 1080 × 2340 obejmuje wolny gest, brak skoku po puszczeniu palca, porównanie przesunięcia tła o jeden piksel między wyrenderowanymi klatkami oraz równe bloki kolorów przy przesuniętej kamerze. Wynik: 109 sprawdzeń UI i 38 importu/animacji. Subiektywna płynność na iPhonie wymaga potwierdzenia użytkownika po aktualizacji. Przed aktualizacją wykonano kopię zapisu Glorii.

Aktualizacja (2) została zainstalowana i uruchomiona na iPhonie. Odczyt zapisu po aktualizacji potwierdził ten sam identyfikator Glorii.

## Aktualizacja 0.1.0 (3) — muzyka

Dodano ścieżkę z `video2.mp4`, ciche odtwarzanie w pętli, pauzę po zawieszeniu aplikacji i zapamiętywany przełącznik w Profilu. Źródła opisuje [katalog muzyki](../assets/audio/music/README.md). 115 sprawdzeń UI obejmuje pełną długość nagrania, przejście przez punkt pętli, pauzę/wznowienie oraz zachowanie wyciszenia po ponownym uruchomieniu. Odsłuch na telefonie pozostaje do oceny użytkownika.

Wersja (3) została zainstalowana i uruchomiona na iPhonie; odczyt kontenera potwierdził zachowanie identyfikatora Glorii i jej umiejętności.

## Aktualizacja 0.1.0 (4) — efekty ElevenLabs

Dodano [20 krótkich nagrań](../assets/audio/sfx/README.md), wyzwalanie efektów przez faktyczne czynności i ruch oraz osobne wyciszenie efektów w Profilu. Trzy nagrania odbicia piłki są rezerwą; obecny ruch korzysta z odgłosu toczenia. W tle efekty zatrzymują się, a muzyka pozostaje niezależna. Gra nadal działa offline.

Eksport i kompilacja Xcode zakończyły się powodzeniem. Wersję (4) zainstalowano jako aktualizację i uruchomiono przez `devicectl`. Kopie kontenera przed i po potwierdziły imię Gloria, ten sam identyfikator, umiejętności i format zapisu 2. Testy na macOS: 104 domenowe, 38 sprite’ów i 131 UI. **Naturalność nagrań oraz balans efektów z muzyką na iPhonie wymagają odsłuchu użytkownika**; sama instalacja i testy tego nie potwierdzają.

## Aktualizacja 0.1.0 (5) — korekta treści efektów

Po zgłoszeniu szczekania podczas spaceru wymieniono 11 nagrań, w tym wszystkie cztery kroki. Przypisanie `step → paw_wood` było poprawne; błędna była treść części wygenerowanych próbek. Kroki mają teraz 160 ms i test ogranicza ich długość, aby nie nakładały się podczas marszu. Szczegóły i ograniczenia kontroli akustycznej opisuje [katalog efektów](../assets/audio/sfx/README.md).

164 sprawdzenia UI i efektów zakończyły się bez błędów. Sprawdzono też format i sumy źródeł/wyników wszystkich 20 nagrań. Eksport, kompilacja Xcode, instalacja wersji (5) i uruchomienie na iPhonie zakończyły się powodzeniem. Kopie kontenera przed i po aktualizacji potwierdziły tę samą Glorię i jej umiejętności. Instalacja nie zastępuje odsłuchu: nowe brzmienie spaceru, cicha pielęgnacja i toczenie piłki pozostają do oceny użytkownika na głośniku telefonu.

Wersja telefonu (5) zawierała również równoległe lokalne zmiany interfejsu i życia psa. Wynik 164 dotyczy tamtego pełnego katalogu; publikacja audio wydziela tylko obsługę i nagrania dźwięków. Zapis Glorii na telefonie ma po tych równoległych zmianach wersję 3, podczas gdy sam commit audio nie zmienia schematu zapisu. Nie instaluj starszego schematu na tej Glorii bez zgodnej obsługi migracji.

Wydzielony zakres audio przed publikacją sprawdzono osobno na bazie `c23df29`: **274/274** (104 logiki, 38 animacji, 132 UI). Obejmuje komplet 20 nagrań, kroki tylko podczas ruchu, limit 160 ms, brak dźwięku po odrzuconej opiece, zatrzymanie efektów w tle oraz niezależne wyciszenie. Te testy nie stanowią oceny naturalności nagrań.

## Aktualizacja 0.1.0 (6) — szczekanie i pisk przy głaskaniu

15 listopada 2026 zainstalowano i uruchomiono wersję (6) na iPhonie 15 Pro Max „MagicPhone”, jako aktualizację tego samego bundle ID i zespołu. Szczek jest związany z początkiem animacji `bark_stand`, również przy drzwiach. Przyjęte głaskanie odtwarza szelest sierści oraz jeden z dwóch nowych pisków ElevenLabs, z odstępem co najmniej 1,2 s. Wyciszenie efektów i zatrzymanie w tle nadal obowiązują.

Przed instalacją zachowano pełny kontener w `exports/iphone-backups/2026-11-15-before-v6/`. Odczyt `Documents` po uruchomieniu, w `exports/iphone-backups/2026-11-15-after-v6/`, potwierdził zachowanie identyfikatora, imienia Glorii, osobowości i wszystkich umiejętności. Aktualizacja zawiera bieżące lokalne zmiany gry, w tym migrację zapisu 3 → 4; oryginalny zapis pozostaje również na telefonie jako `pet.json.v3`. Migrację rzeczywistej kopii Glorii sprawdzono przed instalacją.

Eksport w `exports/ios-audio-v6/`, kompilacja Xcode i kontrola podpisu zakończyły się powodzeniem. Zainstalowana aplikacja zgłasza build 6 i pozostała uruchomiona po kontroli. Pakiet aplikacji ma tę samą sumę SHA-256 co sprawdzony eksport, zawierający komplet 22 efektów (trzy szczeki i dwa piski). Przeszły **282 sprawdzenia bez okna**: 111 logiki/zapisu, 42 życia psa, 58 zabaw, 38 animacji i 33 audio. Wyniki i potwierdzenia instalacji zapisano w `exports/ios-audio-v6/evidence/`. Odsłuch pisków, szczekania i ich balansu na głośniku telefonu pozostaje próbą użytkownika.

## Aktualizacja 0.1.0 (7) — kadr pośredni i krótsza historia relacji

15 listopada 2026 zainstalowano build 7 na iPhonie 15 Pro Max „MagicPhone” jako aktualizację tego samego bundle ID i zespołu. Eksport, kompilacja Xcode, weryfikacja podpisu i uruchomienie zakończyły się powodzeniem. Zrzut 1290 × 2796 z fizycznego urządzenia pokazuje Glorię, miskę i piłkę jednocześnie w domyślnym kadrze. Przegląd całego pokoju nadal służy jako mapa; głaskanie i trening zachowują dodatkowe zbliżenie.

Pełna kopia kontenera sprzed aktualizacji: `exports/iphone-backups/2026-11-15-before-v7/`. Kopia `Documents` po uruchomieniu: `exports/iphone-backups/2026-11-15-after-v7/`. Porównanie potwierdziło to samo imię, identyfikator, ziarno osobowości, cechy, umiejętności i kamienie milowe. Oryginalne pliki pozostają w kopii. Format nadal wynosi 4; starszy album do 240 wpisów jest odczytywany przed ograniczeniem bieżących relacji do 10.

Dowody eksportu, budowania, instalacji, uruchomienia, zrzut i porównanie danych: `exports/ios-room-v7/evidence/`. Testy pulpitu: **531/531**. Kontrola sprzętowa obejmowała instalację, uruchomienie, obraz domyślnego kadru oraz trwałość danych; nie zastępuje ręcznej oceny wygody gestów, całej ścieżki treningu ani odsłuchu.

## Aktualizacja 0.1.0 (8) — widget iPhone’a

15 listopada 2026 podpisano, zainstalowano i uruchomiono build 8 z natywnym rozszerzeniem WidgetKit: małym, średnim i prostokątnym na ekran blokady. Aplikacja i rozszerzenie mają wspólną App Group. [Źródła, eksport i instrukcja dodania](widget-ios.md).

Po zgodzie użytkownika zabezpieczono wyłącznie `Documents/pet.json` w `exports/iphone-backups/2026-11-15-before-v8/`. Plik po uruchomieniu w `exports/iphone-backups/2026-11-15-after-v8/` potwierdził tę samą Glorię, identyfikator, osobowość, cechy, umiejętności, więź i osiągnięcia. Format zapisu nadal wynosi 4. `exports/ios-widget-v8/state-verification.json` zawiera wyniki porównania; obok są potwierdzenia instalacji, uruchomienia i wersji 8 z właściwą grupą.

1525 sprawdzeń modelu Swift obejmuje 252 porównania prognozy z rzeczywistym `NeedsSystem` Godota. Cztery dodatkowe testy natywnego mostu na symulatorze sprawdziły aktualizacje pliku, uszkodzony zapis i późny zapis po wejściu w tło. Obejrzano natywne widoki mały, średni i śpiącego psa z długim imieniem. Pełny eksport gry nie zlinkował się dla symulatora arm64 z powodu architektury biblioteki Godota, dlatego podgląd uruchamiano niezależnie od silnika.

System iOS odmówił zewnętrznego odczytu `pet-widget.json` z głównego katalogu App Group przez `devicectl` (polityka kontenera, błąd 11007). Później, 15 listopada 2026, użytkownik ręcznie potwierdził poprawne imię Glorii i potrzeby po dodaniu widgetu, wykonaniu opieki i powrocie na ekran początkowy. Nie jest to odczyt grupowego pliku przez narzędzia ani sprawdzenie wszystkich rozmiarów widgetu.

## Aktualizacja 0.1.0 (9) — zegar ścienny

15 listopada 2026 zbudowano, podpisano, zainstalowano i uruchomiono build 9 na iPhonie 15 Pro Max „MagicPhone”. Aktualizacja zachowuje bundle ID, zespół i rozszerzenie WidgetKit (również build 9). Zegar obok portretu pieska pokazuje lokalny czas systemowy trzema wskazówkami. Zrzut z urządzenia potwierdził jego widoczność; testy interfejsu na komputerze zakończyły się wynikiem **238/238**.

Kopie wyłącznie `Documents/pet.json` przed i po instalacji znajdują się w `exports/iphone-backups/2026-11-15-before-v9/` i `exports/iphone-backups/2026-11-15-after-v9/`. Porównanie potwierdziło zachowanie Glorii, identyfikatora, ziarna osobowości, cech, umiejętności, osiągnięć, więzi i formatu zapisu 4. Eksport, log kompilacji, potwierdzenia instalacji i uruchomienia, odczyt wersji, wyniki porównania oraz zrzut `iphone-clock.png` zapisano w `exports/ios-clock-v9/`. Pakiet gry w aplikacji jest identyczny ze sprawdzonym eksportem zawierającym skrypt zegara. Nie zmieniano systemowej godziny telefonu w ramach tej kontroli.

## Aktualizacja 0.1.0 (10) — lokalne przypomnienia

15 listopada 2026 zbudowano, podpisano, zainstalowano i uruchomiono aktualizację z [dobrowolnymi przypomnieniami głosem psa](powiadomienia-ios.md). Użytkownik potwierdził włączenie opcji w grze i zgodę iOS. Natywny status z telefonu potwierdził `enabled: true`, `status: on`, `pending: 0`; nie jest to dowód doręczenia komunikatu. Domyślne wyłączenie przed zgodą również potwierdzono odczytem (`off`, zero oczekujących).

Kopie zapisu przed i po instalacji: `exports/iphone-backups/2026-11-15-before-v10/` oraz `exports/iphone-backups/2026-11-15-after-v10/`. Porównano istniejące pola identyfikatora, imienia, `personality_seed`, cech, umiejętności, osiągnięć i więzi; są zachowane, a format pozostał w wersji 4. Suma pakietu gry w aplikacji odpowiada eksportowi. Potwierdzenia i `state-verification.json` znajdują się w `exports/ios-reminders-v10/`, obok statusów przypomnień i kopii ich licznika.

Nowy zakres ma **403** sprawdzenia, istniejąca gra **649**, widget **1525**. Powtórzenie instalatora nie tworzy dodatkowych targetów, kopii źródeł ani wywołania startowego. Kontrola podpisu aplikacji i rozszerzenia przeszła. Kompilacja najpierw zatrzymała się z powodu braku miejsca na SSD; nieudany cache tej próby usunięto, a udany build powstał w `/tmp/yufriend-reminders-v10-build/`. Log sukcesu zachowano jako `exports/ios-reminders-v10/build-success.log`. Ostrzeżenia pełnego eksportu dotyczą generowanych przez Godota nagłówków i pustych opisów uprawnień kamery, mikrofonu i zdjęć; natywne źródła przypomnień przechodzą kontrolę typów z ostrzeżeniami jako błędami.

Pozostaje ręczna próba rzeczywistego doręczenia, otwarcia gry z komunikatu oraz zachowania przy Trybie skupienia. Nie skracano produkcyjnego minimum 30 minut ani nie zmieniano potrzeb Glorii w pliku, żeby wywołać alarm testowy.

## Aktualizacja 0.1.0 (11) — bezpieczny ekran ustawień

15 listopada 2026 po zgłoszeniu nachodzenia ustawień na Dynamic Island i braku dostępnego wyjścia zastąpiono osobne okno dialogowe panelem w obszarze gry. Panel korzysta ze współrzędnych i bezpiecznych marginesów głównego interfejsu. Nagłówek z przyciskiem „Zamknij” oraz dolny przycisk „Wróć do pokoju” są poza przewijaną treścią. Oba mają pola dotykowe o wysokości co najmniej 44 punktów.

**Użytkownik potwierdził na iPhonie**, że ustawienia mieszczą się pod Dynamic Island i da się z nich wyjść. Build 11 zbudowano, podpisano, zainstalowano i uruchomiono na tym samym urządzeniu. Testy: **52/52** sprawdzenia ustawień w sześciu układach z marginesami i skalowaniem 2×/3× oraz **302/302** dotychczasowe sprawdzenia UI. Obejrzano zrzuty pionowego i poziomego panelu.

Kopie `pet.json` przed i po aktualizacji znajdują się w `exports/iphone-backups/2026-11-15-before-v11/` i `exports/iphone-backups/2026-11-15-after-v11/`. Porównanie potwierdziło zachowanie identyfikatora, imienia, ziarna osobowości, cech, umiejętności, osiągnięć, więzi i schematu 4. Dowody instalacji, uruchomienia, testów i porównania: `exports/ios-settings-v11/`. Duży eksport i produkty kompilacji pozostawiono na dysku Maca w `/tmp/yufriend-settings-v11/` i `/tmp/yufriend-settings-v11-build/`, aby nie zapełniać zewnętrznego SSD.

## Aktualizacja 0.1.0 (14) — poranne przypomnienie i przejście w tło

15 listopada 2026 zbudowano, podpisano, zainstalowano i uruchomiono build 14 na MagicPhone. Aplikacja i rozszerzenie widgetu mają build 14, dotychczasowy bundle ID oraz zespół. Eksport i kompilacja są w `/tmp/yufriend-morning-v14/` oraz `/tmp/yufriend-morning-v14-build/`; logi i potwierdzenia w `exports/ios-morning-v14/`. Kontrola podpisu przeszła, źródła natywne odpowiadają repozytorium, a pakiet gry w aplikacji ma tę samą sumę co eksport.

Planista dopuszcza jedno przypomnienie następnego dnia między 09:00 a 12:00, zachowując limit spadku potrzeb do 8 godzin i dotychczasowe budżety. Ponownie przeszło **1067 sprawdzeń planisty, 18 kontrolera i sprawdzenie typów iOS**.

Próba buildu 12 ujawniła dodatkowy problem integracyjny: po rzeczywistym wyjściu z gry harmonogram pozostawał pusty, choć prognoza z pobranego zapisu wskazywała poranną potrzebę. Samo synchroniczne rozpoczęcie pracy w tle i dodanie obserwacji zdarzeń sceny w buildzie 13 nie wystarczyło. Build 14 dodatkowo przechowuje stan aktywności ze zdarzeń cyklu życia zamiast ponownie ustalać go przez `UIApplication.applicationState` przy każdym odczycie zapisu.

Użytkownik potwierdził poprawny widget z Glorią i potrzebami na ekranie początkowym podczas próby buildu 12. Kopia sprzed aktualizacji jest w `exports/iphone-backups/2026-11-15-before-v12/`; porównania po buildach 12, 13 i 14 potwierdziły zachowanie identyfikatora, imienia, ziarna osobowości, cech, umiejętności, osiągnięć, więzi i schematu 4. Kopia po najnowszej instalacji jest w `exports/iphone-backups/2026-11-15-after-v14/`, a wynik porównania w `exports/ios-morning-v14/state-verification.json`. Na tym etapie harmonogram po potwierdzonym wyjściu z buildu 14 oraz rzeczywiste doręczenie powiadomienia pozostają do sprawdzenia.

## Build 0.1.0 (15) — rytm i poprawki przed testem tygodniowym

Przygotowano pakiet obejmujący [rytm dnia](cykl-zachowan.md), wcześniejszą poprawkę porannego przypomnienia i przejścia w tło oraz poprawki rozmieszczania dymków. Nocne otwarcie gry wita gracza zamiast wymagać budzenia; po nagrodzie treningowej pies pozostaje na miejscu, a teksty senności pasują również do Glorii. Zakładka treningu wstrzymuje autonomiczne spacery między powtórzeniami.

Przeszło 1636 sprawdzeń gry w 14 zestawach, 1526 widgetu i 1085 przypomnień. Kopia `Documents/pet.json` sprzed aktualizacji jest w `exports/iphone-backups/2026-11-15-before-v15/`. Przed instalacją migracja jej roboczej kopii do v5 zachowała wszystkie dotychczasowe pola i oryginał v4. Eksport oraz podpisana kompilacja aplikacji i widgetu zakończyły się powodzeniem; duże produkty są w `/tmp/yufriend-rhythm-v15/` i `/tmp/yufriend-rhythm-v15-build/`. Dowody: `exports/ios-rhythm-v15/`.

Po commicie `f1b86d4` zainstalowano i uruchomiono build 15 na MagicPhone jako aktualizację tego samego bundle ID. Odczyt urządzenia potwierdza wersję 0.1.0 (15) i App Group. Kontrola podpisu aplikacji z widgetem przeszła, źródła natywne odpowiadają repozytorium, a pakiet gry w aplikacji jest identyczny ze sprawdzonym eksportem.

Kopia zapisu po instalacji jest w `exports/iphone-backups/2026-11-15-after-v15/`. Format wynosi 5; identyfikator Glorii, imię, ziarno, cechy, umiejętności, więź, nawyki i osiągnięcia zostały zachowane. Pamięć reakcji zawiera jedno nowe zignorowane zaproszenie do bliskości podczas działania gry; licznik wzrósł o jeden i ograniczona historia przesunęła się o jeden wpis. Nie traktujemy jej jako identycznej bajtowo ani jako resetu postępu. Szczegóły zapisano w `state-verification.json`.

Obejrzano zrzut fizycznego iPhone’a `exports/ios-rhythm-v15/iphone-rhythm.png` (1290 × 2796): Gloria, potrzeby, pokój i nawigacja są widoczne. Noc o 22:30 i powtórzenia treningu sprawdzono z wstrzykniętym zegarem na macOS; nie przestawiano zegara telefonu. Rzeczywiste doręczenie przypomnienia, zachowanie widgetu po aktualizacji i tygodniowy test z ludźmi nadal wymagają obserwacji na urządzeniu.


## Aktualizacja 0.1.0 (16) — etapy 1–5, 17 listopada 2026

Zbudowano, podpisano i zainstalowano aktualizację na tym samym iPhonie, pod tym samym identyfikatorem aplikacji. Użytkownik potwierdził działanie zmian. Kopia `Documents` bezpośrednio sprzed instalacji jest w `exports/iphone-backups/2026-11-17-before-v16-final/`, a po zakończonym uruchomieniu w `exports/iphone-backups/2026-11-17-after-v16-ready/`. Pierwszy, zbyt wczesny odczyt `after-v16` nadal zawierał v5; miarodajny odczyt `after-v16-ready` potwierdził migrację do v8. Porównanie potwierdziło zachowanie tożsamości Glorii, imienia, cech, więzi, nawyków, dotychczasowych sztuczek i osiągnięć. Oryginał v5 pozostał w kopii wersjonowanej. Raport: `exports/ios-stage5-v16/state-verification.json`.

Historycznie, przed buildem 17: poprawki po przeglądzie (forma sztuczek i lista dnia, pełny test powrotów oraz nocny powrót z podwórka) są obecnie lokalne i używają schematu v9. Nie instalowano ich ponownie na telefonie. Test kopii zapisu Glorii v8 → v9 zachował wszystkie wcześniejsze pola; raport w `exports/ios-stage5-v16/migration-v9-review.json`. Kolejna instalacja wymaga świeżej kopii Documents, aby zachować także postępy zdobyte od builda 16.


## Aktualizacja 0.1.0 (17) — stabilizacja, 17 listopada 2026

Kod i zasoby: commit `3ea71cc`. Eksport, podpisana kompilacja aplikacji z widgetem, kontrola podpisu, instalacja i uruchomienie na MagicPhone zakończyły się powodzeniem. Odczyt urządzenia potwierdza build 17. Zachowano bundle ID i zespół; aplikacji nie odinstalowywano.

Świeża kopia całego Documents przed instalacją: `exports/iphone-backups/2026-11-17-before-v17/Documents`; odczyt po uruchomieniu: `exports/iphone-backups/2026-11-17-after-v17/Documents`. Migracja v8 → v11 zachowała identyfikator, imię, umiejętności, osobowość, cechy, więź, nawyki, zdjęcia, dekoracje i osiągnięcia Glorii. Z wcześniejszych pól zmieniły się tylko potrzeby i czas ostatniej wizyty, zgodnie z upływem czasu. Oryginał v8 jest identyczny bajtowo z archiwum `.v8.8621c49249fb592972051f0ea21a370d9bc48f16934cd148d6b229bda419c515`; zwykła `.v8` przechowuje wcześniejszą zawartość i nie została nadpisana. Raport oraz potwierdzenia urządzenia: `exports/ios-stabilization-v17/`.

Zmiany: powrót zmęczonego psa do legowiska po zakończeniu zabawy, usuwanie zdjęcia z potwierdzeniem, kąpiel przy energii co najmniej 35, sytości 30 i higienie poniżej 80 (efekt +45 higieny, −5 energii, −2 sytości), czytelne podpisy opieki i pełniejszy kadr podwórka przy szerokości 320 px. Usunięcie wpisu Albumu nie kasuje PNG używanego przez starsze kopie.

Weryfikacja lokalna: 17 zestawów logiki i 11 UI bez błędów; widget 1526 sprawdzeń, przypomnienia 1067 planisty i 18 kontrolera. Obejrzano komputerowe zrzuty wąskiego układu. Te wyniki nie są potwierdzeniem gestów na fizycznym ekranie 320 px ani rzeczywistego doręczenia przypomnienia. Status przypomnień po uruchomieniu: włączone, zero oczekujących; nie dowodzi to doręczenia. Bieżąca obserwacja widgetu, powiadomienia i siedem dni z 5–10 testerami pozostają otwarte.

Duże produkty poza SSD projektu: `/tmp/yufriend-stabilization-v17` oraz `/tmp/yufriend-stabilization-v17-build`; log kompilacji `/tmp/yufriend-stabilization-v17-build.log`.

## Kod po buildzie 17 — ogródek i wyjście na potrzebę

Wdrożone lokalnie, jeszcze bez nowej instalacji telefonu. Schemat v12; widget akceptuje v4–v12. Test roboczej kopii Glorii z `2026-11-17-after-v17/Documents/pet.json` zachował wszystkie 26 istniejących pól, archiwum v11 i poprawny odczyt po ponownym zapisie. Nie modyfikowano oryginału ani danych na telefonie. Przed kolejną instalacją nadal należy pobrać świeże Documents.

Regresja: 18 zestawów logiki, w tym 49 sprawdzeń ogródka/wyjścia; 12 zestawów UI, w tym sadzenie i podlewanie przy 320 px oraz wejście i pochwała w nowym miejscu. Po korekcie deklaracji WeakRef ponowiono testy kąpieli i dymków; oba przechodzą. Ponowiona kontrola rytmu nie zgłosiła ostrzeżenia zasobów przy zamknięciu. Widget: 1526 sprawdzeń / 252 prognozy zgodne z Godotem. Zrzuty lokalne: `/tmp/yuf-garden-ui.png`, `/tmp/yuf-garden-overview.png`. Są to próby komputerowe, nie potwierdzenie nowej wersji na fizycznym iPhonie.


## Buildy 18 i 19 — ogródek, więź i kopanie, 17 listopada 2026

Build 18 zainstalowano i uruchomiono na MagicPhone z zachowaniem identyfikatora aplikacji oraz zespołu podpisującego. Kopie Documents: `exports/iphone-backups/2026-11-17-before-v18/` i `after-v18/`. Przejście v11 → v12 zachowało dotychczasowy postęp; w odczycie po uruchomieniu zmieniły się potrzeby i czas wizyty. Archiwa `.v11` pochodzą z ostatnich zapisów uruchomionej aplikacji i różnią się od wcześniejszej kopii komputera tylko tymi dwoma polami; nie są identyczne bajtowo z tą kopią.

Build 19 dodaje poziomy więzi, pięć dekoracji, spokojny rytuał oraz piaskownicę z nowym klipem i kolekcją 12 skarbów. Kopia sprzed instalacji: `exports/iphone-backups/2026-11-17-before-v19/`. Migracja roboczej kopii v12 → v13 zachowała wszystkie 27 wcześniejszych pól, archiwum i odczyt po ponownym zapisie. Eksport, podpisana kompilacja, instalacja oraz uruchomienie zakończyły się powodzeniem.

Odczyt `after-v19` potwierdził zachowanie tożsamości, imienia, sztuczek, więzi, cech, zdjęć, dekoracji, osiągnięć i ogródka. Poza potrzebami i czasem zmieniło się `social`: jedno zignorowane zaproszenie do liny podczas działania aplikacji, związany licznik i przesunięcie ograniczonej historii. To normalny zapis zdarzenia, nie reset. Dowody: `exports/ios-exploration-v19/`. Końcowa kompilacja tego samego wydania uwzględnia poprawkę omijania paska i miejsc podwórka przez dymki.

Weryfikacja: 19 zestawów logiki, 13 UI, widget 1526 sprawdzeń / 252 prognozy oraz przypomnienia 1067 + 18. W zestawach sprite’ów, Albumu i UI zaktualizowano oczekiwane liczby klipów (28) i dekoracji (5), po czym odpowiednie zestawy powtórzono z powodzeniem. Nowy test kopania i więzi ma 64 sprawdzenia. Zrzuty 320 px obejmują animację, kolekcję, poziomy oraz dekoracje. Próby komputerowe nie potwierdzają dotyku na iPhonie ani faktycznego doręczenia przypomnienia; te obserwacje pozostają otwarte. Nie przestawiano zegara ani nie zmieniano ręcznie potrzeb Glorii.

Końcową kompilację buildu 19 z poprawką dymka ponownie zainstalowano i uruchomiono. Dodatkowe kopie: `before-v19-final` i `after-v19-final`. Porównanie potwierdza schemat 13 i zachowanie tożsamości, imienia, ziarna, sztuczek, więzi, cech, zdjęć, dekoracji, osiągnięć, ogródka oraz kolekcji. Raport: `exports/ios-exploration-v19/verification-final.json`.


## Pakiet po buildzie 19 — komendy w zabawach i kwiaty

Implementacja lokalna, bez nowej instalacji na iPhonie. Kopia Glorii `2026-11-17-after-v19-final/Documents/pet.json` przeszła migrację v13 → v14, ponowny zapis i odczyt; wszystkie 28 dotychczasowych pól zostało zachowanych. Oryginał i dane telefonu nie zostały zmienione.

Nowy zestaw logiki: 60 sprawdzeń komend, wspólnego treningu dnia, zapisu, przerwania, cofnięcia nagrody przy błędzie zapisu oraz dekoracji. Próba UI przechodzi przez przyciski na 320 px i faktyczny powrót pieska do punktu rzutu. Widget: 1526 sprawdzeń / 252 prognozy. Zrzuty: `/tmp/yuf-outdoor-recall.png`, `/tmp/yuf-outdoor-stay.png`, `/tmp/yuf-outdoor-flowers-room.png`, `/tmp/yuf-outdoor-flowers-menu.png`. Przed kolejną instalacją trzeba pobrać świeże Documents z telefonu; wcześniejsza kopia jest dowodem migracji, nie aktualną kopią bezpieczeństwa.

Końcowa regresja pakietu: 20 zestawów logiki i 14 interfejsu bez błędów. Po dodaniu anulowania oferty przy zakończeniu zabawy ponowiono 60 sprawdzeń komend z powodzeniem.


## Aktualizacja 0.1.0 (20) — animacja przejścia i komendy w zabawach

17 listopada 2026 zbudowano, podpisano, zainstalowano i uruchomiono build 20 na MagicPhone. Odczyt urządzenia potwierdza 0.1.0 (20). Zachowano bundle ID `com.maciejkempisty.yufriend.playtest` i zespół; nie odinstalowywano aplikacji. Pakiet zawiera wcześniejsze komendy i kwiatowe dekoracje oraz animację podejścia do drzwi/furtki, otwarcia, przyciemnienia i wyjścia po drugiej stronie.

Bezpośrednia kopia sprzed instalacji: `exports/iphone-backups/2026-11-17-before-v20-final/Documents`; po uruchomieniu: `exports/iphone-backups/2026-11-17-after-v20/Documents`. Migracja roboczej kopii v13 → v14 zachowała wszystkie 28 wcześniejszych pól, ponowny zapis i odczyt. Na telefonie archiwum `.v13` jest identyczne bajtowo z kopią sprzed instalacji. Porównanie po uruchomieniu potwierdziło zachowanie tożsamości, sztuczek, cech, osiągnięć, treningu dnia, ogródka, kolekcji i dekoracji. Więź wzrosła z 96,55 do 96,90 wraz z jedną dodatkową zabawą piłką (`games.ball` i historia zabawy +1); zmiany potrzeb i czasu są zgodne z działaniem gry. Nie traktujemy tych pól jako identycznych. Dowody: `exports/ios-commands-v20/verification.json` i potwierdzenia instalacji.

Przechodzi 20 zestawów logiki i 15 interfejsu po powtórzeniu dwóch poprawionych prób: dymki 786 sprawdzeń, animacja 14. Nowy zestaw sprawdza oba kierunki, ruch, otwarcie drzwi, moment zmiany sceny, anulowanie, brak podwójnego uruchomienia, tło aplikacji i noc przy przekroczeniu progu. Sprawdzono podpis aplikacji z widgetem; obejrzano komputerowe zrzuty na 320 px. Nie jest to potwierdzenie jakości gestów na fizycznym telefonie ani doręczenia powiadomienia.

Eksport i kompilacja poza SSD projektu: `/tmp/yufriend-commands-v20` oraz `/tmp/yufriend-commands-v20-build`. Zrzuty animacji: `/tmp/yuf-transition-approach.png`, `/tmp/yuf-transition-door-open.png`, `/tmp/yuf-transition-enter-yard.png`, `/tmp/yuf-transition-home.png`.


## Goście przy płocie — weryfikacja lokalna po buildzie 20 (17.11.2026)

- Logika: 21 zestawów przechodzi, w tym 52 sprawdzenia gości i 135 rytmu dnia.
- Interfejs: 16 zestawów przechodzi, w tym 24 sprawdzenia gości przy 320 × 680 oraz 14 przejść przez drzwi. Jednorazowe ostrzeżenie o zasobach przy zamykaniu testu ogródka nie powtórzyło się w osobnym przebiegu z logowaniem szczegółowym; jego asercje przeszły w obu przebiegach.
- Wizualnie sprawdzono wszystkie trzy postacie i przyciski na 320 px. Znaczniki miejsc są ukryte podczas spotkania. Nadal potrzebna ocena na fizycznym telefonie.
- Kopia `exports/iphone-backups/2026-11-17-after-v20/Documents/pet.json` przeszła odczyt, trzy spotkania z przywołaniem i ponowny zapis w osobnym katalogu `/tmp`: wszystkie 28 pól pieska identyczne, schema_version nadal 14. Oryginalna kopia i dane telefonu nie były modyfikowane.
- Pakiet gości nie jest jeszcze zainstalowany na iPhonie; ostatnia instalacja pozostaje buildem 20. Przy następnej instalacji wykonać świeżą kopię Documents oraz sprawdzić wizyty, uspokojenie, faktyczne dojście po przywołaniu i powrót po zmęczeniu/nocą.

## Aktualizacja 0.1.0 (21) — goście przy płocie, 17 listopada 2026

Build 21 z kodem gości (`5c6d4a5`) wyeksportowano, podpisano, zainstalowano i uruchomiono na MagicPhone. Urządzenie potwierdza 0.1.0 (21). Bundle ID, zespół P665WUWCN4 i App Group pozostały bez zmian; nie odinstalowywano gry. Podpis aplikacji z widgetem zweryfikowano, obydwa pakiety mają numer 21, a PCK w aplikacji jest identyczny z eksportem. Pierwsze uruchomienie zablokował ekran blokady; po odblokowaniu przez użytkownika uruchomienie i obecność procesu potwierdzono.

Kopie Documents: `exports/iphone-backups/2026-11-17-before-v21/`, bezpośrednio przed instalacją `before-v21-final/`, po samej instalacji `after-v21-install/`, po uruchomieniu `after-v21/`. Kopia robocza świeżego zapisu przeszła odczyt, wizyty i ponowny zapis bez zmiany żadnego z 28 pól. Po samej instalacji wszystkie pola pozostały identyczne. Po uruchomieniu zachowano 25 pól, w tym tożsamość, więź, sztuczki, formę, temperament, zdjęcia, dekoracje, ogródek i kolekcję. Zmieniły się potrzeby i czas ostatniej wizyty oraz historia: jedna nowa wizyta wieczorem. Schemat nadal v14, bez migracji.

Potwierdzenia i porównanie: `exports/ios-visitors-v21/verification.json` oraz pliki instalacji, uruchomienia i listy aplikacji. Duże produkty są w `/tmp/yufriend-visitors-v21` i `/tmp/yufriend-visitors-v21-build`. Weryfikacja wizualna samych gości dotyczy wcześniejszych prób komputerowych; nie przeprowadzano ręcznego spotkania z gościem na telefonie ani nie zmieniano potrzeb lub zegara Glorii.

## Pamięć gości — pakiet lokalny po buildzie 21

Wdrożono trwałe rozpoznawanie gości, trzy spokojne dni oswajania i ilustrowaną sekcję Albumu. Format pozostaje v14. Test na roboczej kopii `2026-11-17-after-v21/Documents/pet.json` zachował wszystkie wcześniejsze pola poza świadomie dopisanymi pamiątkami i czasem zapisu; wszystkie stare wpisy i osiągnięcia pozostały obecne. Nowy spokojny dzień przetrwał ponowny odczyt. Oryginału i danych telefonu nie zmieniano.

Przechodzą 22 zestawy logiki i 17 interfejsu, w tym 56 nowych sprawdzeń pamięci gości i 6 sprawdzeń Albumu/rozpoznawania. Test UI po poprawieniu scenariusza ponownie wychodzi na podwórko po zamknięciu Albumu. Jednorazowe ostrzeżenie o zasobach w teście komend nie powtórzyło się w osobnym przebiegu szczegółowym. Obejrzano ilustrację i zrzut Albumu 320 × 680 (`/tmp/yuf-memory-album.png`). Kod oczekuje na kolejną instalację; na telefonie nadal build 21 bez tego pakietu.

## Aktualizacja 0.1.0 (22) — pamięć gości i nowy Album, 17 listopada 2026

Kod pakietu `ae04c61` wyeksportowano, podpisano, zainstalowano i uruchomiono na MagicPhone jako build 22. Odczyt aplikacji i procesów potwierdza nową wersję oraz działającą grę. Aplikacja i widget mają numer 22, dotychczasowy bundle ID, zespół P665WUWCN4 i App Group. Podpis z rozszerzeniem przeszedł kontrolę; PCK wewnątrz aplikacji jest identyczny z eksportem. Nie odinstalowywano gry.

Świeże kopie Documents: `exports/iphone-backups/2026-11-17-before-v22/`, bezpośrednio przed instalacją `before-v22-final/`, po instalacji `after-v22-install/`, po uruchomieniu `after-v22/`. Próba pamięci gości na roboczej kopii świeżego zapisu zachowała wcześniejszy postęp oraz wpisy, a nowa pamiątka przetrwała odczyt. Porównanie końcowego zapisu telefonu zachowuje 26 z 28 pól dokładnie, w tym tożsamość, osobowość, więź, sztuczki, formę, historię, pamiątki, zdjęcia, dekoracje, ogródek i kolekcję. Zmieniły się jedynie potrzeby i czas ostatniej wizyty zgodnie z działaniem gry. Format nadal v14, bez migracji.

Dowody instalacji, uruchomienia i porównania: `exports/ios-memory-v22/verification.json` oraz sąsiednie raporty urządzenia. Eksport i kompilacja: `/tmp/yufriend-memory-v22`, `/tmp/yufriend-memory-v22-build`. Ocena wizualna Albumu pochodzi z wcześniejszego testu komputerowego 320 px; nie wymuszano spotkań, zmiany daty ani potrzeb Glorii na telefonie.

## Małe przygody dnia — pakiet lokalny po buildzie 22

Przechodzą 23 zestawy logiki oraz 18 interfejsu, w tym 65 sprawdzeń przygód i 11 UI. Dwa stare zestawy logiki otrzymały rzeczywisty tymczasowy SaveSystem, ponieważ nagroda treningowa jest teraz zatwierdzana dopiero po udanym zapisie. Pojedyncza nieudana próba dotyku zaproszenia w `ui_play` przeszła po osobnym powtórzeniu (30/30); pozostałe zestawy UI przeszły od razu. Obejrzano plan i Album przy 320 × 680: `/tmp/yuf-adventure-plan.png`, `/tmp/yuf-adventure-album.png`.

Widget: 1526 sprawdzeń, 252 prognozy zgodne z Godotem, odczyt v15. Przypomnienia: 1067 planisty i 18 kontrolera. Migracja roboczej kopii `2026-11-17-after-v22/Documents/pet.json` v14 → v15 zachowała wszystkie 28 wcześniejszych pól dokładnie, dodała pustą przygodę, pozostawiła identyczne bajtowo archiwum `.v14` i przeszła ponowny odczyt. Oryginał i dane telefonu nie były zmieniane.

Pakiet nie jest zainstalowany na iPhonie; ostatnia instalacja to build 22 / v14. Przed instalacją kolejnego wydania pobrać świeże Documents i sprawdzić migrację najnowszego zapisu. Po przejściu na v15 build 22 nie odczyta nowego zapisu.

## Aktualizacja 0.1.0 (23) — małe przygody dnia, 17 listopada 2026

Pakiet `2ddc949` wyeksportowano, podpisano, zainstalowano i uruchomiono na MagicPhone jako build 23. Odczyt aplikacji i procesów potwierdza nową wersję oraz działającą grę. Aplikacja i widget mają numer 23, dotychczasowy bundle ID, zespół P665WUWCN4 i App Group. Kontrola podpisu z rozszerzeniem przeszła, PCK aplikacji jest identyczny z eksportem. Gry nie odinstalowywano.

Kopie Documents: `exports/iphone-backups/2026-11-17-before-v23/`, bezpośrednio przed instalacją `before-v23-final/` i po uruchomieniu `after-v23/`. Migrację świeżej kopii sprawdzono przed instalacją: wszystkie 28 dotychczasowych pól bez zmian, pusty plan, dokładne archiwum v14 i poprawny ponowny odczyt. Telefon po uruchomieniu potwierdza v15 oraz nowe `adventure` bez zaliczonych zadań. W porównaniu końcowym 26 wcześniejszych pól pozostało identycznych, w tym sztuczki, więź, cechy, historia, pamiątki, ogródek, kolekcja, zdjęcia i dekoracje. Zmieniły się tylko potrzeby i czas ostatniej wizyty, zgodnie z działaniem gry.

Oryginał bezpośredniej kopii sprzed instalacji zachowano dokładnie w `pet.json.v14.85217380b708e4489b80141472fe37ce1b24f7aa8f1ed71b004de78401fcea40`. Zwykła kopia `.v14` zawiera wcześniejszy stan różniący się tylko potrzebami i czasem; nie została nadpisana. Dowody: `exports/ios-adventures-v23/verification.json` oraz raporty instalacji i uruchomienia. Duże produkty są w `/tmp/yufriend-adventures-v23` i `/tmp/yufriend-adventures-v23-build`.

Nie wykonywano zadań ani nie zmieniano zegara lub potrzeb Glorii na telefonie. Obsługę przygód i układ 320 px sprawdzono wcześniej na komputerze. Build 22 nie odczyta nowego zapisu v15; poprzedni zapis jest zabezpieczony w kopiach.


## Aktualizacja 0.1.0 (24) — spokojniejszy dzień i zabawa w wodzie, 17 listopada 2026

Build 24 został wyeksportowany, podpisany, zainstalowany i uruchomiony na MagicPhone. Lista aplikacji potwierdza 0.1.0 (24), a lista procesów działającą grę. Aplikacja i widget mają build 24, dotychczasowy bundle ID, zespół P665WUWCN4 oraz App Group. Podpis z rozszerzeniem przeszedł weryfikację, a pakiet PCK w aplikacji jest identyczny z eksportem. Aktualizacja obejmuje panel Dziś, nieblokujących gości, kalendarzowe podlewanie, czytnik widgetu v4+ i istniejące lokalne zmiany zabawy w wodzie. Nie odinstalowywano gry.

Kopia robocza świeżego zapisu przeszła odczyt, zapis i ponowny odczyt z zachowaniem wszystkich 29 pól. Przed instalacją ponowiono kopię Documents. Po samej instalacji wszystkie 28 plików Documents pozostało identycznych bajtowo. Po uruchomieniu nadal istnieją wszystkie pliki, a 26 z 29 pól pieska jest identycznych: zachowane są tożsamość Glorii, więź, sztuczki, temperament, forma, osiągnięcia, fotografie, dekoracje, ogródek, kolekcje i przygody. Zmieniły się potrzeby i czas ostatniej wizyty; historia dostała dokładnie jedną wizytę wieczorem. Schemat nadal v15. Nie wykonywano czynności ani nie edytowano danych Glorii na telefonie.

Trwałe kopie całego Documents: `exports/iphone-backups/2026-11-17-before-v24.zip` i `2026-11-17-after-v24.zip`. Zweryfikowano zawartość pet.json w obu archiwach. Raport: `exports/ios-calm-v24/verification.json`. Potwierdzenia urządzenia, log kompilacji, eksportu i testów: `exports/ios-calm-v24/evidence.zip`. Ze względu na małą ilość miejsca na SSD eksport i produkty kompilacji są na dysku wewnętrznym: `/tmp/yufriend-calm-v24`, `/tmp/yufriend-calm-v24-build`; robocze dane w `/tmp/yufriend-calm-v24-evidence`.

`ui_water` kończy teraz pracę po zatrzymaniu audio, zwolnieniu sceny oraz sprawdzeniu słabych referencji do widoku i nagrań. Trzy przebiegi (w tym ze szczegółowym logowaniem) dały 105/105 bez ostrzeżeń zasobów. Wcześniejsze ostrzeżenie było nieregularne; nie przypisujemy go potwierdzonemu wyciekowi produkcyjnej logiki wody. Przed tym buildem przeszły 25 zestawów logiki i 19 interfejsu, 1546 sprawdzeń widgetu i 1085 przypomnień. Instalacja nie zastępuje ręcznej oceny nowych zachowań, widgetu i doręczenia przypomnienia na telefonie.


## Aktualizacja 0.1.0 (25) — żywe otoczenie, 17 listopada 2026

Build 25 wyeksportowano z projektu na Kingstonie, skompilowano, podpisano i zainstalowano na MagicPhone. Odczyt listy aplikacji potwierdza 0.1.0 (25). Pakiet zawiera motyla nad grządką, wróbla na trawie i ptaka za oknem, bez zadań, liczników ani blokowania czynności. Aplikacja i widget mają build 25 oraz dotychczasowy bundle ID, zespół P665WUWCN4 i App Group. Podpis z rozszerzeniem jest poprawny, PCK w aplikacji jest identyczny z eksportem, a log eksportu potwierdza obecność trzech nowych skryptów otoczenia. Nie odinstalowywano gry.

Świeża kopia Glorii przeszła odczyt, zapis i ponowny odczyt z zachowaniem wszystkich 29 pól. Bezpośrednio przed instalacją ponowiono kopię Documents. Po samej instalacji wszystkie 28 plików pozostało identycznych bajtowo. Zachowany jest schemat v15, bez migracji. Kopia bezpieczeństwa: `exports/iphone-backups/2026-11-17-before-v25.zip`; integralność archiwum i zawartość pet.json zweryfikowano. Raport i dowody: `exports/ios-ambient-v25/verification.json` oraz `evidence.zip`.

Po odblokowaniu telefonu przez użytkownika uruchomiono grę i potwierdzono działający proces buildu 25. Porównanie z kopią bezpośrednio sprzed instalacji zachowuje 26 z 29 pól pieska dokładnie, w tym tożsamość, więź, sztuczki, temperament, formę, osiągnięcia, fotografie, dekoracje, ogródek, kolekcje i przygody. Zmieniły się jedynie potrzeby i czas ostatniej wizyty oraz historia: dokładnie jedna dodatkowa wizyta wieczorem. Wszystkie wcześniejsze pliki Documents pozostają obecne. Kopia po uruchomieniu: `exports/iphone-backups/2026-11-17-after-v25.zip`, z potwierdzoną integralnością i zawartością pet.json. Raport i archiwum dowodów uzupełniono. Nie wykonywano czynności ani nie edytowano danych Glorii; nie oceniano wizualnie animacji na telefonie. Wcześniejsze testy komputerowe: 26 sprawdzeń logiki otoczenia, 25 integracji, 152 spokojnego dnia i siedem zestawów UI.

Eksport: `/tmp/yufriend-ambient-v25`; kompilacja: `/tmp/yufriend-ambient-v25-build`; robocze kopie i raporty: `/tmp/yufriend-ambient-v25-evidence`. Eksport zgłosił ostrzeżenia o automatycznym skalowaniu ikony, brakującym ustawieniu pełnoekranowego splashu i odczycie źródłowych PNG przez lokalny generator grafik widgetu; kompilacja i weryfikacja podpisu zakończyły się powodzeniem.


## Aktualizacja 0.1.0 (26) — pogoda i zaproszenia Glorii, 17 listopada 2026

Wyeksportowano aktualny projekt z KINGSTON, skompilowano, podpisano, zainstalowano i uruchomiono build 26 na MagicPhone. Lista aplikacji i procesów potwierdza wersję 26 i działającą grę. Aplikacja i widget mają ten sam numer, dotychczasowy bundle ID, zespół P665WUWCN4 i App Group. Kontrola podpisu przeszła; PCK w aplikacji jest identyczny z eksportem i zawiera pogodę, zaproszenia oraz nową grafikę. Źródła nie zmieniły się podczas kompilacji; manifest sum jest w archiwum dowodów.

Świeża kopia Glorii przeszła odczyt, zapis i ponowny odczyt bez zmiany żadnego z 29 pól. Przed instalacją ponowiono kopię Documents. Trwałe archiwa: `exports/iphone-backups/2026-11-17-before-v26.zip`, `before-v26-final.zip` (z pełnym prefiksem daty) i `2026-11-17-after-v26.zip`; integralność ZIP oraz zapis pet.json sprawdzono. Ostatni odczyt po uruchomieniu zachowuje 27 z 29 pól dokładnie. Zmieniły się tylko potrzeby i czas zapisu; tożsamość, więź, umiejętności, forma, temperament, historia, pamiątki, zdjęcia, dekoracje, ogródek, kolekcje, przygody i preferencje pozostały bez zmian. Schemat nadal v15, bez migracji. Wszystkie 28 wcześniejszych plików Documents pozostają obecne. Gry nie odinstalowywano.

Podczas przygotowania aktualizacji działająca wcześniejsza gra zapisała jeszcze potrzeby i czas oraz pliki planisty przypomnień; nie deklarujemy identyczności bajtowej wszystkich plików po samej instalacji. Raport porównania: `exports/ios-weather-v26/verification.json`, szczegółowe dowody: `evidence.zip`. Eksport i kompilacja są w `/tmp/yufriend-weather-v26` i `/tmp/yufriend-weather-v26-build`.

Przed wydaniem przeszło 27 zestawów logiki i 21 interfejsu; nowy pakiet ma 99 sprawdzeń logiki i 19 UI. Test fauny dostosowano do słonecznej pogody. Sporadyczne ostrzeżenie zasobów przy zamknięciu testu rytmu nie wystąpiło w osobnym powtórzeniu. Eksport powtórzył znane komunikaty generatora grafik widgetu; kompilacja, podpis i kontrola paczki zakończyły się powodzeniem. Nie przestawiano czasu ani potrzeb Glorii i nie wymuszano deszczu na telefonie. Ocena grafiki, gestów, widgetu oraz doręczenia powiadomień na fizycznym urządzeniu pozostaje osobną próbą.


## Aktualizacja 0.1.0 (27) — tor przeszkód i skok, 17 listopada 2026

Aktualny projekt wyeksportowano, skompilowano, podpisano, zainstalowano i uruchomiono na MagicPhone jako build 27. Odczyt aplikacji i procesu potwierdza 0.1.0 (27). Aplikacja i widget mają numer 27, dotychczasowy bundle ID, zespół P665WUWCN4 i App Group. Kontrola podpisu przeszła; PCK jest identyczny z eksportem oraz zawiera `yard_course`, `puppy_jump` i grafikę toru. Manifest sum źródeł potwierdza brak zmian podczas budowania. Nie odinstalowywano aplikacji.

Świeża kopia Glorii przeszła odczyt, zapis i ponowny odczyt z zachowaniem wszystkich 29 pól. Przed instalacją ponowiono pobranie Documents. Kopie z potwierdzoną integralnością: `exports/iphone-backups/2026-11-17-before-v27.zip`, `2026-11-17-before-v27-final.zip` i `2026-11-17-after-v27.zip`.

Po uruchomieniu 26 z 29 pól pozostaje identycznych, w tym identyfikator, imię, sztuczki, forma, więź, temperament, historia, pamiątki, zdjęcia, dekoracje, ogródek, kolekcje, przygody oraz preferencje. Zmieniły się potrzeby, czas ostatniego zapisu i `resting`: kopia miała odpoczynek oraz 100 energii, więc istniejąca reguła progu 85 obudziła Glorię przy uruchomieniu. Nie jest to reset. Schemat pozostaje v15, a wszystkie 28 wcześniejszych plików Documents są obecne. Działająca wcześniejsza gra zapisała jeszcze potrzeby, czas i plik planisty podczas przygotowania instalacji; nie deklarujemy identyczności bajtowej wszystkich plików po instalacji.

Raport: `exports/ios-course-v27/verification.json`; szczegółowe dowody: `evidence.zip`. Eksport i kompilacja: `/tmp/yufriend-course-v27` i `/tmp/yufriend-course-v27-build`. Eksport powtórzył znane komunikaty generatora grafik widgetu; podpis i kompilacja zakończyły się poprawnie.

Przed wydaniem przechodziło 28 zestawów logiki i 22 UI po powtórzeniu zestawu fauny tła. Nowy tor ma 42 sprawdzenia logiki i 133 interfejsu. Układ 320 px, animację skoku, podest i przerwanie w tle sprawdzono na komputerze. Na telefonie potwierdzono instalację, uruchomienie i zapis; nie wykonywano rundy toru, nie zmieniano ręcznie potrzeb ani zegara Glorii. Ocena dotyku i wyglądu pozostaje próbą użytkownika.


## Odpoczynek na podwórku — build 28 (17.11.2026)

Zbudowano, podpisano, zainstalowano i uruchomiono build 28 na MagicPhone. Aplikacja i widget zachowują dotychczasowy bundle ID, zespół P665WUWCN4 i App Group. Kontrola podpisu, identyczności PCK oraz manifestu źródeł przeszła. Pakiet zawiera zacienione legowisko, miskę z animacją picia i samodzielne przerwy po zabawie.

Świeża kopia zapisu zachowała 29/29 pól w próbie odczytu i zapisu. Po samej instalacji zapis pozostał identyczny. Po uruchomieniu zachowano 27/29 pól dokładnie; zmieniły się jedynie potrzeby i czas zapisu. Wszystkie wcześniejsze pliki Documents pozostają obecne. Schemat nadal v15. Nie odinstalowywano gry.

Archiwa: `exports/iphone-backups/2026-11-17-before-v28.zip`, `2026-11-17-before-v28-final.zip`, `2026-11-17-after-v28.zip`. Raport i dowody: `exports/ios-rest-v28/verification.json`, `evidence.zip`. Eksport i kompilacja: `/tmp/yufriend-rest-v28` i `/tmp/yufriend-rest-v28-build`. Przeszły wcześniejsze 29 zestawów logiki oraz 23 interfejsu. Animację i układ 320 px oceniono na komputerze; instalacja i uruchomienie nie zastępują ręcznej oceny nowej zabawy na telefonie.


## Aktualizacja 0.1.0 (29) — 18 listopada 2026

Zbudowano, podpisano, zainstalowano bez odinstalowania i uruchomiono build 29 na MagicPhone. Aplikacja i widget zachowują bundle ID, zespół P665WUWCN4 i App Group; oba mają numer 29. Podpis i zgodność PCK z eksportem zweryfikowano. Pierwsza instalacja przekroczyła czas połączenia; ponowienie zakończyło się sukcesem. Potwierdzono działające procesy aplikacji i widgetu.

Świeży zapis przeszedł odczyt i ponowny zapis bez zmiany 29 pól. Po instalacji wszystkie 29 plików Documents pozostało identycznych. Po uruchomieniu 23/29 pól bez zmian, w tym tożsamość, więź, sztuczki, forma, cechy, osiągnięcia, zdjęcia i kolekcje. Zmieniły się potrzeby, czas, odpoczynek, historia wizyty, raport nieobecności i dziennik. Nowy raport zastąpił jeden najstarszy nietrwały raport away_1794853541 zgodnie z istniejącym limitem dziennika; trwałe wspomnienia zachowano. Wszystkie wcześniejsze pliki są obecne, fotografie identyczne bajtowo. Schemat v15 bez migracji.

Kopie: exports/iphone-backups/2026-11-18-before-v29.zip, 2026-11-18-before-v29-final.zip, 2026-11-18-after-v29.zip. Raport i dowody: exports/ios-stage1-v29/verification.json oraz evidence.zip. Nie wykonywano aktywności ani nie edytowano danych gracza. Ręczna ocena dotyku i wyglądu pozostaje osobną próbą.


## Aktualizacja 0.1.0 (30) — 18 listopada 2026

Zbudowano, podpisano, zainstalowano jako aktualizację i uruchomiono build 30 na MagicPhone. Aplikacja i widget mają numer 30, dotychczasowy bundle ID, zespół P665WUWCN4 i App Group. Podpis, zgodność PCK z eksportem i niezmienność źródeł podczas budowania zweryfikowano. Lista aplikacji potwierdza build 30; działają procesy gry i widgetu. Wersja zawiera drugi etap: pierwsze spotkanie nowych psów, kadr, priorytety komunikatów i akcje podwórka.

Świeża kopia Glorii przeszła odczyt i zapis bez zmiany wszystkich 29 pól. Bezpośrednio przed instalacją ponowiono kopię. Po samej instalacji wszystkie 29 plików Documents było identycznych bajtowo. Po uruchomieniu 26/29 pól pozostało identycznych: zmieniły się wyłącznie potrzeby, czas ostatniej wizyty i historia (dodana jedna nocna wizyta, wszystkie wcześniejsze wpisy zachowane). Cały trwały postęp, imię, tożsamość, więź, umiejętności, wspomnienia i kolekcje zachowano. Wszystkie wcześniejsze pliki są obecne; fotografie i ui.cfg są identyczne. Schemat nadal v15. Nie usuwano aplikacji ani nie edytowano danych gracza.

Zweryfikowane kopie ZIP: `exports/iphone-backups/2026-11-18-before-v30.zip`, `2026-11-18-before-v30-final.zip`, `2026-11-18-after-v30.zip`. Raport i dowody: `exports/ios-stage2-v30/verification.json`, `evidence.zip`. Eksport i kompilacja w `/private/tmp/yufriend-v30-export` oraz `/private/tmp/yufriend-v30-build`. Przed wydaniem przeszło 30 zestawów logiki i 24 UI (część powtórzona). Na urządzeniu potwierdzono instalację, uruchomienie i zachowanie danych; ręczna ocena dotyku i klawiatury pierwszego spotkania pozostaje osobną próbą.


## Aktualizacja 0.1.0 (31) — 19 listopada 2026

Build 31 zbudowano, podpisano i zainstalowano jako aktualizację na MagicPhone. Lista aplikacji potwierdza numer 31. Aplikacja i widget zachowują bundle ID, zespół P665WUWCN4 i App Group; oba mają numer 31. PCK odpowiada eksportowi, a manifest 647 plików potwierdza zgodność źródeł roboczych z eksportowaną kopią.

Wydanie obejmuje zachowane zmiany Etapów 1–2, poprawki po przeglądzie, mechanikę wyjścia i sprzątania oraz uporządkowany dom, większego psa, jedno wejście Dziś i karty imienia, zabaw oraz sztuczek. Zestawy logiki 31/31 i UI 25/25 przeszły w końcowych przebiegach; testy natywne oraz kompilacja i podpis również przeszły.

Przed instalacją pobrano świeżą kopię Documents, sprawdzono odczyt i ponowny zapis wszystkich 29 pól Glorii bez zmian oraz ponowiono backup tuż przed aktualizacją. Po instalacji wszystkie 29 plików Documents jest identycznych bajtowo. Kopie: `exports/iphone-backups/2026-11-19-before-v31.zip` i `2026-11-19-before-v31-final.zip`. Raport: `exports/ios-ux-v31/verification.json`. Pierwsze próby uruchomienia zostały odrzucone przez iOS z powodu blokady telefonu. Po odblokowaniu przez użytkownika gra uruchomiła się poprawnie; potwierdzono procesy aplikacji i widgetu buildu 31.

Układ i symulowaną klawiaturę sprawdzono na komputerze. Rzeczywista klawiatura pierwszego spotkania oraz doręczenie powiadomienia o potrzebie wyjścia wymagają odrębnej próby na urządzeniu; nie resetowano Glorii w celu wywołania powitania.


Po uruchomieniu buildu 31 porównano zapis z kopią bezpośrednio sprzed instalacji. 20/29 pól jest identycznych, w tym tożsamość, imię, więź, opanowanie sztuczek, osiągnięcia, zdjęcia, kolekcje, ogródek i stan wyjścia. Pozostałe pola zmieniły się zgodnie z upływem czasu i przekroczeniem północy: potrzeby, czas, historia (jedna nocna wizyta), raport nieobecności, dziennik, forma dzienna, podsumowanie charakteru i rytm. Przeliczenie `practice`, `traits`, `reflected_day` i `rhythm` odtworzono na izolowanej kopii i otrzymano dokładnie dane z telefonu. Forma Siad i Podaj łapę spadła z 100 do 90 według istniejącej reguły pominiętego dnia; opanowanie wszystkich sztuczek pozostało identyczne.

Nowy raport `away_1795047927` zastąpił najstarszy nietrwały raport `away_1794868572` zgodnie z limitem dziennika; żaden wspólny wpis nie został zmodyfikowany, a trwałe wspomnienia pozostały zachowane. Wszystkie 29 wcześniejszych plików Documents nadal istnieje; zdjęcie i ui.cfg są identyczne bajtowo. Zapis pozostaje w schemacie 15. Zweryfikowana kopia po uruchomieniu: `exports/iphone-backups/2026-11-19-after-v31.zip`; raport i archiwum dowodów uzupełniono. Nie wykonywano czynności ani nie edytowano danych Glorii.


## Build 32 — znacznik i „Siad” (2026-11-19)

Zbudowany, podpisany i zainstalowany jako aktualizacja na MagicPhone. Po
odblokowaniu aplikacja uruchomiła się; zrzut potwierdza nowy ekran treningu
Glorii. Aplikacja i widget mają numer 32; bundle ID, zespół i App Group są
zachowane. Podpis i zgodność PCK z eksportem zweryfikowano.

Świeże archiwum Documents powstało przed aktualizacją. Wszystkie 29 plików
bezpośrednio po finalnej instalacji było identycznych bajt po bajcie.
Aktualny PetState odczytuje i serializuje kopię bez zmiany wartości danych.
Po uruchomieniu zachowano wszystkie poziomy opanowania (Siad 100%), sukcesy,
tożsamość, osiągnięcia, zdjęcia, dekoracje i postęp podwórka. Późniejszy zapis
zawiera cztery nowe próby Siad, zmęczenie, potrzeby, czas i wpisy sesji.
Nie przywracano starszej kopii ani nie nadpisywano nowych prób.

Testy: 32/32 zestawy logiki; 26/26 zestawów UI po dostosowaniu starego
ui_smoke do sekwencji gest → znacznik → nagroda. Powtórzony ui_smoke:
242 sprawdzenia, zero błędów. Nowy test UI używa prawdziwej animacji,
sprawdza klatkę kontaktu, nagrodę i zapis oraz układy 390 i 320 px.
Nie zastępuje to ludzkiej oceny zrozumiałości instrukcji i trudności na
telefonie. Użytkownik zgłosił, że przebieg jest niejasny: kolejnym zadaniem
powinno być wprowadzenie do pierwszej próby i wyjaśnienie pomijania gestu
przy opanowaniu >=80%. Nie dodano jeszcze minigier pozostałych sztuczek.

Kopie, logi, manifest runtime i zrzuty telefonu znajdują się lokalnie w
`exports/ios-sit-marker-v32/` (ignorowane przez Git). Build oparto na izolowanej
kopii źródeł. Równoległe, późniejsze zmiany systemu więzi w katalogu roboczym
nie należą do tej paczki ani do commita prototypu.


## Build 33 — pokaz pierwszego „Siad” (2026-11-20)

Aplikacja i widget zostały zbudowane i podpisane jako wersja 33. Aktualizacja
zachowuje dotychczasowy bundle ID i App Group. Zweryfikowano podpis oraz
zgodność PCK z eksportem. Build iOS zakończył się powodzeniem.

Przed instalacją utworzono świeże archiwum Documents Glorii. Po instalacji
wszystkie 29 plików są identyczne bajt po bajcie. Kopia zachowuje Siad 100%,
21 prób i 14 sukcesów; wszystkie pola zapisu przeszły również odczyt i ponowną
serializację bez zmiany wartości. Lista aplikacji potwierdza zainstalowaną
aktualizację 33. Pierwszą próbę uruchomienia iOS zablokował z powodu blokady
ekranu; poproszono użytkownika o odblokowanie. Nie traktujemy instalacji jako
potwierdzenia ręcznego przejścia pokazu na fizycznym telefonie.

Testy: 32/32 zestawy logiki i 27/27 zestawów UI. Nowy ui_sit_tutorial sprawdza
pierwsze wejście, przerwanie i ponowienie, zbyt wczesny klik, zatrzymanie na
klatce kontaktu, spokojną nagrodę, zapis ukończenia w ui.cfg, ponowne odczytanie
preferencji, wyjaśnienia dla trzech poziomów opanowania oraz ekran 320 × 640.
Porównanie stanu przed i po pokazie potwierdza brak zmian pól rozgrywki,
w szczególności umiejętności, więzi, energii i zmęczenia.

Dowody i kopie danych: lokalny `exports/ios-sit-tutorial-v33/` (ignorowany
przez Git). Kod zainstalowanego buildu pochodzi z izolowanej kopii main oraz
zmian pokazu. Równoległe zmiany systemu więzi pozostają w katalogu roboczym
i nie wchodzą do tej aktualizacji ani jej commita.


## Build 34 — przygotowanie i wyjaśnienia pomyłek „Siad” (2026-11-22)

Build aplikacji i widżetu 34 zbudowano, podpisano oraz zainstalowano jako
aktualizację na MagicPhone. Zachowano bundle ID, zespół podpisujący i App Group.
Zweryfikowano podpis oraz zgodność PCK z eksportem. Lista aplikacji na urządzeniu
potwierdza build 34. Pierwsze uruchomienie iOS zablokował z powodu blokady
ekranu; poproszono użytkownika o odblokowanie telefonu.

Przed aktualizacją pobrano świeże Documents i zweryfikowano archiwum ZIP.
Wszystkie 29 plików po instalacji są identyczne bajt po bajcie. Gloria zachowuje
cały zapis, w tym Siad 100%, 21 prób i 14 sukcesów. Nie przywracano starszej
kopii, nie odinstalowywano aplikacji i nie wykonywano migracji modelu psa.

Testy: 32/32 zestawy logiki i 27/27 zestawów UI. Dodatkowy przebieg testu
znacznika potwierdza treść wyjaśnień zbyt wczesnego i późnego kliknięcia oraz
braku kliknięcia. Testy przygotowania sprawdzają próg 1,2 s, jedno żądanie
animacji, ignorowanie kliknięć i sygnałów kontaktu podczas przygotowania,
brak dodatkowych kosztów oraz anulowanie oczekującego ruchu po wyjściu.
Test UI łączy przygotowanie z prawdziwą animacją siadu, oceną i zapisem nagrody.
Zrzut fazy przygotowania przejrzano na ekranie testowym. Nie jest to jeszcze
potwierdzenie ludzkiej oceny tempa na fizycznym iPhonie.

Dowody, logi i kopie: `exports/ios-sit-tempo-v34/` (lokalne, ignorowane przez
Git). Aktualizacja pochodzi z izolowanej kopii main. Równoległe zmiany systemu
więzi w katalogu roboczym nie należą do tego buildu ani commita.


Po odblokowaniu telefonu build 34 został poprawnie uruchomiony. Zrzut ekranu
potwierdza działającą grę z Glorią. Ponowne pobranie Documents po uruchomieniu
potwierdza identyczne wszystkie umiejętności, sukcesy, osiągnięcia, zdjęcia,
dekoracje, więź, formę i postęp podwórka. Zmieniły się tylko potrzeby, zmęczenie,
stan odpoczynku, czas ostatniej sesji oraz historia. Starszej kopii nie
przywracano. Kod zainstalowanej paczki: `c56516e`.

## Build 35 — automatyczny sen i pojawianie się NPC (2026-11-22)

Zbudowano i zainstalowano 0.1.0 (35) jako aktualizację na MagicPhone. Aplikacja
została uruchomiona przez `devicectl`; lista aplikacji potwierdza build 35.
Główny katalog to `/Volumes/KINGSTON/YuFriend`. Paczka zawiera stan main
`d94bebae` wraz z bieżącymi lokalnymi zmianami (w tym więź i linę), utrwalony
w osobnej kopii źródeł przed eksportem. Weryfikacja SHA-256 potwierdziła brak
zmiany plików wykonywalnej logiki względem tej kopii podczas kompilacji,
zgodność PCK z eksportem oraz poprawny podpis aplikacji i widgetu.

Pies sam przesypia około 18 godzin na dobę, budzi się według rytmu dnia
i komunikuje potrzeby. Samo otwarcie aplikacji nie przerywa drzemki. Kolejka
gości podwórka jest zapisywana między wizytami, a limit trzech gości pozwala
dotrzeć także do kota. Motyl i ślimak pojawiają się wcześniej i dłużej zostają;
spokojne chodzenie psa nie przerywa już automatycznie ich obecności. Ograniczenia
pogody, pory dnia i zajęcia psa pozostają częścią mechaniki.

Przed instalacją wykonano i sprawdzono pełny ZIP Documents. Wszystkie 29 plików
po instalacji, jeszcze przed uruchomieniem, było identycznych bajtowo.
Migracja kopii rzeczywistego zapisu v15 → v17 zachowała wszystkie 29 istniejących
pól. Po uruchomieniu na telefonie potwierdzono zachowanie tożsamości Glorii,
wszystkich umiejętności i ich liczników, więzi, osiągnięć, fotografii, dekoracji,
osobowości, zabaw i postępu podwórka. Oryginalny zapis v15 istnieje jako archiwum
identyczne bajtowo. Zmiany potrzeb, zmęczenia, czasu, rytmu, historii odwiedzin
i raportu nieobecności wynikają z normalnej pracy gry. Istniejący limit dziesięciu
ostatnich raportów nieobecności zastąpił jeden najstarszy raport nowym;
osiągnięcia albumu pozostały bez zmian, a pełna historia sprzed aktualizacji
jest w kopii i archiwum v15. Nie odinstalowywano gry ani nie przywracano
starszego zapisu na urządzenie.

Weryfikacja: 35/35 zestawów logiki i 30/30 zestawów UI (pierwszy przebieg 17/30,
a pozostałe przeszły po ustawieniu zegara testowego przed startem sesji
lub zakończeniu powitania w scenariuszach niezwiązanych z pobudką).
Automatyczny test NPC bez ręcznego wywołania pojawienia potwierdza motyla,
ślimaka i dojście kolejki do kota przy szerokości 390 i 320 px. Native:
4234 kontrole widgetu, 700 porównań projekcji, 1150 kontroli planowania
powiadomień i 22 kontrolera.

Na prawdziwym telefonie, po przejściu do tła, kontroler zgłosił powiadomienia
włączone i jedno zaplanowane na 23 listopada o 09:00 czasu warszawskiego.
Dotychczasowy budżet powiadomień jest zachowany. Jest to potwierdzenie planowania,
nie faktycznego wyświetlenia alertu w przyszłości. Po kontroli przywrócono grę
na ekran telefonu. Ludzkiej oceny wyglądu NPC i odbioru powiadomień nie zastępują
testy na Macu ani sama instalacja.

Kopie, zamrożone źródła, podpisana aplikacja, manifesty i logi:
`exports/ios-sleep-npc-v35/` (lokalne, ignorowane przez Git).

## Build 36 — tydzień powiadomień bez otwierania gry (2026-11-22)

Zainstalowano 0.1.0 (36) na MagicPhone jako aktualizację, z tym samym bundle ID,
zespołem i App Group. Lista aplikacji potwierdza numer 36. Kompilacja i podpis
aplikacji oraz widgetu przeszły, PCK jest identyczny z eksportem. Źródła pochodzą
z `/Volumes/KINGSTON/YuFriend`; manifest potwierdza zachowanie wszystkich zmian
buildu 35, w tym interakcji z przedmiotami i błysków zamiast plakietek podwórka.
Zmieniły się planista, kontroler i integracja tła powiadomień, opis ustawień
oraz numer buildu. Kopia źródeł jest utrwalona przed eksportem.

Plan obejmuje siedem lokalnych dni od ostatniego zapisu, do 28 terminów łącznie,
z dotychczasowym limitem czterech na dzień i ruchome 24 godziny, ciszą nocną
oraz przewidywaniem potrzeb. Kontroler obsługuje całą kolejkę, a zadanie tła
czeka na zakończenie jej rejestrowania. Nie zmieniano schematu zapisu ani
mechaniki spadku potrzeb.

Przed instalacją pobrano Documents po przejściu gry do tła, sprawdzono ZIP
i zapisano kopię na KINGSTON. Wszystkie **31 plików po instalacji, przed
uruchomieniem, pozostało identycznych bajtowo**, w tym cały zapis v17 Glorii,
zdjęcia i archiwa. Nie odinstalowywano aplikacji ani nie przywracano kopii.

Testy: 3422 kontrole planisty, 30 kontrolera, 10 ustawień Godota i 52 UI;
kontrola typów iOS z ostrzeżeniami jako błędami. Sprawdzono widok ustawień
320 px. Nie powtarzano pełnej regresji niezmienionej mechaniki gry.

Pierwszą próbę uruchomienia zatrzymał zablokowany ekran. Po odblokowaniu przez
użytkownika build 36 został uruchomiony i sprawdzony na iPhonie. Po przejściu
do tła kontroler potwierdził `status: on`, `enabled: true`, `pending: 26`.
Kolejka zawiera terminy od **23 listopada 09:00 do 29 listopada 12:00** czasu
warszawskiego; w pełnych dniach o 09, 12, 15 i 18. Dotychczasowy wykorzystany
budżet pozostał zachowany. Jest to potwierdzenie zarejestrowania harmonogramu,
nie obserwacja doręczenia przyszłych alertów.

Odczyt Documents po uruchomieniu potwierdza tę samą Glorię, wszystkie
umiejętności i ich liczniki, więź, osiągnięcia, zdjęcia, zabawy, osobowość
oraz postęp podwórka. Nie brakuje żadnego pliku; archiwa i fotografie są
identyczne bajtowo. Zmieniły się wyłącznie potrzeby, czas ostatniego zapisu,
historia wizyty i rytm podczas normalnej pracy gry. Format pozostaje v17.

Kopie, zamrożone źródła, podpisana aplikacja, manifesty i logi:
`exports/ios-week-reminders-v36/` (lokalne, ignorowane przez Git).


## Build 37 — samopoczucie i przytulanie (2026-11-23)

Zbudowano, podpisano i zainstalowano 0.1.0 (37) na MagicPhone jako aktualizację.
Potwierdzono numer aplikacji i widgetu, podpis, dotychczasowy bundle ID,
zespół P665WUWCN4, App Group i zgodność PCK z eksportem. Źródła obejmują
lokalne wdrożenie samopoczucia i przytulania; ich manifest pozostał zgodny
przez cały eksport i kompilację.

Przed budową pobrano Documents Glorii i utworzono zweryfikowany ZIP. Bezpośrednio
przed instalacją powtórzono kopię. Oba archiwa zachowano na KINGSTON.
Po instalacji, przed uruchomieniem, wszystkie **31 plików** pozostało identycznych
bajtowo. Zapis nadal v17; test odczytu i ponownego zapisu świeżej kopii zachował
wartości wszystkich **30 pól**. Nie odinstalowywano gry ani nie przywracano
starszej kopii na urządzeniu.

Weryfikacja: 69 sprawdzeń samopoczucia i zachowania zapisu na świeżej kopii
Glorii; brak błędów. Wdrożenie pochodzi z przetestowanego stanu 36/36 zestawów
logiki i 31/31 UI, z dodatkową końcową kontrolą przytulania, dymków i głównych
ekranów. Nie wykonywano czynności w rzeczywistym zapisie psa.

Początkowo iOS blokował start komunikatem „Niezaufany deweloper”. Użytkownik
zweryfikował profil w ustawieniach telefonu, po czym build 37 uruchomił się
poprawnie. Potwierdzono procesy aplikacji i widgetu oraz zrzut rzeczywistego
ekranu: Gloria, „Stęskniona” i przycisk „Przytul”. Podpis i nowe profile są
poprawne, ważne do 30 listopada 2026. Gra została przywrócona na ekran telefonu.

Kopia Documents po uruchomieniu zachowuje tożsamość, opanowanie i liczniki
wszystkich sztuczek, więź i jej postęp, osiągnięcia, fotografie, dekoracje,
kolekcje, ogródek, przygody i zabawy. Nie brakuje żadnego wcześniejszego pliku;
archiwa i fotografie pozostają identyczne bajtowo. Zmiany potrzeb, snu,
znaczników czasu, historii, charakteru dnia i raportu nieobecności pochodzą
z normalnego działania gry. Zmiany formy ćwiczeń, cech i dnia refleksji
odtworzono dokładnie istniejącymi `PracticeSystem.sync` i
`PersonalitySystem.reflect` na kopii sprzed startu. Wszystkie wspólne wpisy
albumu są identyczne; limit dziesięciu raportów nieobecności zastąpił najstarszy
nietrwały raport nowym, bez utraty osiągnięć. Pełna historia sprzed aktualizacji
pozostaje w kopiach ZIP. Format nadal v17.

Nie wykonywano minigry na rzeczywistym zapisie Glorii; fizyczna ocena gestu
należy do próby użytkownika.

Kopie, paczka, manifesty i logi: `exports/ios-cuddle-v37/` (lokalne, ignorowane
przez Git). Kopie: `gloria-before-build37.zip` i
`gloria-final-before-build37.zip`. Wynik: `verification.json`.


## Build 38 — ogród, kuchnia i menu obiektów (24.11.2026)

Zbudowano, podpisano, zainstalowano jako aktualizację i uruchomiono 0.1.0 (38) na MagicPhone. Aplikacja i widget mają numer 38, dotychczasowy bundle ID, zespół P665WUWCN4 i App Group. Podpis oraz zgodność PCK z eksportem zweryfikowano. Źródła wykonawcze pozostały identyczne podczas budowy; potem uściślono testy i uzupełniono dokumentację.

Pakiet zawiera nowe tło ogrodu, osobne sprite’y, kuchnię i menu przy krzakach, wodzie oraz aporcie z dostępną komendą. Zachowano mapę, powrót do domu, wyjście na potrzebę, sprzątanie i minigry oraz samopoczucie i przytulanie z buildu 37. Schemat zapisu nadal v17.

Przed aktualizacją pobrano dwie kopie Documents, w tym końcową po przejściu gry w tło. Wszystkie 31 plików pozostało identycznych bajtowo po instalacji, przed uruchomieniem. Próba odczytu i ponownego zapisu kopii Glorii zachowała wszystkie 30 pól (69 sprawdzeń zestawu z fixture). Po uruchomieniu trwałe postępy, umiejętności, więź, osiągnięcia, zdjęcia i ogródek pozostały bez zmian. Zmieniły się potrzeby, czas i dane wizyty: history, journal, life oraz rhythm. Wspólne wpisy dziennika są identyczne; raport zapisuje rotację nietrwałych raportów i aktualizację generowanego cache shaderów. Wszystkie wcześniejsze pliki istnieją; nie wykonywano czynności w rzeczywistym zapisie psa.

Weryfikacja: 36/36 zestawów logiki i wszystkie 33 zestawy UI po sprawdzeniu dwóch nieudanych prób pierwszego przebiegu. ui_play przeszedł przy ponowieniu 46/46 bez zmiany kodu. W ui_water sprecyzowano wybór widocznego celu na mapie zamiast emitowania sygnału ukrytego przycisku (148/148). Nowy test menu pokrywa wybór ze sceny (43/43), anulowanie, zmianę dostępności i tło. Obejrzano menu 320/390 px; sprawdzono układ poziomy i skalowanie 3×. Fizyczna ocena gestów przez użytkownika pozostaje do wykonania.

Kopie, podpisana aplikacja, podglądy, logi, manifest i raport: `exports/ios-garden-v38/`. Eksport powtórzył znane ostrzeżenia skalowania ikony, ustawienia splashu i lokalnego generatora grafik widgetu. Konfiguracji Androida nie eksportowano na urządzenie.


## Build 39 — minigry, chwyty i wibracje (25 listopada 2026)

Zbudowano, podpisano, zainstalowano jako aktualizację i uruchomiono 0.1.0 (39)
na MagicPhone. Aplikacja i widget mają numer 39, ten sam bundle ID, zespół
P665WUWCN4 i App Group. Podpis oraz zgodność PCK z eksportem zweryfikowano;
manifest źródeł pozostał niezmienny podczas budowy.

Przed budową i bezpośrednio przed instalacją zabezpieczono Documents Glorii.
Po instalacji wszystkie 33 wcześniejsze pliki były identyczne bajtowo.
Po uruchomieniu schemat pozostał v17; nie zmieniły się tożsamość, sztuczki,
więź, osiągnięcia, kolekcje, zdjęcia, dekoracje, preferencje ani pozostałe
trwałe postępy. Zmieniły się tylko potrzeby, zmęczenie, rytm, czas ostatniej
wizyty i dane relacji z nieobecności. Sprawdzono zachowanie wspólnych wpisów
Albumu i wszystkich wcześniejszych plików. Nie odinstalowywano gry ani nie
przywracano starszego zapisu na telefonie.

Weryfikacja: 40 zestawów logiki, 36 UI łącznie z końcowymi powtórkami oraz
69 sprawdzeń odczytu i ponownego zapisu świeżej kopii Glorii. Zrzut z fizycznego
telefonu potwierdza uruchomienie gry z Glorią. Nie jest to fizyczna próba nowych
minigier ani odczucia wibracji. Zakres funkcji: [opis minigier](minigry-2026-11-25.md).

Kopie, manifest, wynik porównania i logi: `exports/ios-games-v39/` (lokalne,
ignorowane przez Git).

## Build 40 — picie, przyjaźnie i trzymanie piłki (25 listopada 2026)

Zainstalowano i uruchomiono aktualizację 0.1.0 (40) na MagicPhone, z zachowaniem
bundle ID, podpisu i widgetu. Zabezpieczono Documents przed instalacją.
Wszystkie 33 pliki były identyczne bajtowo bezpośrednio po aktualizacji.
Po uruchomieniu zmieniły się wyłącznie potrzeby i czas ostatniej wizyty;
pozostałe pola oraz schemat v17 pozostały bez zmian. Zrzut potwierdza Glorię
w mieszkaniu. Nie wykonywano minigier na jej rzeczywistym zapisie.

Przeszło 41/41 zestawów logiki, 69 sprawdzeń na kopii zapisu Glorii oraz
16 sprawdzeń UI chwytu/trzymania z poprzedniego etapu. Podpis zweryfikowany.
Kopie i raport: `exports/ios-home-v40/` (lokalnie, poza Git).
Freestyle powstaje po tym wydaniu i nie jest częścią buildu 40.

## Build 41 — bańki i freestyle (25 listopada 2026)

Podpisana aktualizacja 0.1.0 (41) została zainstalowana i uruchomiona na
MagicPhone. Numer aplikacji i widgetu: 41, identyfikatory i App Group bez zmian.
Zweryfikowano podpis, identyczny PCK z eksportem oraz niezmienność źródeł
wykonawczych podczas końcowej budowy.

Zabezpieczono Documents przed budową i bezpośrednio przed instalacją.
Wszystkie 33 wcześniejsze pliki były identyczne bajtowo po instalacji.
Po starcie zmieniły się potrzeby, czas wizyty i jeden licznik wizyty wieczornej
w historii; pozostałe dane psa, w tym sztuczki, więź, ogródek, Album i zdjęcia,
pozostały bez zmian. Schemat nadal v17. Zrzut fizycznego ekranu pokazuje Glorię
w mieszkaniu. Nie wykonywano rund na rzeczywistym zapisie.

Regresja: 43/43 zestawów logiki, 38/39 UI w pierwszym przebiegu. Test baniek
wykrył przesunięcie pyska przy zmianie klatki; po synchronizacji przed
renderowaniem przeszedł 22/22 sprawdzenia. Poprawka weszła do ponownie
zbudowanej i zainstalowanej paczki. Kopia Glorii: 69/69 sprawdzeń zapisu.

Kopie, manifest, logi i porównanie: `exports/ios-bubbles-v41/` (lokalnie).
Zakres: [bańki](banki-mydlane.md), [freestyle](psi-freestyle.md).
Do próby palcem na telefonie: [lista testów ręcznych](testy-reczne-build-41.md).

## Build 42 — widoczne zabawy i korekty animacji (25 listopada 2026)

Zainstalowano i uruchomiono 0.1.0 (42) na MagicPhone. Numer 42 potwierdzono
odczytem aplikacji z urządzenia; aplikacja i widget mają poprawny podpis.
PCK odpowiada eksportowi, źródła wykonawcze nie zmieniły się podczas budowy.

Poprzednie menu miało krótki obszar przewijania: nowe gry znajdowały się pod
trzema starymi. Teraz siatka pokazuje wszystkie osiem pozycji bez przewijania
na ekranach 320/390 pkt. Skorygowano punkty chwytu piłki, zasłanianie jej
przez pysk i brak cienia przy trzymaniu. Jedzenie i picie korzystają ze
spójnego arkusza, skali oraz zakotwiczenia na przejściach.

Przeszło 43/43 zestawów logiki, 40/40 UI i 69 sprawdzeń na kopii Glorii.
Test menu sprawdza widoczność wszystkich przycisków; test animacji bada
ciągłość klatek i skalę. Obejrzano menu, piłkę w obu kierunkach i picie.

Wszystkie 33 pliki Documents pozostały identyczne bajtowo po instalacji.
Po uruchomieniu zmieniły się jedynie potrzeby, zmęczenie, czas i rytm odpoczynku.
Trwałe postępy, umiejętności, więź, Album i ogródek są niezmienione; schema v17.
Fizyczny zrzut potwierdza start z odpoczywającą Glorią. Nie wykonywano nowych
rund na rzeczywistym zapisie. Kopie i raport: `exports/ios-animation-v42/`.
Do wykonania: [krótkie próby ręczne](testy-reczne-build-42.md).

## Build 43 — agility na czas (25 listopada 2026)

Zainstalowano i uruchomiono 0.1.0 (43) na MagicPhone. Numer 43 odczytano
z urządzenia. Aplikacja i widget zachowują identyfikatory i podpis; PCK
odpowiada eksportowi, a źródła wykonawcze końcowej paczki były niezmienne.

Nowy tryb jest dostępny w menu dziewięciu zabaw i przy torze w zbliżeniu.
Spokojny tor zachowuje trening Zostań. Nowy przejazd ma odliczanie, komendy,
postój za błąd, czas od startu do mety, gwiazdki, rekord i wspomnienie.
Opis i próby ręczne: [agility na czas](agility-na-czas.md).

Przeszło 44/44 zestawów logiki. Pierwszy przebieg UI: 40/41; stary test toru
nie wybierał trybu w nowym menu. Po dostosowaniu wyboru Spokojnego toru
przeszedł 156/156 sprawdzeń. Końcowe testy nowego toru: 58 logiki i 22 UI,
z rzeczywistym ruchem, skokiem i anulowaniem w locie. Menu: 58 sprawdzeń,
wszystkie dziewięć zabaw widoczne przy 320/390 pkt. Kopia Glorii: 69/69.

Zabezpieczono Documents przed budową i bezpośrednio przed instalacją.
Wszystkie 33 pliki były identyczne bajtowo po aktualizacji. Po uruchomieniu
zmieniły się tylko potrzeby, czas, rytm odpoczynku i jeden licznik wizyty
wieczornej. Pozostałe postępy, sztuczki, więź, ogródek i Album są niezmienione;
schema v17. Zrzut fizycznego telefonu pokazuje odpoczywającą Glorię.
Nie wykonywano rund w rzeczywistym zapisie; ocena gestów pozostaje do próby
użytkownika. Kopie, manifest i raport: `exports/ios-agility-v43/` (poza Git).


## Build 47 — trwałe samopoczucie, 7 grudnia 2026

Zainstalowano i uruchomiono build 47 na MagicPhone. Bazą jest zweryfikowany `origin/main` `1b473448f08978934809b7dba076ca7b0c275680` oraz lokalny pakiet samopoczucia. Grafiki, sceny, układ interfejsu i sekwencje animacji pozostają zgodne z main; przebudowa z `codex/scene-layers` nie została przeniesiona.

Przed instalacją wykonano pełną kopię Documents. Wszystkie 36 plików po instalacji, przed uruchomieniem, było identycznych bajtowo. Po uruchomieniu potwierdzono zapis v18, imię Gloria, zachowanie trwałych postępów i zdjęć oraz stan emocji z zerową tęsknotą na starcie migracji. Zachowana jest również kopia v17. Świeża kopia danych przeszła 124 sprawdzenia migracji i samopoczucia. Kompilacja Xcode i weryfikacja podpisu zakończyły się powodzeniem.

Przypomnienia mają status `on`; przy grze na pierwszym planie `pending: 0` jest oczekiwane. Po przejściu w tło status urządzenia i ledger potwierdziły 28 zaplanowanych przypomnień. Ocena codziennego tempa emocji pozostaje do sprawdzenia. Instalacja nie potwierdza jeszcze dostarczenia powiadomień ani komfortu zabawy na telefonie. Dowody i kopie: `exports/ios-emotions-v47/`.


## Build 49 — różnorodność i stabilność, 7 grudnia 2026

Build 49 obejmuje pakiety 48 i 49, oparte na zweryfikowanym origin/main `1b473448f08978934809b7dba076ca7b0c275680`. Zainstalowano go jako aktualizację i uruchomiono na MagicPhone. Przed uruchomieniem wszystkie 38 plików Documents było identycznych bajtowo z kopią sprzed instalacji. Po uruchomieniu potwierdzono zachowanie trwałych postępów i zdjęć Glorii oraz zapis v18.

Weryfikacja: 45/45 zestawów logiki, 136 sprawdzeń na kopii Glorii, 16 sprawdzeń UI, 5592 sprawdzenia widgetu i 894 projekcje zgodne z Godot, testy planera i kontrolera przypomnień. Kompilacja Xcode i podpis poprawne. Ocena naturalności zaproszeń i trzyminutowej przerwy należy do testów użytkownika. Raport można skopiować z profilu pieska. Kopie i dowody: `exports/ios-variety-v49/`.
