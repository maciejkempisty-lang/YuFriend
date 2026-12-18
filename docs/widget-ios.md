# Widget YuFriend na iPhone

Widget działa od iOS 16. Od wersji 85 uwzględnia sen, tęsknotę, smutek, osłabienie, chorobę i powrót do zdrowia. Używa imienia z zapisu i czterech klatek animacji pieska.

- **Mały** pokazuje portret, samopoczucie, pierwszą czynność i procent najważniejszej potrzeby.
- **Średni** dodaje pięć pasków z procentami, godzinę prognozy i ewentualną drugą podpowiedź. W czasie dolegliwości pozostaje jedna prośba.
- **Prostokątny na ekranie blokady** pokazuje imię, nastrój, pierwszy krok i poziom potrzeby.

Potrzeby poniżej 30% są czerwone, 30–59% bursztynowe, pozostałe zielone. Podczas snu widget odkłada prośbę do pobudki. Dotknięcie otwiera grę, w której wykonuje się czynności.

Po instalacji tej wersji otwórz grę przynajmniej raz. Następnie przytrzymaj ekran początkowy i wybierz **Edytuj → Dodaj widget → YuFriend → Twój piesek**. Widget blokady dodaje się w edytorze ekranu blokady.

![Prognoza po dwóch dobach](images/build-85/widget-medium-48.png)

[Mały przy osłabieniu](images/build-85/widget-small-24.png) · [Średni przy smutku](images/build-85/widget-medium-9.png) · [Ekran blokady podczas snu](images/build-85/widget-lock-49.png)

Podglądy SwiftUI z symulatora iOS korzystają z danych testowych i przybliżonych marginesów systemu.

## Dane i odświeżanie

`PetWidgetBridge.swift` uruchamia się z natywnego punktu inicjalizacji eksportu Godota. Odczytuje zatwierdzony `Documents/pet.json` (wersje zapisu od 4 wzwyż), wybiera minimalny zestaw pól i atomowo publikuje `pet-widget.json` w App Group. Nigdy nie zapisuje ani nie migruje pliku gry. Błędny lub nieobsługiwany zapis nie zastępuje ostatniego poprawnego obrazu stanu.

Most obserwuje katalog `Documents`, dzięki czemu działa również po atomowej podmianie pliku. Odczytuje stan przy starcie i wznowieniu, kontrolnie co 10 sekund w aktywnej aplikacji oraz podczas krótkiego zadania po przejściu w tło. Wywołuje `WidgetCenter.reloadTimelines` po publikacji nowego stanu. Serie zdarzeń plikowych są łączone w jedno odczytanie.

Widget tworzy wpisy co 15 minut przez pierwsze 8 godzin, a potem co 2 godziny do 72 godzin. Dodaje też terminy pobudek, zaśnięcia, zmian samopoczucia i końca odpoczynku po leku. Prosi o kolejne przeliczenie po 4 godzinach. Każdy wpis wynika z ostatniego zapisu gry. Po trzech dobach średni widget zachęca do odświeżenia stanu w grze. Starsze dane bez rytmu snu zachowują poprzedni limit 8 godzin.

