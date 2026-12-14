# YuFriend 0.1.0 (61) · 14 grudnia 2026

Wydanie łączy trzy pakiety z [audytu buildu 58](audyt-2026-12-14.md). Gra zachowuje dotychczasową grafikę, układ pokoju i zapis v19. Na iPhonie 15 Pro Max aktualizacja 58 → 61 zachowała 47 z 47 plików w Documents bajt po bajcie. [Stan weryfikacji na urządzeniu](test-ios.md) obejmuje osobno instalację i pierwsze uruchomienie.

| Powrót do psa | Po wspólnej chwili | Ulubione miejsce |
|---|---|---|
| <img src="images/build-61/powrot-390.png" width="214" alt="Gloria prosi o wspólne siedzenie"> | <img src="images/build-61/chwila-390.png" width="214" alt="Odnośnik do wspomnień po pocieszeniu"> | <img src="images/build-61/ulubione-320.png" width="185" alt="Pies proponuje odwiedziny przy środkowym krzaku"> |

Zrzuty pochodzą z lokalnego Godota. Użyto sztucznych danych, w tym imienia z 24 znakami. Liczby na ekranach dotyczą psów testowych.

## 59 · Bezpieczny powrót

- **Główna gra i próba opieki.** Każda ma osobny zapis. Gra sprawdza poprawność znacznika, tożsamość psa oraz dostępność zapisu lub kopii. Uszkodzona próba pozostaje na dysku. Jeśli nie można zapisać ostatniej czynności, gracz może ponowić próbę, zostać albo świadomie wrócić bez zapisywania ostatniej zmiany. Wadliwy lub nowszy zapis główny pozostaje chroniony.
- **Zapisywanie.** Przy zwykłej opiece „Czeka na zapis” i „Ponów” pozwalają utrwalić pełny efekt wraz z emocjami, bez powtarzania czynności. Operacje wymagające zatwierdzenia, m.in. trening, kąpiel i rozliczenie gry, po nieudanym zapisie cofają zmiany. Przetestowano zablokowany plik tymczasowy, rotację kopii i ostatnią zmianę nazwy.
- **Drzemka.** Po przejściu w tło gra i widżet uwzględniają pozostały czas ręcznej drzemki, próg energii 85, minimum sześciu sekund oraz początek snu planowego. Podczas snu „Dziś” oferuje Album i świadome obudzenie. [Testy powrotu](../tests/test_safe_return.gd) obejmują krótkie przerwy, zmianę okna snu, dwa wznowienia i cofnięcie zegara.

## 60 · Krótka wizyta

- **„Dziś” i zabawy.** Przy chorobie przycisk proponuje aktualną pomoc. Bańki, Berek, Frisbee, Tor na czas i ogródek prowadzą przez drzwi do wybranej aktywności. [Reguły dostępności](../scripts/systems/activity_access.gd) są sprawdzane ponownie w drodze i po dotarciu. Anulowanie usuwa zamiar. Jeśli do tańca lub toru brakuje sztuczki, kafelek pokazuje próg i prowadzi do treningu. W nagłówku treningu jest powrót do zabaw.
- **Pamięć i odpoczynek.** Gra odróżnia uruchomienie zabawy od udziału gracza. Pusta runda bez ruchu nie uczy upodobań. Taniec nie zalicza zgody na piłkę. Po chowanym, zabawie w wodzie lub pocieszeniu są trzy minuty ciszy od kolejnych zaproszeń. Gracz nadal może sam wybrać aktywność. Otwarta instrukcja przed snem daje ostrzeżenie po 15 sekundach oczekiwania i zamyka się po 35 sekundach.
- **Czytelność.** Widżet uwzględnia stan psa również w drugim wierszu. Gra używa „Podpowiedz” niezależnie od imienia, pokazuje rzeczywisty przyrost po kąpieli i odkrywa ulubione głaski po trafieniu w odpowiednie miejsce. Zachowano wcześniejsze odkrycia. Dobrowolny raport lokalny zawiera tryb sesji, etap pomocy i kategorię problemu.
- [Testy logiki krótkiej wizyty](../tests/test_short_visit.gd) i [testy interfejsu](../tests/ui_short_visit.gd) obejmują przerwanie przejścia, porę snu, lek, trening i mały ekran.

## 61 · Ulubione miejsce

