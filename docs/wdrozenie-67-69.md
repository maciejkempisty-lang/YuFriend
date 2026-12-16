# Pakiety 67–69 · emocje, pamięć i ruch

YuFriend 0.1.0 (69) · 16 grudnia 2026 · [Zapis v19](model-danych-i-zapis.md) · [Testy iPhone’a](test-ios.md)

## 67 · Jak pomóc Glorii

Po godzinie czuwania bez wspólnej chwili Gloria może być **stęskniona**. Po dłuższej przerwie potrafi sama podejść po głaski. Możesz z nią posiedzieć, pogłaskać ją albo od razu się pobawić, jeśli ma na to siłę. Nawet dwie długie przerwy tego samego dnia nie wymuszają pocieszania. Sen zatrzymuje licznik tęsknoty.

| Co widzisz | Jak reaguje Gloria | Co możesz zrobić |
|---|---|---|
| Stęskniona | Podchodzi bliżej, nadstawia brodę lub ucho | Wybierz dowolną dostępną wspólną chwilę |
| Smutna | Szuka bliskości i odmawia zabawy | Pogłaszcz ją lub posiedźcie razem. Po 7 sekundach poda łapę, po kolejnych 7 się uspokoi |
| Osłabiona | Siedzi skulona, potem kładzie się pod kocykiem | Podaj wodę, otul ją i zostań przy niej przez 10 sekund. Osłabienie ustępuje też samo po 2 godzinach |
| Chora | Leży i chwilami drży | Podaj lek w domu. Jedna dawka wystarczy |
| Zdrowieję | Odpoczywa po dawce | Możesz zostać przy niej na 10 sekund albo pozwolić jej odpocząć przez minutę |

Podczas snu gra czeka na pobudkę. Gdy Gloria czuwa, dymek, „Dziś”, opis pod buźką i widżet uwzględniają najpierw potrzebną dawkę leku. Potem liczą się pilne zmęczenie, głód i higiena, a następnie spokojna opieka. Głodnej i smutnej Glorii najpierw daj jedzenie. Przy chorobie po ręcznym obudzeniu w nocy możesz od razu podać lek. Kolejną dawkę blokuje również ponowne otwarcie aplikacji.

Szansa choroby pozostaje na poziomie 4% w kwalifikującym się oknie czuwania. Od poprzedniego początku choroby musi upłynąć co najmniej siedem dni. Gra nie zwiększa tego ryzyka po nieobecności.

Regeneracja po śnie obejmuje też energię w ocenie samopoczucia. W teście snu od 07:00 do 09:00 energia wzrasta z 50 do 76 przy otwartej grze i po wznowieniu. Gra uwzględnia wcześniejszą regenerację tylko raz, również w starszym zapisie z zaniżoną energią emocjonalną.

### Gesty podczas opieki

Poniższe ujęcia pokazują syntetyczny zapis testowy na Macu. Pochodzą z testu uruchomionego na pakiecie gry dołączonym do podpisanej aplikacji 69.

| Nadstawianie brody | Skulona pozycja | Odpoczynek podczas choroby |
|---|---|---|
| ![Gloria nadstawia brodę](images/build-69/pose-sad.png) | ![Gloria siedzi skulona](images/build-69/pose-weak.png) | ![Gloria leży na dywanie](images/build-69/pose-sick.png) |

## 68 · Co Gloria zapamiętuje

- Po piłce i linie ukończonych w ciągu 25 sekund Gloria zapamięta obie gry. Drugie ukończenie tej samej zabawy może podnieść licznik po 30 sekundach. Osobny limit nadal chroni przed powielaniem nagród.
- Po zakończeniu zabawy są trzy minuty spokoju. Prawdopodobieństwo powtórzenia tej samej propozycji rośnie potem płynnie do pełnej wartości po dziesięciu minutach. Po „Później” i braku odpowiedzi pozostaje pięciominutowa przerwa w zaproszeniach. Więź i zainteresowanie pozostają bez zmian.
- W wyborze gier i w „Dziś” liczą się ukończone zabawy. Nawet jeśli najczęściej się przytulacie, Gloria nadal może wskazać ulubioną grę. Ręczny wybór pozostaje dostępny podczas przerwy od zaproszeń.
- Po pocieszeniu zmęczona Gloria odpoczywa. Jeśli szuka kontaktu, wraca do Ciebie po głaski. W dzień pełen psot chętnie sięga po częściej wybieraną zabawkę. Przy remisie piłki i liny pamięta ostatni wybór.

## 69 · Mowa ciała

**Patrol przy oknie.** Gloria przekrzywia głowę i podąża za ruchem po drugiej stronie szyby. Wieczorem obserwuje w ciszy.

**Zabawki po swojemu.** Potrafi [wyciągnąć linę](images/build-69/lina.png), przenieść ją i odłożyć do kosza. Może też z własnej inicjatywy przynieść na dywan piłkę albo linę. Głaski i opieka przerywają zabawę. Samodzielne noszenie zabawek nie podnosi liczników wspólnych gier.

**Bieg przez sen.** Podczas snu od czasu do czasu poruszają się na przemian tylna i przednia łapka. Ruch kończy się bez pobudki. Po dziennej drzemce wypoczęta Gloria może się przeciągnąć. Pilna prośba o pomoc ma pierwszeństwo.

Te zachowania korzystają z osobowości i istniejących animacji pieska. Nie wymagają odpowiedzi i nie tworzą nowych zadań, punktów ani powiadomień.

## Jak odtworzyć testy

1. Uruchom polecenia z katalogu projektu. Zestawy tworzą osobne zapisy. Na czas testów interfejsu zostaw okno gry na pierwszym planie.
2. [Testy emocji](../tests/test_wellbeing.gd) porównują sen na ekranie i w tle. [Testy opieki](../tests/test_care_episode.gd) obejmują powroty, losowanie stanów, ciągłość dawki i awarie zapisu.
3. [Testy pamięci](../tests/test_shared_activities.gd) sprawdzają odstępy, nagrody i wybór aktywności. [Test ruchu](../tests/ui_body_language.gd) porównuje także piksele renderowane podczas drzemki i sprawdza przerwanie noszenia liny.

```sh
python3 tools/run_game_tests.py
python3 tools/run_game_tests.py --ui
sh tools/test_ios_widget.sh
sh tools/test_ios_reminders.sh
```
