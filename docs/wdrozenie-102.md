# Piłka przez tunel z Bobikiem

YuFriend 0.1.0 (102) · osobny etap po wydaniu 101 · zapis v19

W pokoju wybierz **Pobaw się → Bobik → Piłka przez tunel**. Do rozegrania są trzy wymiany. Każda zaczyna się przy Glorii, po drugiej stronie tunelu piłkę przejmuje Bobik.

<p>
  <img src="images/build-102/podanie.png" width="238" alt="Gloria gotowa do podania, znacznik trafienia na wejściu do tunelu">
  <img src="images/build-102/powrot.png" width="238" alt="Bobik odsyła piłkę po łuku, pierścień pokazuje moment odbioru">
  <img src="images/build-102/final.png" width="238" alt="Wspólny finał z trzema gwiazdkami i możliwością zrobienia zdjęcia">
</p>

1. **Podaj.** Przeciągnij piłkę na gwiazdę. Puść po pojawieniu się znaku ✓. Błyski wokół celownika wskazują środek wejścia. Możesz też wybrać „Podaj z pomocą Glorii”.
2. **Obserwuj Bobika.** Przeskakuje na wybrany tor i odsyła piłkę po łuku. Widać kierunek, ścieżkę i dwa miejsca na odbiór.
3. **Złap.** Stuknij w łapkę, przesuń Glorię na właściwy tor lub wybierz „Górą” albo „Dołem”. Gdy trafisz w środek tunelu, spróbuj złapać piłkę w momencie, gdy złoty krąg zetknie się z łapką. Jeśli potrzebujesz więcej czasu, piłka zaczeka.

Gwiazdka oznacza samodzielną wymianę za pierwszym razem. Jeśli piłka ominie tunel, Gloria po nią pobiegnie. Po pomyłce przy odbiorze Bobik powtarza ten sam kierunek wolniej. Wspólnie dokończona próba daje serduszko. Po trzech wymianach „W punkt!” Gloria robi obrót, a Bobik podskakuje. W finale możesz zapisać pamiątkowe zdjęcie.

Wybierz **Rewanż na kółkach**, żeby tunel zaczął się poruszać. Kolejne podania są szybsze. Tunel zatrzymuje się w chwili puszczenia piłki. Obie odmiany mają osobne rekordy w pliku wyników. Po rewanżu można wrócić do spokojnej gry.

## Weryfikacja

Testy logiki obejmują 15, 30, 60 i 120 klatek na sekundę. Sprawdzają obydwa tory, brak limitu na odbiór, zwolnioną powtórkę, anulowanie, rekord i rozpoczęcie następnej wymiany z miejsca odbioru. Test interfejsu w Godocie na Macu przechodzi przez menu, trzy podania, rewanż oraz powrót do pierwszego wariantu. Sprawdza też proporcje Bobika względem Glorii według tej samej reguły co w chowanym.

Przeszło 65 zestawów testów logiki. Scenariusz tunelu w czasie rzeczywistym przeszedł 46 kontroli, w tym 3/3 precyzyjne odbiory w obu trybach. Podpisany pakiet 102 przeszedł 887 kontroli na odrębnej kopii zapisu z wersji 101.

Na [fizycznym iPhonie](test-ios.md) automat przeszedł 47 kontroli na osobnym zapisie. W zwykłej partii i rewanżu uzyskał po trzy odbiory „W punkt!”. Po powrocie do spokojnego trybu rekord pierwszej partii pozostał zachowany. Zobacz [odbiór piłki](images/build-102/odbior-iphone.png) i [wynik rewanżu](images/build-102/rewanz-iphone.png).
