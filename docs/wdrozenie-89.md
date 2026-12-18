# Bobik i pięć zabaw na podwórku

YuFriend 0.1.0 (89) · 18 grudnia 2026 · zapis v19

## Gdzie szukać Bobika

W pokoju spójrz na pleciony tunel przy prawym brzegu dywanu. Zostaw Glorię na chwilę przy piłce. Kiedy oboje mają ochotę na zabawę, Bobik podchodzi i trąca piłeczkę noskiem. Przetocz ją delikatnie w jego stronę, kiedy czeka po prawej. Wspólne podania wpływają na to, jak Gloria czeka na kolejne zaproszenie.

| W domu | Na podwórku |
| --- | --- |
| [![Bobik z Glorią przy piłce](images/build-89/bobik.png)](images/build-89/bobik-iphone.png) | [![Wybór pięciu zabaw](images/build-89/menu.png)](images/build-89/menu-iphone.png) |

Kliknij obrazek, żeby zobaczyć zrzut z iPhone’a. Wszystkie ilustracje z rozgrywki w tej instrukcji pochodzą z osobnego zapisu testowego.

- Dotknij Bobika albo zagraj na gitarze, gdy oboje odpoczywają na dywanie. Obserwuj ruch uszu i podskok. Po udanym „Zostań” królik może podejść powąchać łapkę Glorii.
- Kiedy Gloria tęskni lub śpi, poszukaj go przy legowisku po lewej. Na podwórku ma miejsce przy ogródku. Podczas wizyt, kąpieli i szybkich zabaw ustępuje miejsca innym.
- Bobik sam dba o siebie. Można pominąć każde spotkanie. Nie ma własnego paska potrzeb, powiadomień, nagród ani zaległości. Opieka nad Glorią ma pierwszeństwo.

![Bobik od czuwania i węszenia po podskok i drzemkę](images/build-89/bobik-sprity.png)

[Arkusz do gry](../assets/sprites/bobik/bobik.png) zawiera 12 klatek po 44 × 44 piksele. [Źródło grafiki](../tools/draw_bobik.gd) pozwala edytować kolory, sylwetkę i pozy. [Zachowanie królika](../scripts/ui/bobik.gd) dobiera klatki do sytuacji. Zobacz też [pierwotną koncepcję](bobik.md).

## Podwórko → Pobaw się

Pięć pozycji ma stałą kolejność. Możesz wybrać grę samodzielnie lub skorzystać z podpowiedzi Glorii. W grach ze znajomymi wybierz psa albo parę. Wciąż można rzucić piłkę bezpośrednio na trawę, odwiedzić znajomych, trenować, skorzystać z ogródka i wrócić do [pięciu gier w domu](wdrozenie-86.md). Starsze zabawy są ukryte. Zostają ich wyniki, zdjęcia i historia.

| 87 · Frisbee | 87 · Tor na czas |
| --- | --- |
| ![Przewidywany lot dysku](images/build-89/arc.png) | ![Prowadzenie przez slalom](images/build-89/slalom.png) |
| Przeciągnij dysk, sprawdź łuk lotu z uwzględnieniem wiatru i puść. Obserwuj cień i daj Glorii sygnał do skoku. Po pudle porównaj momenty wyskoku. Możesz poćwiczyć ten sam rzut przy takim samym wietrze. | Prowadź palec w slalomie, stuknij przy płotku, a na macie przytrzymaj i puść. Dostępne są też przyciski. Po biegu porównaj odcinki i przećwicz najsłabszy. Cień przybliża poprzedni najlepszy bieg na podstawie międzyczasów. Możesz go wyłączyć. Do startu potrzebujesz „Siad” na 100%. |

| 88 · Chowany z przyjaciółmi | 88 · Detektywi zapachów | 89 · Balonowa drużyna |
| --- | --- | --- |
| ![Kryjówki na podwórku](images/build-89/seek-start.png) | ![Znaki na tropie](images/build-89/detect-start.png) | ![Chwila podania](images/build-89/balloon-pass.png) |
| Wypatruj charakterystycznego ruchu znajomego. Stuknij w krzak. Puste miejsce nie zużywa próby. Po zamianie ról partner pamięta poprzednią kryjówkę Glorii do końca spotkania. | Porównuj znaki łapek na rozwidleniach. Po pomyłce Gloria wraca do pewnego śladu. Czasem Bobik nadstawia ucho. Każdy trop można rozpoznać po kształcie, także bez jego pomocy. W kolejnej rundzie zamieńcie przewodnika. | Patrz na cień opadającego balonu. Przy kontakcie przesuń palec w stronę odbiorcy albo wybierz imię. W spokojnym tempie balon poczeka. W szybkim liczy się najdłuższa wymiana. Po upadku zacznij kolejną serię. |

Figa dobiega do dalszych podań, Luna daje więcej czasu, Bruno podpowiada kierunek, a Mika nabiera odwagi po bliskich podaniach. Po rundzie możesz wybrać **Jeszcze raz** lub **Zmień ekipę**. Przed startem dostępna jest też zabawa **Bez punktów**.

## Zapis i testy

Format zapisu pozostaje w wersji 19. Opcjonalne wspomnienia w `social.bobik` dotyczą pierwszego podania, wspólnego miejsca i czekania. Nowy tor korzysta z osobnego rekordu `agility_87`. W wynikach balonu doszła długość serii `rally`. Ćwiczenie fragmentu toru i powtórzenie pojedynczego rzutu nie zmieniają rekordów.

- [Testy mechaniki](../tests/test_yard_five.gd) obejmują czterech partnerów, sześć par oraz symulacje w 30, 60 i 120 klatkach na sekundę.
- [Testy interfejsu](../tests/ui_yard_five.gd) korzystają ze zdarzeń dotykowych i osobnego pliku zapisu na ekranach 320 × 640, 390 × 844 i 430 × 932. Uruchom zestawy poleceniami `python3 tools/run_game_tests.py` i `python3 tools/run_game_tests.py --ui`. Wariant sprawdzający zmianę składu, zachowanie znajomości i ponowny start bez punktów uruchom na Macu poleceniem `/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --max-fps 60 --script res://tests/ui_yard_five.gd -- --change-team`.
- [Na fizycznym iPhonie](test-ios.md) przeszło 131 sprawdzeń pięciu gier i Bobika na odizolowanym zapisie. Po przejściu na zwykłą wersję 89 porównano właściwy zapis z kopią sprzed aktualizacji. Zdjęcia, osiągnięcia, więź, znajomości, sztuczki, ogród i wcześniejsze rekordy zostały zachowane.
- Do oceny, czy gracze samodzielnie odkrywają gesty i chcą zagrać drugi raz, pozostaje [próba z pięcioma osobami](plan-87-89.md).
