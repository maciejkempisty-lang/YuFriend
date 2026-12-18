# Frisbee z Glorią

[Wersja 96](wdrozenie-96.md). Uruchom przez **Podwórko → Pobaw się → Frisbee**. Zrzuty przedstawiają scenę gry w Godocie na Macu z osobnym zapisem testowym.

<p>
  <img src="images/frisbee/aim-320.png" width="196" alt="Podgląd mocnego rzutu w górę z polem chwytu i wiatrem">
  <img src="images/frisbee/jump-390.png" width="212" alt="Złota obręcz i znacznik skoku na gwiazdce">
  <img src="images/frisbee/catch-390.png" width="212" alt="Gloria w powietrzu z dyskiem w pyszczku">
</p>

## Jak zagrać

1. Zacznij na boisku. Długość przeciągnięcia ustala moc. Ruch w górę daje wyższy, dłuższy lot, ruch w dół daje niższy i szybszy. Kropki pokazują tor po uwzględnieniu wiatru, a obręcz wskazuje miejsce idealnego chwytu. Pierwszy rzut ma słabszy wiatr.
2. Puść palec, również poza krawędzią okna gry. Dysk poleci po ostatnim pokazanym torze. Żeby zrezygnować, cofnij palec do punktu startowego przed puszczeniem. Przycisk **Rzuć prosto** pozwala rozpocząć lot bez przeciągania.
3. Obserwuj dolny pasek. Gdy kółko dotrze do gwiazdki, stuknij w boisko lub **Skacz!**. Gloria potrzebuje 0,3 s na wyskok, więc sygnał pojawia się przed dotarciem dysku do obręczy. Za idealny chwyt dostajesz 2 punkty, za bliski 1. Pięć rzutów daje maksymalnie 10 punktów.
4. Po serii wybierz **Ćwicz rzut**. Wróci ostatnie pudło, a po bezbłędnej serii ostatni rzut. Wysokość lotu, moc i wiatr zostają te same. Pomarańczowa kreska pokazuje poprzednie stuknięcie, o ile gracz wykonał skok. Trening nie aktualizuje rekordu ani nagród.

<p>
  <img src="images/frisbee/score-390.png" width="212" alt="Wynik serii pięciu rzutów i przycisk ćwiczenia">
  <img src="images/frisbee/practice-320.png" width="196" alt="Powtórka ze znacznikiem za wczesnego skoku">
  <img src="images/frisbee/night-320.png" width="196" alt="Nocna paleta boiska w teście renderowania">
</p>

## Dlaczego rzut wcześniej przepadał

Okno gry przekazywało zdarzenie końca dotyku. Wspólna reguła minigier odrzucała pozycje spoza prostokąta planszy. Teraz [logika frisbee](../scripts/systems/skill_play_system.gd) śledzi gest rozpoczęty na boisku aż do puszczenia. Ogranicza moc rzutu, a palec może swobodnie przekroczyć ramkę. Krótkie stuknięcie w fazie celowania, anulowanie przez system, zmiana rozmiaru planszy i utrata skupienia nie powodują rzutu. Pozostałe minigry zachowują własne granice dotyku.

Druga przyczyna dotyczyła przycisków. [Interfejs](../scripts/ui/main.gd) na moment ukrywał przycisk podczas odświeżania stanu co 0,15 s. Gdy palec wciąż go dotykał, przycisk tracił naciśnięcie. Test aktualizuje ekran między początkiem i końcem dotyku dla przycisków **Rzuć prosto**, **Skacz!**, **Ćwicz rzut** i **Powtórz rzut**.

[Boisko](../scripts/ui/frisbee_field.gd) i lot korzystają z tego samego wzoru toru oraz tych samych progów trafienia. Przy wyskoku położenie dysku uwzględnia punkt chwytu aktualnej klatki Glorii. Dźwięki rzutu i radości pochodzą z biblioteki YuFriend. Historia pięciu rzutów i parametry powtórki istnieją w pamięci bieżącej rozgrywki. Format zapisu v19 i progi gwiazdek pozostają bez zmian.

## Sprawdzenie

W Godocie 4.7.2 przeszło 579 kontroli mechaniki i 183 kontrole interfejsu poświęcone frisbee. Dodatkowa seria w czasie rzeczywistym dała spodziewane 6/10 punktów za dwa idealne chwyty, dwa zwykłe i jedno pudło. W symulacji 1000 rzutów ze zmiennym czasem między klatkami 774 gesty kończyły się poza planszą. Wszystkie prawidłowe rzuty rozpoczęły lot.

- [Testy mechaniki](../tests/test_frisbee.gd) obejmują krótkie gesty, odwrócenie ruchu, brak zdarzenia pośredniego, skrajne wiatry, powtórkę, trafienia i pudła przy 15, 30, 60 i 120 klatkach na sekundę.
- [Testy interfejsu](../tests/ui_frisbee.gd) wysyłają zdarzenia dotyku do głównego okna gry. Obejmują cztery krawędzie, puszczenie nad **Zakończ**, przerwanie gestu, drugi palec, mysz, sygnały dźwiękowe i pełne serie na ekranach 320 × 640, 390 × 844 i 430 × 932. Nagranie z gry i te testy wykorzystują syntetyczne dane.
- Na [iPhonie 15 Pro Max](test-ios.md) przeszły testy frisbee z symulowanym dotykiem, w tym puszczenie poza planszą, skok, wynik i ćwiczenie rzutu. Ocena komfortu gestu tuż przy dolnej krawędzi i głośności wymaga gry ręcznej. Jeśli iOS przejmie gest i zgłosi anulowanie, gra pozostaje w fazie celowania.

## Inspiracje

Możliwość sterowania przez dotknięcie boiska nawiązuje do [zaleceń Apple dla gier dotykowych](https://developer.apple.com/design/human-interface-guidelines/game-controls). Pomysł wyraźnego celu na trasie psa pochodzi z opisu [Frisbee Dog w instrukcji Wii Sports Resort](https://www.gamesdatabase.org/Media/SYSTEM/Nintendo_Wii/Manual/formated/Wii_Sports_Resort_-_2009_-_Nintendo.pdf#page=14). W YuFriend gracz sam wybiera moment skoku i może odtworzyć swój poprzedni rzut.
