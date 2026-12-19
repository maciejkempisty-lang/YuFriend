# Turlaj się i Ukłon

YuFriend 0.1.0 (108) · zapis v19

Na dywanie w **Treningu** czeka teraz pięć komend. Dwie kolejne to **Turlaj się** i **Ukłon**. Przy pierwszej nauce obu sztuczek Gloria musi już umieć **Leżeć** na 100%. Rozpoczęte wcześniej lekcje pozostają dostępne. Karta zablokowanej komendy prowadzi do brakującego ćwiczenia.

<p>
  <img src="images/build-108/trening.png" width="230" alt="Pięć ćwiczeń w Treningu">
  <img src="images/build-108/turlanie.png" width="230" alt="Gloria pokazuje brzuch, gdy gracz prowadzi gwiazdkę">
  <img src="images/build-108/slalom.png" width="230" alt="Slalom i rekordy trzech tras">
</p>

## Turlaj się

Złap dużą gwiazdkę i prowadź ją do strzałki. Gloria turla się razem z ruchem palca. Gdy zobaczysz zielony znak, możesz puścić palec, nawet poza dywanem. Na pierwszej trasie wystarczy prawie prosty ruch. **Fala** biegnie w drugą stronę, a **Slalom** wymaga dokładniejszego prowadzenia.

Każda mała gwiazdka na trasie daje jeden punkt. Możesz po nią zawrócić bez odrywania palca. Samo dotarcie do końca wystarczy do zaliczenia ćwiczenia. Krótki, przerwany gest nic Glorii nie kosztuje.

## Ukłon

Dotknij kwiatka, gdy motylek znajdzie się w jego kręgu. Zielona obwódka sygnalizuje dobry moment, a złote iskierki wokół środka oznaczają trzy gwiazdki. Gloria kłania się, a motylek przysiada jej na nosie. Jeśli się spóźnisz, za chwilę wróci.

Na **Polanie** motylek leci spokojnym łukiem. Przy **Ósemce** zmienia stronę, a przy **Bryzie** nadlatuje szybciej. Liczy się chwila dotknięcia, więc można spokojnie podnieść palec. Pierwsze dwa przeloty sygnalizuje też dźwięk i delikatna wibracja przy włączonych efektach.

<p>
  <img src="images/build-108/kwiatek.png" width="230" alt="Motylek nad środkiem kwiatka">
  <img src="images/build-108/uklon.png" width="230" alt="Motylek przysiada na nosie Glorii">
  <img src="images/build-108/bis.png" width="230" alt="Finał bisu z Bobikiem i motylkami">
</p>

Widoki pochodzą z Godota na Macu i przedstawiają przykładowy profil.

## Po osiągnięciu 100%

- Trzy karty każdego ćwiczenia pamiętają najlepsze wyniki. Możesz ponownie wybrać dowolną kartę albo po udanym ruchu od razu przejść do następnej.
- **Bis dnia ×3** to trzy warianty jednej komendy wykonywane po kolei. Można zebrać łącznie dziewięć gwiazdek. Kolejność zmienia się każdego dnia. Wynik dnia zapisuje się po całej serii. Przerwa niczego nie odbiera.
- **Zobacz jak** demonstruje ruch. W zwykłym ćwiczeniu można też użyć **Z pomocą**. Pomoc zalicza ćwiczenie bez gwiazdek. W bisie przycisk **Wróć do ćwiczeń** prowadzi do zwykłego trybu.
- W scence **Gwiazda salonu** po obrocie wykonaj turlanie i ukłon. Domowe skróty, odtwarzanie scenki i powitanie nadal działają automatycznie. Po domowej sztuczce przycisk **Ćwicz palcem** otwiera trening.

## Postępy i weryfikacja

Nauka dodaje maksymalnie 8 punktów procentowych za udany ruch. Po pełnym opanowaniu sztuczki powtórka przywraca do 25 punktów formy bez zmęczenia i bez zwiększania liczby prób. Cały bis przywraca formę tylko raz. Nadal można pogłaskać Glorię albo wybrać inną nagrodę zgodnie z [zasadami treningu](wdrozenie-107.md). Bobik kibicuje obu sztuczkom.

Umiejętności pozostają w zapisie v19. Osobne wyniki ćwiczeń, ostatnio zaproponowany wariant i rekordy dnia korzystają z sekcji `tricks` w pliku `pet.json.games.cfg` danego profilu. Zapis wyniku następuje po zapisaniu postępów. Gra pomija uszkodzony plik ustawień i informuje o braku zapisu wyniku.

[Test logiki](../tests/test_trick_challenges.gd) obejmuje wszystkie trasy, okna trafienia, wyniki, sześć kolejności bisu i rozdzielenie profili. [Test dotykowy](../tests/ui_trick_challenges.gd) przechodzi przez obie lekcje, bis, scenkę, przerwanie gestu i ponowne wczytanie stanu. [Źródło spritów](../tools/draw_trick_props.gd) odtwarza gwiazdkę, kwiatek i trzy klatki motylka.