O czasie wyświetlenia decyduje iOS. Prognoza nie zmienia zapisu ani nie losuje dolegliwości. [Odświeżanie WidgetKit](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date) i [App Groups](https://developer.apple.com/documentation/xcode/configuring-app-groups) opisują działanie systemu.

## Powtarzalny eksport

Źródła natywne są w `native/ios/`, poza generowanymi eksportami. Eksport z dołączeniem widgetu:

```sh
sh tools/export_ios.sh
```

Domyślną ścieżką projektu jest `exports/ios-reminders-v10/YuFriend.xcodeproj`. Opcjonalny pierwszy argument wybiera inny katalog. Skrypt `tools/install_ios_widget.py` dodaje rozszerzenie, zależność, osadzanie `.appex`, App Groups dla obu targetów, obrazy, punkt startowy mostu oraz [lokalne przypomnienia](powiadomienia-ios.md) w aplikacji. Powtórne uruchomienie aktualizuje źródła bez powielania targetów ani wywołania startowego.

Istniejący eksport można uzupełnić poleceniem:

```sh
python3 tools/install_ios_widget.py exports/ios/YuFriend.xcodeproj
```

Domyślna grupa to `group.com.maciejkempisty.yufriend.playtest`, rozszerzenie ma bundle ID `com.maciejkempisty.yufriend.playtest.widget`. Identyfikatory wynikają z eksportowanego targetu aplikacji; `--app-group` pozwala wskazać inną zarejestrowaną grupę. Oba targety muszą mieć tę samą grupę i zespół podpisujący. Wersja i numer buildu rozszerzenia są kopiowane z aplikacji.

Sam eksport przez edytor Godota nie dodaje widgetu: po nim uruchom instalator. Nie zapisuj ręcznych poprawek wyłącznie w `exports/`, bo następny eksport je zastąpi. Samo dodanie wersji lub pól zapisu nie wymaga dopisywania numeru do czytnika. Zmiana wymaganych pól widgetu lub reguł potrzeb nadal wymaga sprawdzenia zgodności. Czytnik sprawdza typy, zakresy potrzeb, nastrój, tożsamość i znacznik czasu; błędne dane także w przyszłej wersji są odrzucane.

## Testy

18 grudnia 2026 wersja 85 przeszła 7035 sprawdzeń logiki widgetu, w tym 1055 porównań z Godotem. Weryfikacja obejmuje początek smutku, osłabienia i choroby, zmiany po dawce leku oraz przesunięcia rytmu. [Wyniki audytu](wdrozenie-85.md).

```sh
sh tools/test_ios_widget.sh
```

Test uruchamia rzeczywisty `NeedsSystem` Godota dla 252 kombinacji czasu, energii, snu i towarzyskości, a następnie porównuje wynik z kodem Swift. Po zmianie 17 listopada 2026 **1546 sprawdzeń** obejmuje też błędne dane, nowy schemat, brak pliku, wybór najpilniejszej potrzeby, brak fałszywych alarmów i odczyt współdzielonego formatu.

15 listopada 2026 przeszły kompilacja iOS oraz podpisanie aplikacji i rozszerzenia z App Groups. Instalator sprawdzono przez ponowne uruchomienie i kontrolę braku zduplikowanych elementów. Pełny eksport Godota nie zlinkował się na symulator arm64: dostarczona biblioteka silnika zawierała obiekty x86_64. Natywny podgląd zbudowano i uruchomiono niezależnie od silnika; obejrzano mały i średni widget oraz sen z długim imieniem. Cztery testy mostu na symulatorze potwierdziły publikację przy starcie, aktualizację po atomowej podmianie zapisu, zachowanie poprzednich danych po uszkodzonym pliku i odebranie późnego zapisu po powiadomieniu o przejściu w tło. Wyniki: `test-results/widget/bridge-results.json`.

Build **0.1.0 (8)** zainstalowano i uruchomiono na iPhonie 15 Pro Max. Urządzenie zgłosiło właściwą App Group. Kopia `pet.json` sprzed instalacji i plik po uruchomieniu potwierdziły zachowanie imienia, identyfikatora, osobowości, cech, umiejętności, więzi, osiągnięć i wersji zapisu. Próba pobrania `pet-widget.json` przez `devicectl` została odrzucona przez politykę dostępu iOS do kontenera grupowego (błąd 11007). Dowody instalacji i porównania: `exports/ios-widget-v8/`.

**Ręczne potwierdzenie użytkownika, 15 listopada 2026:** po dodaniu widgetu na ekran początkowy, otwarciu gry, wykonaniu opieki i powrocie na ekran początkowy imię Glorii i potrzeby są poprawne. Potwierdzenie dotyczy użytkowania widgetu na telefonie; nie oznacza bezpośredniego odczytu pliku App Group przez narzędzia ani testu wszystkich rozmiarów i ekranu blokady.
