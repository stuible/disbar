<p align="right"><a href="../README.md" title="English">EN</a> · <a href="README.es.md" title="Español">ES</a> · <a href="README.de.md" title="Deutsch">DE</a> · PL · <a href="README.pt-BR.md" title="Português (Brasil)">PT-BR</a> · <a href="README.zh-Hans.md" title="简体中文">简体</a> · <a href="README.zh-Hant.md" title="繁體中文">繁體</a> · <a href="README.ja.md" title="日本語">日本語</a> · <a href="README.ru.md" title="Русский">РУС</a></p>

<h1 align="center">
  <img src="../Assets/readme-header.svg" alt="Disbar" width="188" height="64">
</h1>

<p align="center">
  Ukryj natrętną aktywność na żywo i ikonę na pasku menu, które pokazuje <strong>Obejście ochrony systemowej i aplikacji</strong>. Nie daj się niańczyć firmie Apple!
</p>

<p align="center">
  <strong><a href="https://github.com/stuible/disbar/releases/latest">Pobierz Disbar</a></strong>
  &nbsp;·&nbsp; <a href="#instalowanie-przez-homebrew">Zainstaluj przez Homebrew</a>
  &nbsp;·&nbsp; macOS 27.3 i 27.4
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../Assets/screenshots/main-dark.pl.png">
    <img src="../Assets/screenshots/main-light.pl.png" alt="Okno aplikacji Disbar: Disbar jest włączony, a wskaźnik obejścia ochrony jest ustawiony na „Brak”, więc nie pojawia się ani aktywność na żywo, ani ikona na pasku menu." width="500">
  </picture>
</p>

## Funkcje

