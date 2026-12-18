# YuFriend 96 · Bobik, frisbee i Tor na czas

18 grudnia 2026 · Godot 4.7.2 · zapis v19

## Tor na czas

Na podwórku wybierz **Pobaw się → Tor na czas**. Podczas odliczania zobaczysz, jak łapka przesuwa się po pasku. Po starcie **stuknij raz, gdy łapka znajdzie się na złotym polu**. Możesz dotknąć podwórka, paska albo dużego przycisku. Im bliżej środka trafisz, tym szybciej Gloria ruszy.

<p>
  <img src="images/build-96/ready-course-320.png" width="196" alt="Odliczanie z przykładem ruchu łapki na ekranie 320 na 640">
  <img src="images/build-96/go-course-390.png" width="212" alt="Łapka na złotym polu, sygnał Teraz i pierwszy slalom">
  <img src="images/build-96/agility-390.png" width="212" alt="Trzy gwiazdki, czasy etapów i wybór kolejnej zabawy">
</p>

1. **Slalom**. Pierwsze stuknięcie wysyła Glorię między pachołki. Poczekaj, aż sama przebiegnie ten odcinek.
2. **Skok**. Łapka wraca na początek paska. Daj sygnał na złotym polu, żeby Gloria przeskoczyła płotek.
3. **Meta**. Ostatnim stuknięciem zatrzymujesz Glorię na macie. U góry widać, które etapy są już za Wami.

Złote pole daje 0,35 s z każdej strony środka. Trafienie z dokładnością do 0,13 s oznacza „Idealnie!”. Wcześniejsze i późniejsze dotknięcia w tej samej odległości od środka dają ten sam czas. Pudło oznacza 1,5 s postoju, po którym Gloria biegnie dalej. Jeśli poczekasz przez cały bieg, zobaczysz pokaz trasy bez wyniku i nagrody.

**Kolejny bieg**. Na mecie porównaj trzy czasy. Wybierz **Poćwicz**, żeby powtórzyć etap, na którym najtrudniej było trafić w środek. Ćwiczenie nie zużywa energii, nie daje nagród i nie zmienia rekordu. **Jeszcze raz** rozpoczyna pełny bieg. **Dłuższy slalom** ma własny rekord.

Gdy w krótkim biegu jest już zapisany przebieg rekordu, jego półprzezroczysty cień pokazuje przybliżoną pozycję Glorii, a fioletowe kółko wskazuje wcześniejsze stuknięcie. Dotknij stopera, żeby ukryć lub przywrócić porównanie. Dawne wyniki pozostają w grze.

## Bobik w wariancie B

![Gloria i Bobik przy piłce w pokoju](images/build-96/bobik-i-gloria.png)

[Wszystkie 36 klatek](images/build-96/bobik-b.png) ma tę samą siatkę 25 × 25 pikseli i paletę. Mały królik porusza nosem i uszami, myje pyszczek, skacze, niesie liść i zasypia obok Glorii. Podczas snu oddycha i czasem drga mu ucho. Łapki pozostają przy ziemi. Nadal sam o siebie dba.

[Źródło klatek](../tools/draw_bobik.gd) pozwala odtworzyć arkusz. [Test grafiki](../tests/test_bobik.gd) sprawdza m.in. zgodność pozy spoczynkowej i snu z wybranymi wzorami, unikalność klatek i położenie łapek.

## Frisbee

Zacznij gest na boisku, przeciągnij palec i puść go nawet za ramką. Przy starcie liczy się ostatni widoczny tor lotu. Stuknij, gdy znacznik dotrze do gwiazdki. Po pięciu rzutach możesz powtórzyć nieudany chwyt przy takim samym wietrze. [Opis sterowania, trening i zrzuty](frisbee.md).

## Sprawdzenie

Zrzuty powyżej pochodzą z Godota na Macu na osobnym zapisie testowym. W [teście zasad toru](../tests/test_timed_course.gd) przeszło 58 kontroli. [Test pięciu gier podwórkowych](../tests/ui_yard_five.gd) sprawdza także sterowanie, wynik, powtórkę i ćwiczenie. [Test na iPhonie](test-ios.md) opisuje weryfikację obu instalacji, osobnego zapisu testowego i zwykłego uruchomienia gry.
