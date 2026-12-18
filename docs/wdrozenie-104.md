# Razem na kocyk!

YuFriend 0.1.0 (104) · zapis v19

Gdy Gloria jest w domu i ma ochotę na zabawę, wybierz **Pobaw się → Bobik → Razem na kocyk!**. Przesuń palcem po planszy lub stuknij strzałkę. Gloria i Bobik ruszą w tym samym kierunku. Doprowadź Glorię na łapkę, a Bobika na uszka. Na pierwszej planszy wystarczą dwa ruchy w górę.

<p>
  <img src="images/build-104/pierwszy-krok.png" width="238" alt="Gloria i Bobik dwa kroki od kocyka">
  <img src="images/build-104/dobranoc.png" width="238" alt="Ostatnia plansza ze stolikami, guzikami, bramką i poduszkami">
  <img src="images/build-104/drzemka.png" width="238" alt="Wspólna drzemka po najkrótszej drodze">
</p>

## Jak ich zgrać

| Plansze | Co odkryjesz |
| --- | --- |
| 1–5 | Przy brzegu jedno z nich może zaczekać. Bobik przeskoczy jedną poduszkę, jeśli ma wolne miejsce do lądowania. Gloria przed nią przystanie. |
| 6–10 | Bobik znika pod jednym stolikiem i wychodzi pod drugim. Gloria zatrzymuje się przed stolikiem. |
| 11–15 | Gloria pcha złotą poduszkę nosem o jedno pole, jeśli ma dokąd. Pola kocyka, guziki i przejścia muszą zostać wolne. Bobik może poduszkę przeskoczyć. |
| 16–20 | Ustaw jednocześnie Glorię na guziku z łapką, a Bobika na guziku z uszami. Po kliknięciu bramka pozostanie otwarta. |
| 21–25 | Połącz po dwie poznane zasady. Czasem trzeba zejść z kocyka, by wrócić na niego razem. |
| 26–30 | Wykorzystaj wszystkie sztuczki. Najkrótsza droga na ostatniej planszy ma 16 ruchów. |

Jeżeli oboje zostaną w miejscu, licznik się nie zmieni. Możesz cofać ruchy bez limitu, także po wygranej. Cofnięcie ruchu otwierającego bramkę przywraca również jej poprzedni stan. **Od nowa** przywraca układ początkowy. **Podpowiedź** zaznacza jedną strzałkę na najkrótszej drodze z bieżącego ustawienia.

## Jeszcze jedna próba

Każdą planszę można skończyć we własnym tempie. Liczba obok gwiazdki wskazuje najmniejszą możliwą liczbę ruchów. Taki wynik daje złotą gwiazdkę. Po ukończeniu planszy Gloria i Bobik zasypiają razem pod serduszkiem.

**Plansze** otwiera wszystkie 30 zagadek i pokazuje ukończone poziomy, gwiazdki i dzisiejszy rekord. **Wróć** zamyka wybór bez utraty ruchów. Przy ponownym wejściu do gry otwiera się pierwsza nieukończona plansza. W zakładce **Warianty** jest też skrót do **Zagadki dnia**. Zmienia się zgodnie z lokalną datą. Cykl obejmuje 14 osobnych układów i ich odbicia w pionie, łącznie 28 dni. Ominięcie dnia niczego nie odbiera.

## Zapis i testy

Wyniki należą do bieżącego profilu. Sekcja [blanket_104] w pliku z rekordami gier przechowuje najmniejszą liczbę ruchów osobno dla każdej planszy i daty. Tylko ukończona zagadka może poprawić wynik. Bieżące ruchy istnieją w pamięci do zamknięcia zabawy. Potrzeby, trening, więź i historia innych zabaw pozostają niezależne od wyników układanki.

Test [logiki](../tests/test_blanket.gd) sprawdza najmniejszą liczbę ruchów i drogę do celu ze wszystkich 53 919 osiągalnych ustawień. Test [dotykowy](../tests/ui_blanket.gd) otwiera grę z menu, sprawdza gesty, przechodzi 30 plansz i zagadkę dnia, ponownie odczytuje wyniki oraz wywołuje przejście aplikacji do tła.
