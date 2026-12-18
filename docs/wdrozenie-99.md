# Hop w liście!

YuFriend 0.1.0 (99) · 18 grudnia 2026 · zapis v19

Wybierz **Podwórko → Pobaw się → Hop w liście!** Zgarnij liście jednym ruchem i puść palec. Gloria podbiegnie do sterty i wskoczy w sam środek. Kiedy otrzepie się z liści, poszukaj jeszcze jednego na jej głowie.

![Trzy skoki, listek na głowie i wynik 22 punktów](images/build-99/hop-w-liscie.webp)

Nagranie z pakietu gry 99 uruchomionego na Macu pokazuje rozgrywkę na oddzielnym zapisie testowym.

## Trzy skoki

| Skok | Co warto wypróbować | Cel na gwiazdkę |
| --- | --- | --- |
| Pierwsza sterta | Poprowadź palec wzdłuż przerywanej linii. Możesz też wybrać własną trasę. | 5 pkt |
| Złoty liść | Włącz do trasy liść oznaczony gwiazdką. Daje 3 pkt, zwykłe dają po 1 pkt. | 7 pkt |
| Podmuch | Zatrzymaj palec obok liścia. Jeśli wiatr podsunie go bliżej, dołączy do sterty. | 9 pkt |

Pasek mierzy drogę przebytą od zebrania pierwszego liścia. Nie musisz się spieszyć. Gdy zabraknie zasięgu, sterta czeka w miejscu na puszczenie palca. Możesz puścić nawet po wyjechaniu poza planszę. Do skoku wystarczą dwa różne liście. Sam złoty liść daje trzy punkty, ale potrzeba jeszcze drugiego liścia, żeby zaprosić Glorię do skoku.

Za gwiazdkę Gloria turla się w liściach. Im większa sterta, tym więcej liści wylatuje w powietrze. Stuknij w listek na głowie, żeby zobaczyć dodatkową reakcję Glorii. Wynik się nie zmieni.

Na komputerze przeciągaj myszą albo ustaw kursor strzałkami, przytrzymaj spację i prowadź stertę strzałkami. W trakcie zabawy przycisk **?** pokazuje zasady.

## Powtórki i zapis

**Jeszcze raz** przywraca ten sam układ i pozwala porównać wynik z poprzednią próbą. **Nowy układ** losuje kolejną planszę. Rekord punktowy i najlepsza liczba gwiazdek są przechowywane oddzielnie w sekcji `leaves` pliku `pet.json.games.cfg`. Rekord punktowy widać też w menu.

To całoroczna zabawa solo bez wymaganej komendy. Obowiązują zwykłe warunki gotowości Glorii. Gra przyznaje nagrodę po trzecim skoku, najwyżej raz na 30 sekund łącznie z pozostałymi zabawami. Możesz w tym czasie poprawiać rekord. Wcześniejsze wyjście nie daje nagrody i nie dopisuje wyniku.

Informacja o upodobaniu do liści trafia do opcjonalnego pola `social.activities.leaves`. Wersja 98 nadal może odczytać zapis v19 po tej zabawie. Liczniki piłki, liny i kubków pozostają bez zmian.

## Sprawdzenie

[Test reguł](../tests/test_leaves.gd) obejmuje 500 układów przy 15, 30, 60 i 120 klatkach na sekundę, osiągalność gwiazdek, wiatr, anulowanie, limity i nagrody. [Test interfejsu](../tests/ui_leaves.gd) otwiera zabawę przez menu, wykonuje gesty i wczytuje wyniki na ekranach 320 × 640, 390 × 844 i 430 × 932. Korzysta z oddzielnego zapisu dla każdego rozmiaru.

[Reguły gry](../scripts/systems/leaf_play.gd), [plansza](../scripts/ui/leaf_field.gd), [grafiki liści](../scripts/ui/leaf_art.gd) i [panel wyników](../scripts/ui/leaf_panel.gd) działają lokalnie. Gloria korzysta z tych samych animacji i biblioteki dźwięków co w pozostałych zabawach.