1. **Po powrocie** gracz od razu widzi psa i jego aktualną potrzebę. Po dłuższej nieobecności historia trafia do Albumu. „Co się działo?” otwiera ją na życzenie. Przy smutku można posiedzieć razem, wybrać głaski albo wyjść. Podczas snu pierwszeństwo ma godzina pobudki.
2. **Na podwórku** pies zapamiętuje świadomie wybrany krzak po ukończonym węszeniu lub legowisko w cieniu po trzech sekundach odpoczynku. Jedno miejsce liczy się najwyżej raz na wizytę. Krótki powrót do pięciu minut podtrzymuje wizytę. Trzy wizyty z wyborem wśród ostatnich ośmiu takich wizyt wystarczą do poznania upodobania. Przy remisie decyduje nowszy wybór. W profilu widać aktualne miejsce, w Albumie pojawia się jedno wspomnienie.
3. **Przy następnej wizycie** pies może podejść, obejrzeć się i zaproponować wspólną chwilę. Zaproszenia respektują deszcz, energię, potrzeby, porę snu i ciszę po zabawie. Dotknięcie krzaka, przyjęcie lub pominięcie zaproszenia psa nie wzmacnia automatycznie jego preferencji. „Później” zachowuje więź. „Dziś” okazjonalnie przypomina znaną zabawę. Nie ma dodatkowej serii, nagrody ani powiadomień. [Testy dwóch psów](../tests/test_favorite_places.gd) obejmują też zmianę zwyczaju i ponowne otwarcie.
4. **Album** tworzy listę zdjęć po wejściu do zakładki, zachowuje kontrolki i tekstury niezmienionych zdjęć oraz odczytuje najwyżej jeden nowy PNG na klatkę w okolicy widocznego przewinięcia. W lokalnym teście 24 zdjęć widok początkowy potrzebował dwóch obrazów. Ostatnie zdjęcie wczytało się po przewinięciu. [Test Albumu](../tests/ui_keepsakes.gd) sprawdza też usunięcie z potwierdzeniem. Czas na fizycznym iPhonie wymaga osobnego pomiaru.

## Wyniki weryfikacji

| Obszar | Wynik |
|---|---|
| Czysty import z archiwum kodu wydania 61, Godot 4.7.2 na Macu | 49/49 zestawów logiki oraz 43/43 zestawy UI |
| Przyniesienie piłki | 5 nastrojów, 8 sprawdzeń na każdy. Pies niesie piłkę, odkłada ją, a po odbiciu można rzucić ją ponownie |
| Swift i Godot | 6618 sprawdzeń widżetu, w tym 1011 zgodnych symulacji stanu psa |
| Przypomnienia | 3454 sprawdzenia planowania i 32 kontrolera |
| Podpisany pakiet | Kompilacja Debug telefonu i rozszerzenia widżetu 61. Zweryfikowany podpis, identyfikator aplikacji, zespół i grupa aplikacji |
| Dane telefonu na odizolowanych kopiach | Sprawdzono grę i interfejs z pakietu PCK aplikacji, odczyt zdjęcia, rozdzielenie zapisów, przejście v18 → v19 z zachowaniem oryginalnego pliku, ponowienie zapisu oraz wznowienie v19 |

[Instrukcja uruchomienia](uruchomienie-i-testy.md) opisuje projekt. Do sprawdzenia całego wydania służą poniższe polecenia z katalogu projektu. Zestawy testowe korzystają z odrębnych danych.

```sh
python3 tools/run_game_tests.py
python3 tools/run_game_tests.py --ui
sh tools/test_ios_widget.sh
sh tools/test_ios_reminders.sh
```

Skrypt wypisuje osobno diagnostykę silnika. Testy celowo wywołują błędy zapisu i odczytu wadliwej konfiguracji. Podczas części przebiegów przy zamykaniu Godota pojawiały się komunikaty o zasobach audio. Wprowadzono wspólne zatrzymywanie dźwięku przed wyjściem z testów i kontrolę zapisu zrzutów na czystym dysku. Końcowy import i przebieg 92 zestawów zapisał sześć oczekiwanych obrazów testu dymków. Po poprawce zamykania dwóch pozostałych scen obie próby (`ui_sit_marker` oraz `ui_smoke`) przeszły osobno bez ostrzeżeń o zasobach.

Pozostają obserwacje wymagające człowieka i fizycznego sprzętu. Obejmują gesty i wibracje, blokadę ekranu w trakcie drzemki i wspólnego siedzenia, odświeżenie małego i średniego widżetu, faktyczne doręczenie oraz odwołanie przypomnienia. [Próba tygodniowa](test-tygodniowy.md) opisuje kryteria odbioru z udziałem graczy.
