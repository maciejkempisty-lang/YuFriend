# Powrót do Glorii, widget i audyt zabaw

YuFriend 0.1.0 (85) · 18 grudnia 2026 · zapis v19

## Dlaczego dwa dni prawie nic nie zmieniały

W wersjach 81 i 84 smutek, osłabienie i choroba były już dostępne. Mogły zostać wylosowane podczas spokojnego czuwania w domu. Choroba miała 4% szans w kwalifikującym się oknie i tygodniową przerwę między losowaniami. Długa nieobecność uruchamiała tęsknotę. Gra i widget zatrzymywały spadek potrzeb po pierwszych ośmiu godzinach.

Odtworzyłem ten sam powrót w trzech wersjach gry na odizolowanych kopiach zapisu z 16 grudnia. Punktem wyjścia była pora wieczorna, sytość 96,1% i czystość 98,3%. Symulacja przesuwa czas od ostatniego zapisu. Nie zmienia zegara urządzenia.

| Przerwa | Wersje 81 i 84 | Wersja 85 | Sytość i czystość w 85 | Pierwszy krok w 85 |
| --- | --- | --- | --- | --- |
| 8 godz. | Śpi spokojnie | Śpi spokojnie | 75,9% i 89,6% | Pozwolić spać |
| 12 godz. | Stęskniona | Stęskniona | 57,6% i 81,8% | Zaproszenie do wspólnej chwili |
| 16 godz. | Śpi, stęskniona | Śpi, smutna | 42,7% i 75,4% | Bliskość po pobudce |
| 24 godz. | Stęskniona | Osłabiona | 15% i 61,4% | Nakarmić |
| 36 godz. | Stęskniona | Osłabiona | 15% i 44,9% | Nakarmić |
| 48 godz. | Stęskniona | Chora | 15% i 24,5% | Podać lek |
| 72 godz. i tydzień | Stęskniona | Chora | 15% i 15% | Podać lek |

W obu wcześniejszych wersjach sytość i czystość od ósmej godziny do końca testu wynosiły 75,9% i 89,6%. Po dwóch dobach Gloria przyjmowała propozycję zabawy. W wersji 85 czeka na pomoc.

## Jak pomóc Glorii

Progi dotyczą **czasu czuwania**. Przy domyślnych ustawieniach Gloria czuwa sześć godzin na dobę. Sen i drzemki zatrzymują naliczanie tęsknoty i czasu bez opieki. Podczas planowego snu sytość i czystość opadają w tempie 35% zwykłego tempa. Pora wyjścia, poprzednie potrzeby, przesunięcia rytmu i wcześniejsza opieka wpływają na wynik.

| Stan | Warunek po przerwie | Co pomaga |
| --- | --- | --- |
| Stęskniona | Godzina czuwania bez kontaktu | Głaskanie, przytulanie lub ukończona zabawa |
| Smutna | 3 godziny czuwania bez kontaktu | Przytulenie albo dwa etapy wspólnego siedzenia po 7 sekund. W połowie Gloria podaje łapę |
| Osłabiona | 6 godzin czuwania bez opieki oraz sytość lub czystość do 35% | Najpierw pilne potrzeby, potem woda, kocyk i 10 sekund razem |
| Chora | 12 godzin czuwania bez opieki, sytość do 25% i czystość do 30% | Jedna dawka w domu. Następnie pilne potrzeby i odpoczynek. Lek działa po minucie, można też odpocząć razem |

W trakcie choroby po dawce widać „Zdrowieję”. Gra pamięta podanie leku i nie pozwala podać go drugi raz. Przy pozostałych stanach pierwszeństwo mają brak energii, głód i brudna sierść. Nastrój w nagłówku, komunikat Glorii i ekran „Dziś” wskazują pierwszy krok. Po ustąpieniu dolegliwości przy bardzo niskiej sytości lub czystości nadal trzeba zająć się tą potrzebą przed kolejną zabawą.

Samo otwarcie gry nie kasuje zaniedbań. Posiłek lub pielęgnacja przy potrzebie poniżej 60%, pomoc przy osłabieniu i lek zerują licznik braku opieki. Wspólna zabawa łagodzi tęsknotę. Powrót po przerwie nie wymaga pomyślnego losowania. Wcześniejsze losowe epizody nadal mogą się pojawiać przy dobrej opiece.

Gra odtwarza do 72 godzin rytmu. Pasywny spadek potrzeb zatrzymuje się na 15%. Opanowane komendy, więź, osiągnięcia i pamiątki pozostają przy Glorii. Dzienna forma ćwiczeń zmienia się zgodnie z kalendarzem, tak samo jak w wersji 81.

### Widok po powrocie

Przykłady z testowego zapisu przy pobudce. W tabeli powyżej użyto innej pory powrotu.

| Smutek | Osłabienie | Choroba |
| --- | --- | --- |
| ![Smutek](images/build-85/powrot-16.png) | ![Osłabienie](images/build-85/powrot-24.png) | ![Choroba](images/build-85/powrot-48.png) |

[Przykład na ekranie 320 × 640](images/build-85/maly-ekran.png)

## Widget i przypomnienia

Gra publikuje stan po zapisie. Widget przelicza go na kolejne godziny i uwzględnia sen, kondycję oraz pilne potrzeby. Mały wariant i ekran blokady pokazują pierwszą czynność oraz procent potrzeby. Średni pokazuje wszystkie pięć wskaźników. Dokładną chwilę prezentacji wybiera iOS. Włączenie powiadomień pozostaje opcjonalne. Sama prognoza może wywołać przypomnienie o zajrzeniu do psa. Prośba o lek w powiadomieniu wymaga potwierdzenia w zapisie.

![Podgląd średniego widgetu w symulatorze](images/build-85/widget-medium-48.png)

[Harmonogram widgetu](widget-ios.md) · [Przypomnienia](powiadomienia-ios.md) · [Format i ochrona danych](model-danych-i-zapis.md)

## Usterki zabaw i treningu

| Obserwacja | Poprawka i sposób sprawdzenia |
| --- | --- |
| Różne wejścia do zabawy omijały prośbę o opiekę | Menu, zabawki, polecenia, przejście na podwórko i gry ze znajomymi ponownie sprawdzają potrzeby. Test obejmuje również „siad” po długiej przerwie |
| Anulowany gest mógł zakończyć podanie | Po anulowaniu podniesienie palca nie zalicza celu. Nadal działa celowe stuknięcie lub przeciągnięcie |
| Dotknięcie pustego miejsca mogło zaliczyć zadanie w zabawie grupowej | Strumień zaczyna się przy wężu. Testy odrzucają pustą podłogę, niebo nad balonem i zły początek gestu. Pozostają przyciski z nazwami |
| Sześć aktywności trafiało do pamięci treningu | Wodne szaleństwo, skradanie, balony, detektywi, budowanie bazy i trening Miki mają własne wpisy zachowywane po wczytaniu |
| Część zabaw w czasie przerwy między nagrodami nie łagodziła tęsknoty | Ukończona wspólna runda daje poczucie bliskości bez ponownego naliczania nagrody. Anulowanie i nieudany zapis nie zaliczają ukończenia |
| Spadek sytości lub czystości w trakcie rundy mógł zablokować pochwałę | Rozpoczętą grę grupową można rozliczyć raz. Przed następną rundą Gloria poprosi o opiekę |

Testy obejmują też błąd zapisu po dawce, zmianę psa lub zapisu w trakcie gry, przejście w tło, wznowienie, wejścia co sześć godzin bez opieki, opiekę podczas czuwania i powrót po tygodniu. [Zakres testów wydania](test-ios.md).
