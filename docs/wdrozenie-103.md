# Łapka, tup, nuta

YuFriend 0.1.0 (103) · zapis v19

W domu otwórz **Pobaw się → Bobik → Łapka, tup, nuta**. Gloria podnosi łapkę przy dźwięku koralowego bębenka. Bobik podskakuje przy niższym brzmieniu miętowego. Gdy zobaczysz „Twoja kolej”, stuknij bezpośrednio w bębenki. Liczy się chwila dotknięcia.

<p>
  <img src="images/build-103/lapka.png" width="238" alt="Gloria podaje łapkę, a lewy bębenek rozbłyska">
  <img src="images/build-103/tup.png" width="238" alt="Bobik w podskoku nad bębenkiem z uszami">
</p>

## Jak złapać rytm

1. **Dwa uderzenia.** Powtórz kolejność pokazaną na tablicy. Strzałka podpowiada, który bębenek wybrać. Jeśli macie już swoją melodię, usłyszysz jej pierwsze dwie nuty.
2. **Trzy uderzenia.** Po pokazie znaki znikają. Możesz jeszcze raz posłuchać całego fragmentu albo poprosić o podpowiedź do następnej nuty.
3. **Cztery uderzenia.** Dwa szybkie stuknięcia, chwila przerwy i druga para. Obserwuj gwiazdkę przeskakującą między znakami. W następnej partii druga i trzecia runda mają nowe układy.

Możesz zacząć w dowolnej chwili. Każda runda ukończona w tempie pokazu daje jedną gwiazdkę. Liczą się odstępy między uderzeniami. Sama poprawna kolejność wystarczy do przejścia dalej. Po pomyłce zwierzaki powtórzą fragment wolniej, a przy kolejnej pomogą w miejscu, w którym się zatrzymasz.

## Wasza melodia

Ułóż od dwóch do czterech nut. **Cofnij nutę** działa też po czwartym uderzeniu. Wybierz **Zagraj**, żeby usłyszeć całą melodię z akordami. Po koncercie możesz poprosić o **Bis!** albo wybrać **Duet**. W Duecie zdecyduj, kto zacznie. Gracie na zmianę po jednej nucie, nawet gdy ten sam bębenek odzywa się kilka razy z rzędu. Przy rewanżu można zamienić role.

<p>
  <img src="images/build-103/melodia.png" width="238" alt="Cztery nuty, przyciski cofnięcia i odegrania melodii">
  <img src="images/build-103/final.png" width="238" alt="Wspólny finał, wynik za tempo i wybór Duetu">
</p>

## Zapis i sprawdzenie

Dopiero zakończony koncert w trybie klasycznym zapisuje melodię w dotychczasowym polu `social.bobik.rhythm`. Bobik może wrócić do niej w pokoju. Bis odtwarza utwór bez ponownego naliczania wyniku. Duet korzysta z melodii bez jej zmiany. Rekord tempa trafia do osobnego pliku wyników. Gra nie zmienia potrzeb, więzi ani umiejętności Glorii.

Pięć krótkich brzmień powstaje lokalnie w [generatorze dźwięków](../tools/make_duo_sounds.py). Przy wyłączonych efektach dźwiękowych pomagają różne znaki na bębenkach, animacje postaci i gwiazdka. Muzyka pokoju wraca po zamknięciu zabawy zgodnie z ustawieniami.

[Test zasad](../tests/test_music_duo.gd) obejmuje wszystkie 28 melodii i obie kolejności w Duecie. [Test ekranu](../tests/ui_music_duo.gd) przechodzi przez menu, trzy rundy, edycję, bis, zamianę ról i odczyt zapisu. Pakiet danych z wersji 103 na iOS przeszedł na Macu 529 kontroli zasad i 103 kontrole interfejsu. Zrzuty pochodzą z Godota na Macu z osobnego profilu testowego.

## Test na iPhonie

Na iPhonie 15 Pro Max automat przeszedł 109 kontroli na osobnym profilu. Zdobył trzy gwiazdki za tempo. Zapisał melodię łapka–tup–tup–łapka, odtworzył ją na bis i przeszedł Duet w obu rolach. Gra uruchomiła wszystkie pięć brzmień. [Raport z instalacji](test-ios.md) opisuje weryfikację zapisu.

<p>
  <img src="images/build-103/bobik-iphone.png" width="238" alt="Druga nuta Bobika na iPhonie">
  <img src="images/build-103/final-iphone.png" width="238" alt="Trzy gwiazdki za tempo i zapisany rekord na iPhonie">
</p>
