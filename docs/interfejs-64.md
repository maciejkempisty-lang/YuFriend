# YuFriend 0.1.0 (64) · prostsza opieka nad Glorią

14 grudnia 2026 · [Audyt wersji 63](audyt-interfejsu-63.md) · [Testy iPhone’a](test-ios.md)

## Dom i profil

| Dom | Po dotknięciu imienia | Gdy kąpiel jest niedostępna |
|---|---|---|
| ![Pierścienie bez liczb](images/ui64/dom.png) | ![Więź i ulubione nagrody](images/ui64/profil.png) | ![Warunki kąpieli i czesanie](images/ui64/pielegnacja.png) |

1. **Profil.** U góry znajdziesz imię, poziom więzi z sercem, ulubioną nagrodę i głaski. Po dotknięciu więzi otworzą się szczegóły. Raport diagnostyczny przeniesiono do pomocy.
2. **Potrzeby.** Pięć ikon i pierścieni pozostaje widocznych. Gdy kilka potrzeb jest niskich, podpis wyróżnia najpilniejszą. Pilne prośby, objawy i komunikaty o błędach zapisu nadal mają opis tekstowy. Dotknięcie imienia psa i włączenie **Pokaż liczby** przywraca procenty. Czytnik ekranu nadal ma dostęp do wartości.
3. **Pielęgnacja.** Przycisk **Wyczesz** nadal działa jednym dotknięciem. Gdy kąpiel jest dostępna, pojawia się skrót do łazienki. W pozostałych sytuacjach **Pielęgnacja** w Domu wyjaśnia warunki. Gloria musi być obudzona i wolna, mieć mniej niż 80% czystości, co najmniej 35% energii i 30% sytości. Warunki można przeczytać także podczas snu. Przy kałuży i zraszaczu ten sam wybór jest dostępny obok zabawy wodą.

## Zabawy i nauka

| Na teraz | Dwa warianty kubków | Przygotowanie do siadu |
|---|---|---|
| ![Trzy propozycje](images/ui64/zabawy.png) | ![Kubki](images/ui64/kubki.png) | ![Siad](images/ui64/siad.png) |

4. **Zabawy.** Przycisk **Pobaw się** pokazuje trzy dostępne gry. Wybór uwzględnia miejsce, energię, ulubioną aktywność i ostatnią rundę. **Wszystkie zabawy** otwiera osiem kafelków dla dziewięciu gier. Pod **Kubkami** można schować smakołyk dla psa albo śledzić tasowanie. Przeglądanie wariantów niczego nie zużywa. Każdy zachowuje dotychczasowe zasady i dane wyników. Gry plenerowe nadal prowadzą przez drzwi. Z ćwiczeń wymaganych do odblokowania zabawy można wrócić do wyboru.
5. **Trening.** Pasek gestu lub komendy, kliknięcia i nagrody oraz **Łagodny czas** pojawiają się przy przygotowaniu do siadu po pokazie. Podczas ruchu widać aktualną wskazówkę i przycisk kliknięcia, a po udanym wykonaniu nagrody. Gra pamięta łagodny czas oraz osobne ustawienia podpowiedzi dla siadu i pozostałych ćwiczeń.

## Album, próba i ustawienia

| Podgląd zdjęcia | Potwierdzenie | Osobny zapis |
|---|---|---|
| ![Zdjęcie w podglądzie](images/ui64/podglad.png) | ![Można zachować wpis](images/ui64/potwierdzenie.png) | ![Zwinięte narzędzia testowe](images/ui64/proba.png) |

6. **Album.** Dotknij miniatury, aby zobaczyć pełne zdjęcie. **Usuń z Albumu** otwiera dodatkowe pytanie. **Zachowaj** wraca do tej samej fotografii. Usunięcie wpisu zwalnia miejsce w limicie 24 zdjęć. Działa również przy brakującym pliku. Pliki używane przez starsze kopie zapisu pozostają na urządzeniu.
7. **Próba.** Wybierz **Ustawienia → Próba opieki na kopii**. Przycisk **Otwórz kopię** wraca do istniejącej próby, jeżeli już ją masz. Wywoływanie objawów jest schowane w **Narzędziach testowych**. W aktywnej próbie wybierz **Próba → Wróć do swojego psa**, aby otworzyć zapis główny. Oba zapisy pozostają oddzielne. Możesz ponownie otworzyć próbę bez utraty jej historii.
8. **Ustawienia.** Jeden przycisk **Zamknij** pozostaje na górze podczas przewijania. Wibracje są dostępne po wykryciu obsługi na urządzeniu. W sekcji **Pomoc** można wybrać **Kopiuj raport diagnostyczny**. Dopiero wtedy powstaje lokalny plik i kopia w schowku. Gra nie wysyła raportu.

Ustawienia wyświetlania i treningu zapisują się w pliku `ui.cfg` obok aktualnego zapisu. Nie zmieniono formatu danych psa, progów więzi, nagród ani zasad uzyskiwania rekordów.

## Kontrole

Zrzuty pochodzą z gry na Macu na danych testowych. [Testy interfejsu](../tests/ui_simplified.gd) obejmują progi kąpieli, sen, dostępność, wybór i zachowanie ustawień po restarcie, sugestie oraz oba warianty kubków. [Test Albumu](../tests/ui_keepsakes.gd) sprawdza widoczność zdjęcia i przycisków, wycofanie usunięcia, 24 zdjęcia, starsze wspomnienia i brakujący plik. [Test próby](../tests/ui_care_trial.gd) obejmuje wszystkie trzy scenariusze i powrót do właściwego zapisu. [Test ustawień](../tests/ui_reminders.gd) obejmuje zamknięcie po przewinięciu na sześciu układach oraz włączanie i wyłączanie wibracji.
