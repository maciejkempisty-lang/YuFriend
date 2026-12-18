# YuFriend · interfejs po wersji 86

Lokalny projekt na podstawie [wersji 86](wdrozenie-86.md). Te same sceny i postacie mają teraz nową oprawę menu. Zmiany nie wymagają migracji zapisu v19. [Plan pięciu gier na podwórku](plan-87-89.md) opisuje proponowane kolejne pakiety.

## Porównanie

Zrzuty pochodzą z Godota na Macu. Po lewej widać kod wersji 86 z rewizji `6cbcd9d`, po prawej zmiany w projekcie. Obie wersje korzystają z tych samych ustawień postaci testowej o imieniu Gloria i obszaru gry 390 × 844. Dane z telefonu pozostają oddzielnie.

| Wersja 86 | Po zmianach |
| --- | --- |
| ![Dom w wersji 86](images/interfejs-po-86/dom-86.png) | ![Dom z portretem, wskaźnikami i aktywną zakładką](images/interfejs-po-86/dom.png) |
| ![Menu zabaw w wersji 86](images/interfejs-po-86/zabawy-86.png) | ![Ilustracje z tytułami i opisami zabaw](images/interfejs-po-86/zabawy.png) |
| ![Wybór znajomych w wersji 86](images/interfejs-po-86/znajomi-86.png) | ![Cztery psy dostępne nad przewijaną listą](images/interfejs-po-86/znajomi.png) |
| ![Podwórko z błędną propozycją podejścia do okna](images/interfejs-po-86/podworko-86.png) | ![Podwórko z myślą o zapachach](images/interfejs-po-86/podworko.png) |
| ![Profil w wersji 86](images/interfejs-po-86/profil-86.png) | ![Profil z osobnymi przyciskami zapisu i powrotu](images/interfejs-po-86/profil.png) |
| ![Album w wersji 86](images/interfejs-po-86/album-86.png) | ![Album ze zwijaną listą znajomych i wspomnieniami](images/interfejs-po-86/album.png) |

## Co można sprawdzić w grze

- **Dom i podwórko.** Portret i imię otwierają kartę Glorii. Na wąskim ekranie pozostaje imię, co daje miejsce na poziom więzi i cel z serduszkiem. Podczas treningu nagłówek jest mniejszy. Dotknięcie nastroju nadal wyjaśnia, czego Gloria potrzebuje. Myśl o oknie oraz akcja „Do okna” są dostępne w pokoju.
- **Opieka i trening.** Ilustracje odróżniają potrzeby, a długość pierścienia pokazuje poziom każdej z nich. Liczby można włączyć w profilu. Ciemny pasek wyróżnia wybraną zakładkę. Fiolet oznacza główne działanie, np. „Pokaż gest”. Przełączniki różnią się położeniem suwaka i kolorem.
- **Pobaw się.** W domu pozostaje pięć pozycji. Na podwórku nadal są propozycje oraz pełny katalog. Wybór gry działa na całej szerokości ilustrowanego wiersza, także po dotknięciu obrazka. Opis czynności lub ostatni rekord jest dostępny dla czytnika ekranu.
- **Znajomi.** Na podwórku wybierz „Pobaw się” i „Znajomi”. Cztery portrety prowadzą do kart konkretnych psów. Pod nimi są gry, spotkania, historie oraz pozostali sąsiedzi. „Do zabaw” pozwala wrócić do wyboru gry.
- **Profil i Album.** W profilu „Wróć” odrzuca niezapisaną zmianę imienia. „Zapisz imię” ją zatwierdza. W Albumie przycisk „Znajomi przy płocie” rozwija szczegóły znajomości. Po zwinięciu pod ilustracją widać od razu początek wspomnień.

## Dziewięć postaci niezależnych

![Figa, Bruno, Luna, Mika, listonosz, ogrodniczka, kot sąsiada, ptak i motyl przy płocie](images/interfejs-po-86/npc.png)

Podgląd przedstawia postacie wyrenderowane przez [FenceVisitorView](../scripts/ui/fence_visitor_view.gd) w różnych powiększeniach. [Zestawienie psów z Glorią](images/yu84-postacie.png) pokazuje cztery pozy we wspólnej skali.

| Postać | Przykład spotkania |
| --- | --- |
| Figa · border collie | Wspólny wyścig lub podawanie piłki na zmianę |
| Bruno · beagle | Węszenie i szukanie kryjówki |
| Luna · owczarka | Wolniejsze podania i odpoczynek na trawie |
| Mika · corgi | Naśladowanie Glorii i nauka pierwszej łapki |
| Listonosz | Spokojne powitanie i odbiór paczki |
| Ogrodniczka | Znalezienie nasion i podlanie sadzonki |
| Kot sąsiada | Poczekanie, aż podejdzie, i odpoczynek obok |
| Ptak przy płocie | Powtarzanie rytmu podskoków |
| Motyl przy płocie | Wskazanie kwiatu, na którym przysiadł |

[Katalog znajomych](../scripts/systems/neighborhood.gd) obejmuje dziewięć postaci. [Zwierzęta w tle](../scripts/systems/ambient_life.gd) pojawiają się osobno. Na dworze są to wróbel, motyl, ślimak i wiewiórka. Ptak za oknem korzysta z tych samych klatek co wróbel. Te scenki nie wpływają na poziom znajomości.

## Sprawdzenie na Macu

W Godocie 4.7.2 przeszło 57 z 57 zestawów logiki. W pierwszym przebiegu interfejsu przeszły 52 z 55 zestawów. Po korekcie koloru serca i osobnych powtórkach wszystkie 55 miało wynik pozytywny. W diagnostyce gier grupowych utrata aktywności okna macOS zamknęła panel w trakcie rundy. Testy powtórzone na aktywnym oknie objęły 730 sprawdzeń zabaw w grupie i 486 sprawdzeń podwórka ze znajomymi.

Do testów posłużyły osobne zapisy. Sprawdzono m.in. pięć domowych gier na ekranach 320 × 640, 390 × 844 i 430 × 932, anulowanie zmiany imienia, widoczność serduszek, wybór znajomego, rozwijanie listy w Albumie i powrót do domu. Weryfikacja nowego interfejsu na fizycznym iPhonie pozostaje otwarta.