- **Wybierz, co pokazuje macOS,** gdy aplikacja używa obejścia ochrony: nic, małą ikonę na pasku menu albo aktywność na żywo (na obsługiwanych modelach MacBooka Pro widoczną w Dynamic Island).
- **Zaufane aplikacje:** wskaźnik może pojawiać się tylko dla aplikacji, którym nie ufasz, więc te, na których polegasz, nie będą Ci przeszkadzać. Disbar może też automatycznie ufać nowym aplikacjom.
- **Ukryte pozostaje ukryte:** gdy macOS przywraca zastępczą ikonę na pasku menu po ponownym uruchomieniu, wybudzeniu lub odblokowaniu, Disbar ją usuwa, zwykle zanim ją zauważysz. Działa to także bez zgody na obejście ochrony ([#25](https://github.com/stuible/disbar/issues/25)).

## Pobieranie i instalacja

**[Pobierz najnowszą wersję (`Disbar.dmg`)](https://github.com/stuible/disbar/releases/latest)** (macOS 27.3 lub nowszy, Apple Silicon).

1. **Zainstaluj:** otwórz plik DMG i przeciągnij **Disbar** do folderu **Aplikacje**.
2. **Otwórz Disbar** i kliknij **Dalej** na ekranie powitalnym.
3. **Zezwól na dostęp:** kliknij **Pozwól…** obok każdego pliku ustawień, a następnie **Pozwól** w otwartym oknie. Jeśli macOS zapyta o dane z innych aplikacji, kliknij **Pozwól**. Pełny dostęp do dysku nie jest potrzebny.
   - **Obejście ochrony systemowej i aplikacji (zalecane):** pozwala aplikacji Disbar potwierdzić, że ikona na pasku menu zniknęła, i od razu usunąć ją ponownie, jeśli wróci. Bez tej zgody Disbar nadal ukrywa ikonę na podstawie dziennika systemu macOS, ale nie może sprawdzić tego na ekranie. Kliknij **Otwórz ustawienia…**, dodaj Disbar przyciskiem **+**, kliknij **Obejście ochrony systemowej**, następnie **OK** obok każdej pozycji i **Pozwól na obchodzenie ochrony systemowej i aplikacji**.
4. Kliknij **Dalej** i **wybierz sposób wyświetlania:** **Brak**, **Ikona paska menu** lub **Aktywność na żywo**. Jeśli wybierzesz ikonę lub aktywność na żywo, w menu **Pokazuj wskaźnik dla** wskaż **Wszystkie aplikacje** albo tylko **Niezaufane aplikacje**. Następnie kliknij **Gotowe**.

Disbar zmienia tylko dwa pliki ustawień samego systemu macOS: listę paska menu centrum sterowania (`~/Library/Group Containers/group.com.apple.controlcenter/Library/Preferences`) i listę aplikacji z ukrytą aktywnością na żywo (`~/Library/Preferences/com.apple.universalaccess.plist`). Żadne dane nie opuszczają Twojego Maca.

### Korzystanie z aplikacji Disbar

- **Wskaźnik obejścia ochrony:** to, co macOS pokazuje, gdy aplikacja używa obejścia ochrony.
  - **Brak:** nic. Disbar ukrywa zarówno aktywność na żywo, jak i ikonę na pasku menu, którą macOS pokazuje w jej miejsce.
  - **Ikona paska menu:** aktywności na żywo pozostają ukryte i pojawia się tylko mała ikona na pasku menu.
  - **Aktywność na żywo:** aktywność na żywo w takiej formie, w jakiej pokazuje ją macOS.
- **Pokazuj wskaźnik dla:** **Wszystkie aplikacje** albo tylko **Niezaufane aplikacje**. Przy drugiej opcji lista **Zaufane aplikacje** zawiera każdą aplikację, która używa obejścia ochrony, począwszy od ostatnio używanych. Włącz aplikację, aby jej zaufać. Zaufane aplikacje nigdy nie wyświetlają wskaźnika. Opcja **Ufaj nowym aplikacjom automatycznie** określa, czy Disbar ma ufać także aplikacjom, których jeszcze nie wykrył. Przycisk **+** dodaje aplikację i oznacza ją jako zaufaną. Przy opcji **Aktywność na żywo** przycisk **−** usuwa aplikację z listy.

### Rozwiązywanie problemów

- **Sprawdź komunikat o stanie** u góry okna aplikacji Disbar. Informuje on, co Disbar potwierdził lub co wymaga uwagi. Jeśli możesz od razu coś zrobić, pod komunikatem pojawi się przycisk.
- **Brak dostępu lub dostęp odebrany:** wybierz **Disbar › Uprawnienia…**, aby ponownie otworzyć krok dotyczący dostępu, i jeszcze raz kliknij **Pozwól…**.
- **Ikona wróciła po ponownym uruchomieniu lub Disbar „nie może potwierdzić”, że jest ukryta:** sprawdź, czy Disbar ma zgodę na obejście ochrony systemowej i aplikacji. Nawet wtedy macOS czasem nie może podać, czy ikona jest widoczna. Disbar pokazuje wówczas znak zapytania i ponownie próbuje ukryć ikonę, jeśli z dziennika wynika, że niedawno się pojawiła. Bez tej zgody Disbar usuwa ikonę po zalogowaniu, wybudzeniu i ponownym uruchomieniu procesu MenuBarAgent na podstawie dziennika systemu macOS, ale nie może sprawdzić ekranu.

### Odinstalowywanie

Otwórz Disbar i wybierz **Disbar › Odinstaluj Disbar…**. Disbar przywróci ustawienia paska menu i aktywności na żywo zapisane przed wprowadzeniem zmian, usunie się z rzeczy otwieranych podczas logowania i przeniesie się do Kosza. Następnie możesz odebrać mu dostęp w **Ustawieniach systemowych › Prywatność i ochrona**.

## Dlaczego?

W systemie macOS 27.3 i nowszych aplikacje ze zgodą na **Obejście ochrony systemowej i aplikacji** (we wcześniejszych wersjach macOS: _Dostępność_) wywołują stale widoczną aktywność na żywo, a na obsługiwanych modelach MacBooka Pro pojawia się ona w Dynamic Island. Jednych ta narośl na interfejsie po prostu razi, innych wręcz obraża. Nawet jeśli w Ustawieniach systemowych wyłączysz aktywność na żywo dla danej aplikacji, macOS zastąpi ją stałą ikoną na pasku menu, która należy do procesu `AXVisualSupportAgent` i której nie da się ukryć w zwykłych ustawieniach systemu macOS.

> [!NOTE]
> Hej, Apple! Proszę, [zróbcie tej aplikacji „Sherlocka”](https://en.wikipedia.org/wiki/Sherlock_(software)#Sherlocked_as_a_term)! (Czyli: wbudujcie tę funkcję w macOS, żeby Disbar przestał być potrzebny).

### Jak działa Disbar

Disbar zmienia za Ciebie dwa ustawienia systemu macOS: jedno ukrywa aktywność na żywo, a drugie usuwa zastępczą ikonę z paska menu. To ustawienia tego samego rodzaju, co te, które można by zmienić samodzielnie, gdyby macOS miał do nich przełączniki. Disbar działa dyskretnie w tle i zmienia je ponownie, gdy macOS znów włączy wskaźnik, na przykład po ponownym uruchomieniu lub gdy kolejna aplikacja zacznie używać obejścia ochrony.

**Dlaczego to bezpieczne**

- Ochrona integralności systemu (SIP) pozostaje włączona. Disbar nie zmienia plików systemowych i nie instaluje niczego poza własną aplikacją.
- Disbar zmienia tylko ustawienia tych dwóch wskaźników. Tryb skupienia, Zegar, Centrum powiadomień i aktywności na żywo innych aplikacji działają normalnie.
- Disbar najpierw zapisuje oryginalne ustawienia. Polecenie **Disbar › Odinstaluj Disbar…** je przywraca.
- Ustawienia systemowe nadal pokazują, które aplikacje mają zgodę na obejście ochrony, więc zawsze możesz to tam sprawdzić.

**Czego potrzebuje Disbar**

- Systemu macOS 27.3 lub nowszego na Macu z układem Apple.
- Dostępu do dwóch plików ustawień. Podczas konfiguracji wybierasz każdy z nich, a macOS daje aplikacji Disbar dostęp tylko do nich. Pełny dostęp do dysku nie jest wymagany.
- Opcjonalnie: zgody na obejście ochrony systemowej i aplikacji dla samej aplikacji Disbar, aby mogła widzieć pasek menu i potwierdzić, że ikona zniknęła.

<details>
<summary><strong>Szczegóły dla dociekliwych</strong></summary>

- **Ukrywanie aktywności na żywo:** Disbar wywołuje funkcję `_AXAPIUsageSetLiveActivityHiddenForClient` z biblioteki `/usr/lib/libAccessibility.dylib` dla każdej aplikacji, którą macOS wymienia jako klienta obejścia ochrony: dla wszystkich albo tylko dla zaufanych. Przy ustawieniu **Aktywność na żywo** i **Wszystkie aplikacje** Disbar jedynie cofa własne zmiany. Gdy cokolwiek jest ukryte, Disbar obserwuje listę aplikacji używających obejścia ochrony, nowe przechwytywania zdarzeń (event taps) oraz publiczny ujednolicony dziennik systemu (zdarzenia aktywności na żywo z procesu `MenuBarAgent`), aby wykrywać nowe aplikacje w ciągu sekundy lub dwóch. Dodatkowym zabezpieczeniem jest sprawdzenie co 15 sekund.
- **Ikona na pasku menu dla niezaufanych aplikacji:** aktywności na żywo pozostają ukryte dla wszystkich aplikacji, a Disbar pokazuje ikonę na pasku menu tylko wtedy, gdy obejścia ochrony używa niezaufana aplikacja.
- **Ukrywanie zastępczej ikony na pasku menu:** Disbar używa `CFPreferences`, aby wyłączyć ikonę procesu `AXVisualSupportAgent` zarówno w preferencjach użytkownika, jak i w preferencjach danego Maca. Na liście `trackedApplications` centrum sterowania Disbar zmienia w istniejącym wpisie tylko `isAllowed`, zachowując pozostałe ustawienia. `MenuBarAgent` ignoruje to ustawienie, gdy tworzy nową ikonę, na przykład po wybudzeniu, odblokowaniu i zalogowaniu. Reaguje dopiero na późniejszą zmianę z dozwolonej na niedozwoloną i traktuje ją tak, jakby to użytkownik usunął ikonę, więc przeciąganie z klawiszem ⌘ nie jest potrzebne. Dlatego gdy ikony nie ma, Disbar pozostawia wpis jako dozwolony i oznacza go jako niedozwolony, gdy tylko ujednolicony dziennik pokaże, że `MenuBarAgent` tworzy ikonę, zwykle zanim zostanie ona narysowana. Jeśli ikona jest już widoczna, Disbar na chwilę oznacza ją jako dozwoloną, a potem znów jako niedozwoloną. Po zakończeniu pracy aplikacji Disbar wpis pozostaje niedozwolony. Mając zgodę na obejście ochrony, Disbar sprawdza pasek menu bezpośrednio (przez funkcje dostępności). Bez niej obserwuje w ujednoliconym dzienniku zdarzenia scen ikon z procesu `MenuBarAgent` i uznaje wyrejestrowanie scen tej ikony po zmianie za potwierdzenie. To mocna wskazówka, ale nie spojrzenie na ekran, dlatego w oknie pojawia się informacja, że Disbar „nie może potwierdzić”.
- **Dostęp tylko do dwóch plików ustawień:** oba są chronione przez macOS. Wybranie każdego z nich w panelu otwierania w aplikacji Disbar daje jej dostęp tylko do tego pliku lub folderu, a w przypadku folderu centrum sterowania także systemową zgodę na „dane z innych aplikacji”. macOS zapamiętuje jedno i drugie, a Disbar dodatkowo przechowuje dla każdego zakładkę zabezpieczeń (security-scoped bookmark). Preferencje `AXVisualSupportAgent` dotyczące danego Maca nie wymagają zgody.
- **Wszystko inne nadal działa:** tryb skupienia, aktywności na żywo innych aplikacji oraz otwieranie Centrum powiadomień kliknięciem zegara działają normalnie.
- **SIP pozostaje włączone:** Disbar nigdy nie modyfikuje plików systemowych ani nie wymaga wyłączenia ochrony integralności systemu.

</details>

## Instalowanie przez Homebrew

```bash
brew trust stuible/tap   # nowsze wersje Homebrew jednorazowo proszą o zaufanie zewnętrznym repozytoriom (tap)
brew install --cask stuible/tap/disbar
```

Następnie otwórz Disbar z folderu Aplikacje i wykonaj opisaną wyżej konfigurację. Disbar uaktualnia się sam, więc `brew upgrade` nie jest potrzebne. Aby go usunąć, użyj `brew uninstall --cask disbar`.

## Otwieranie aplikacji Disbar bez okna

Opcja **Otwieraj podczas logowania** od razu uruchamia Disbar w tle. Jeśli uruchamiasz Disbar w inny sposób, na przykład skryptem lub innym programem uruchamiającym, za każdym razem używaj tego polecenia:

```bash
open -gn -a Disbar --args --background
```

Jeśli Disbar już działa, polecenie nie zmienia stanu jego okna. Aby zobaczyć okno, otwórz Disbar w zwykły sposób.

Jeśli używasz poprzedniej wersji polecenia, dodaj w skrypcie `-gn`. Opcja `-g` pozostawia Disbar w tle, a `-n` sprawia, że macOS przekazuje `--background` do nowego procesu. Ten proces kończy działanie, jeśli Disbar jest już uruchomiony. Bez `-n` macOS może pominąć argument i otworzyć okno.

## Pomóż tłumaczyć Disbar

Dodaj swój język lub popraw istniejące tłumaczenie, wysyłając pull request. Cały tekst znajduje się w jednym pliku, a Xcode nie jest potrzebny. **[Jak tłumaczyć Disbar (po angielsku)](../Localization/README.md)**

## Kompilowanie z kodu źródłowego (dla programistów)

### Wymagania

- **macOS 27.3 lub nowszy** (Apple Silicon)
- **Xcode 27.3 lub nowszy**, wybrany za pomocą `xcode-select`. Same narzędzia Command Line Tools nie wystarczą do skompilowania kodu SwiftUI ani tłumaczeń aplikacji Disbar.
  - `build.sh` przy pierwszym uruchomieniu pobiera [Sparkle](https://sparkle-project.org) (używane do automatycznych uaktualnień) do folderu `Vendor/`.
  - `build.sh` kompiluje do aplikacji pakiet Icon Composer dla systemu macOS 27 (`Assets/AppIcon.icon`) i tłumaczenia (`Localization/Localizable.xcstrings`).

### Lokalna kompilacja i uruchamianie

```bash
git clone https://github.com/stuible/disbar.git
cd disbar
chmod +x build.sh
./build.sh
```

Skopiuj gotową aplikację do `/Applications` i uruchom ją:

```bash
rm -rf /Applications/Disbar.app
ditto build/Disbar.app /Applications/Disbar.app
open /Applications/Disbar.app
```

### Podpisywanie kodu i trwałe uprawnienia

`build.sh` automatycznie szuka tożsamości podpisu w pęku kluczy w tej kolejności (możesz też wskazać ją samodzielnie: `SIGN_IDENTITY="Your Cert" ./build.sh`):

1. `Developer ID Application:` podpisuje z opcjami `--options runtime --timestamp` (gotowe do notaryzacji).
2. `Apple Development:` zachowuje zgodę na **Obejście ochrony systemowej i aplikacji** między lokalnymi kompilacjami.
3. Ad hoc (`-`): rozwiązanie awaryjne, gdy nie ma zainstalowanego certyfikatu (macOS będzie wymagać ponownej zgody po każdej kompilacji).

macOS wiąże dostęp aplikacji Disbar do plików i zgodę na obejście ochrony z jej tożsamością podpisu i identyfikatorem pakietu. Aby przetestować konfigurację od zera bez naruszania uprawnień zainstalowanej kopii, skopiuj skompilowaną aplikację do ścieżki zawierającej `/build/` (z każdego innego miejsca Disbar proponuje przeniesienie do folderu Aplikacje), nadaj jej inny `CFBundleIdentifier` i podpisz ją ponownie ad hoc. Kopie podpisane ad hoc ukrywają i pokazują ikonę na pasku menu wolniej niż podpisana wersja w `/Applications`, więc szybkość sprawdzaj na podpisanej wersji.

### Ręczna notaryzacja wersji do wydania

Jeśli masz certyfikat `Developer ID Application` i skonfigurowany profil pęku kluczy dla `notarytool`:

```bash
./build.sh
ditto -c -k --sequesterRsrc --keepParent build/Disbar.app /tmp/Disbar-notary.zip
xcrun notarytool submit /tmp/Disbar-notary.zip --keychain-profile "YOUR_PROFILE" --wait
xcrun stapler staple build/Disbar.app
spctl --assess --type execute --verbose=4 build/Disbar.app
```

## Podziękowania

- **Ukrywanie ikony na pasku menu:** ustawienie `NSStatusItem VisibleCC Item-0` to odkrycie [u/JBMLHHT](https://www.reddit.com/user/JBMLHHT/) z [tego wątku na r/MacOSBeta](https://www.reddit.com/r/MacOSBeta/comments/1yalagn/), a zaktualizowane polecenie pochodzi [od @itspdfu](https://x.com/itspdfu/status/2127992406125498643). Skrypt listy `trackedApplications` centrum sterowania pochodzi z wątku o macOS 27.3 RC na [r/MacOSBeta](https://www.reddit.com/r/MacOSBeta/).
- **Dostęp bez pełnego dostępu do dysku:** projekt [NoLive (`syscl/NoLive`)](https://github.com/syscl/NoLive) autorstwa [@syscl](https://github.com/syscl) pokazał, że można przyznawać dostęp do pojedynczych plików. Wiemy o nim dzięki [@Ein-Tim](https://github.com/Ein-Tim), a prośba o węższe uprawnienia pochodzi od [@adinklotz](https://github.com/adinklotz) ([#11](https://github.com/stuible/disbar/issues/11)).
- **Wykrywanie nowych aktywności na żywo:** pomysł wykorzystania ujednoliconego dziennika jest inspirowany projektem [Dimble (`fif7y/dimble`)](https://github.com/fif7y/dimble).
- **Automatyczne uaktualnienia:** [Sparkle](https://sparkle-project.org).

## Licencja

[MIT](../LICENSE)
