# Gloria, pokaż!

YuFriend 0.1.0 (107) · pakiety 105–107 · zapis v19

W domu dotknij **Sztuczki** i wybierz **Podaj łapę**. Jeśli Gloria już umie ten ruch, sama wyciągnie łapkę. Dotknij jej głowy albo wybierz **Głaski**. Do ćwiczenia tego samego ruchu palcem służy **Trening**.

<p>
  <img src="images/build-107/home.png" width="230" alt="Trzy domowe skróty z propozycją na dziś">
  <img src="images/build-107/contact.png" width="230" alt="Gloria opiera łapkę na dłoni">
  <img src="images/build-107/release.png" width="230" alt="Po przejściu Bobika można puścić palec">
</p>

Widoki z Godota na Macu wykorzystują przykładowy profil.

## 105 · Jedna lekcja na dywanie

W Treningu najpierw zobaczysz propozycję dokończenia rozpoczętej nauki. Możesz wybrać inną kartę albo otworzyć **Wszystkie**. Jeżeli brakuje wcześniejszej komendy, karta prowadzi do odpowiedniej lekcji. Siad z klikerem i Akademia są nadal dostępne.

| Sztuczka | Twój gest | Na co zwrócić uwagę |
| --- | --- | --- |
| Podaj łapę | Przytrzymaj palec na rysunku dłoni przez około 0,65 s. | Gloria sama oprze łapkę na dłoni. |
| Kręć się | Obrysuj pieska palcem w dowolną stronę. | Wystarczy niepełne koło. Dłuższy ruch pozwala zrobić podwójny obrót. |
| Zostań | Przytrzymaj otwartą dłoń, aż Bobik minie Glorię. | Królik może się zatrzymać lub zawrócić. Po zielonym sygnale puść palec w dowolnej chwili. |

**Zobacz jak** demonstruje ruch białym punktem. **Z pomocą** pozwala przejść krok jednym przyciskiem. W miarę nauki ślad staje się subtelniejszy. Przedwczesne puszczenie dłoni ani pokaz nie męczą Glorii.

Udany gest podczas nauki dodaje do 8 punktów procentowych, najwyżej do 100%. Gra zapisuje zwiększenie umiejętności, jedną próbę, zużycie 2 punktów energii i wzrost zmęczenia o 12. Możesz od razu wyjść. Wybór nagrody jest opcjonalny. Przerwanie nieukończonego ruchu wstrzymuje naukę do następnej próby.

## 106 · Domowe sztuczki

**Dom → Sztuczki → Wszystkie** pokazuje dziewięć podstawowych komend. Serce przenosi wybraną na początek trzech skrótów. Przy przeglądaniu pokoju najpierw wróć przyciskiem **Do pieska**. Na ciasnym ekranie skrót może zmieścić się obok dymka jako sama gwiazdka.

Znany ruch działa od razu od 100% opanowania. Każde wykonanie przywraca do 25 punktów formy. Nie zwiększa licznika prób. Gdy Gloria potrzebuje opieki, panel podpowiada, co zrobić najpierw. Piesek może też sam zaproponować łapkę lub spotkanie z Bobikiem.

Po ruchu wybierz głaski, ciastko, pochwałę lub zabawę. Gloria reaguje na każdą nagrodę. Gra przyznaje korzyści dla potrzeb i więzi najwyżej raz na 30 sekund, wspólnie z innymi zabawami. Po wybraniu zabawy możesz przejść do gier domowych. Nagroda nie ma odliczania.

## 107 · Scenki i powitanie

Wybierz **Dom → Sztuczki → Scenki** lub **Trening → Pokaz**. Każda scenka wymaga pełnego opanowania jej ruchów. Wybór niedostępnej scenki podpowiada, co poćwiczyć. Przycisk **Własny układ** otwiera dotychczasowy edytor z zapamiętaną sekwencją.

| Scenka | Ruchy | Finał |
| --- | --- | --- |
| Na powitanie | Obrót, łapka | Łapka na przywitanie |
| Przodem, Bobiku! | Zostań, obrót | Obrót po przejściu królika |
| Mały występ | Zostań, obrót, łapka | Ukłon i podskok Bobika |
| Dobranoc | Leżeć, zostań | Bobik układa się obok Glorii |
| Gwiazda salonu | Obrót, turlanie, ukłon | Muzyczny finał |
| Rodzinne zdjęcie | Siad, zostań, łapka | Opcjonalne zdjęcie w Albumie |

<p>
  <img src="images/build-107/scenes.png" width="230" alt="Lista scenek z dostępem do edytora">
  <img src="images/build-107/dobranoc.png" width="230" alt="Bobik zasypia przy Glorii w wieczornym pokoju">
  <img src="images/build-107/rodzinne.png" width="230" alt="Przykładowe zdjęcie Glorii z Bobikiem z Albumu">
</p>

Pomyłka powtarza tylko bieżący ruch. Dopiero ukończenie całości odświeża formę komend. **Dziś** może zaproponować dostępną scenkę, wieczorem także **Dobranoc**. Każdą propozycję można pominąć.

Po finale wybierz **Ustaw na powitanie**. Przycisk **Obejrzyj** pokazuje, jak będzie wyglądał powrót. Przy starcie lub po co najmniej minucie w tle gra może odtworzyć powitanie raz. Pierwszeństwo mają sen, sprawy po pobudce, potrzeba bliskości i bieżąca opieka. **Pomiń** zamyka powitanie. **Scenki → Wyłącz powitanie** wyłącza je na stałe. Oglądanie i automatyczne powitania nie zmieniają postępów ani nagród.

## Dane i testy

Umiejętności pozostają w zapisie v19. Trzy skróty i powitanie trafiają do sekcji `tricks` istniejącego pliku `pet.json.games.cfg` przypisanego do profilu. Zapis zachowuje rekordy gier i ulubiony pokaz. Zdjęcie trafia do Albumu dopiero po ręcznym wyborze. Pełny Album zachowuje wszystkie dotychczasowe zdjęcia.

[Test logiki](../tests/test_trick_studio.gd) obejmuje wszystkie dziewięć komend i sześć scenek, zachowanie starego układu, osobne profile, błędne dane i ograniczenie nagród. [Test dotykowy](../tests/ui_trick_studio.gd) korzysta z osobnego zapisu. Sprawdza gesty, odczyt po wyjściu bez nagrody, oba kierunki obrotu, odtwarzanie powitania i zdjęcie. [Procedura na iPhonie](test-ios.md) opisuje osobną kontrolę danych podczas aktualizacji.
