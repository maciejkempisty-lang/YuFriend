# Chwila bliskości i królicze zwyczaje

YuFriend 0.1.0 (109) · zapis v19

## Kiedy Gloria odmawia jedzenia

Przy smutku Gloria szuka kontaktu, siada i co jakiś czas wzdycha. Gdy zaprosisz ją do zabawy albo zaproponujesz posiłek, powie, czego potrzebuje. W domu dotknij serduszka **Pociesz** lub ikonki samopoczucia u góry ekranu.

<p>
  <img src="images/build-109/apetyt.png" width="230" alt="Gloria odmawia posiłku i prosi o towarzystwo">
  <img src="images/build-109/pociesz.png" width="230" alt="Trzy sposoby pocieszenia Glorii">
  <img src="images/build-109/noski.png" width="230" alt="Gloria schyla się, żeby dotknąć noskiem Bobika">
</p>

- **Posiedź ze mną**. Po siedmiu sekundach Gloria podaje łapkę. Jest spokojniejsza i znów ma apetyt. Po następnych siedmiu sekundach może wrócić do zabawy, jeśli ma dość sił i nie potrzebuje pilnej opieki. Możesz też zacząć bezpośrednio z dymka nad pokojem.
- **Przytul i pogłaszcz**. Pogłaszcz Glorię w jej ulubionym miejscu. Ukończenie przytulania pomaga jej wyjść ze smutku.
- **Noski z Bobikiem**. Poczekaj, aż królik przyniesie koniczynkę. Dotknij obrazka albo przycisku **Noski!**. Kiedy zetkną się noskami, pogłaszcz oboje na obrazku. Możesz też użyć przycisku **Pogłaszcz oboje**. Na koniec Gloria merda ogonkiem, a Bobik podskakuje. Każdy krok może poczekać.

Przy sytości **25% lub mniej** Gloria zje posiłek także podczas smutku. Po drodze do miski gra sprawdza to ponownie. Zwykła tęsknota sama w sobie nie odbiera apetytu. Przy słabszym nastroju lub tęsknocie można też przytulić Glorię albo zaprosić Bobika, zanim pojawi się smutek.

Noski łagodzą samotność i dają chwilę spokoju. Nie zwiększają sytości, nie resetują czasu od ostatniej opieki fizycznej i nie dają dodatkowych punktów więzi. Dopiero ostatni gest zapisuje poprawę. Zamknięcie okna, pojawienie się pilnej potrzeby lub przerwanie gry wcześniej pozostawia tę chwilę do powtórzenia.

## Kiedy potrzebna jest pomoc

Smutek, osłabienie i choroba występowały już w grze. Teraz po dotknięciu wskaźnika samopoczucia w domu można też wykonać zalecany krok. Jeśli Gloria śpi, zaczekaj na pobudkę. Dymek nad pokojem nadal prowadzi przez kolejne czynności.

| Samopoczucie | Co pomaga |
| --- | --- |
| Smutna | Kontakt, spokojne siedzenie, przytulenie albo noski |
| Osłabiona | Woda, kocyk, następnie 10 sekund wspólnego odpoczynku |
| Chora | Jedna dawka przez **Podaj lek**. Potem minuta odpoczynku lub 10 sekund przy opiekunie przez **Zostań przy mnie** |

Nieleczona choroba w grze trwa do podania leku. Po dawce przycisk zmienia się i nie można jej powtórzyć. Poza pierwszeństwem leku gra uwzględnia pilny głód, zmęczenie i higienę.

Do progów dłuższej nieobecności liczą się godziny **czuwania** Glorii. Trzy godziny samotności wywołują smutek. Po sześciu godzinach bez opieki i sytości lub czystości do 35% może wystąpić osłabienie. Po dwunastu godzinach bez opieki do choroby prowadzi jednoczesny spadek sytości do 25% i czystości do 30%. Niezależnie od tego podczas pobudek bywają losowe gorsze chwile. Aby sprawdzić te sytuacje od razu, otwórz **Ustawienia → Próba opieki na kopii** i rozwiń scenariusze.

## Bobik ma swoje zajęcia

<p>
  <img src="images/build-109/sianko.png" width="230" alt="Bobik w kąciku między legowiskiem i miskami">
  <img src="images/build-109/lap.png" width="230" alt="Bobik w podskoku w trakcie okrążenia">
  <img src="images/build-109/choroba.png" width="230" alt="Dostęp do leku z okna samopoczucia">
</p>

- **Sianko** znajdziesz po lewej stronie pokoju, między legowiskiem a miskami. Gdy oboje mają wolną chwilę, dotknij koszyka. Bobik potrafi też zajrzeć tam sam. Wciąga po źdźble i czyści pyszczek. Koszyka nie trzeba uzupełniać.
- **Obrót** i **sześć podskoków po okręgu** mają różne tempo. Bobik wybiera stronę z wolną przestrzenią. Gloria może odpowiedzieć przechyleniem głowy lub machnięciem ogona.
- **Wspólny spacer** może zacząć się w domu lub na podwórku. Na początku zwykłego, odpowiednio długiego przejścia Bobik ma 52% szans na dołączenie. Po chwili rusza za Glorią i zatrzymuje się obok niej. Powrót kamerą do Glorii ma pierwszeństwo przed zaproszeniem do podawania piłki.
- **Spokojne towarzystwo** ma pierwszeństwo przy tęsknocie, gorszym samopoczuciu i drzemce. Bobik jest samodzielny. Jego nowe zajęcia nie wymagają opieki, nie naliczają zaległości i nie dodają zadań do planu dnia.

## Sprawdzenie zmian

Zrzuty pochodzą z Godota na Macu na testowym profilu. Zapis pozostaje w formacie v19. Nowe klatki w osobnym arkuszu zachowują siatkę 25 × 25 i paletę Bobika B. Źródła grafiki są w [generatorze Bobika](../tools/draw_bobik_daily.gd).

- [Test mechanik](../tests/test_bobik_comfort.gd) obejmuje 30, 60 i 120 klatek na sekundę, powrót kamery, zachowanie przy misce, pierwszeństwo potrzeb, nieudany zapis i ponowne wczytanie.
- [Test dotykowy](../tests/ui_bobik_comfort.gd) sprawdza kącik, animacje, trzy drogi pocieszania i lek w układach 320 × 640, 390 × 844 i 430 × 932.
