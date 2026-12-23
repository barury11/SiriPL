# Próby na iPhonie 6s

## Wynik testu na urządzeniu

| Wersja | Zaraz po próbie | Po dwóch sekundach |
| --- | --- | --- |
| alpha.3 | Preferencja telefonu i odczyt Siri wskazywały `en-US`. | Oba wskazywały `en-US`. |
| alpha.4 | Klucz sesji, preferencja telefonu i odczyt Siri wskazywały `pl-PL`. | Wszystkie trzy nadal wskazywały `pl-PL`. |

Na ekranie alpha.4 widnieją również głos Siri `quinn`, obecny w iOS głos `com.apple.ttsbundle.Zosia-compact`, włączona polska klawiatura i polski na liście Speech. Po próbie ustawienia Zosi panel wyświetlił komunikat „Siri nie potwierdziła zapisu Zosi jako głosu odpowiedzi”. Tester zgłosił, że po powrocie do ustawień zniknęły pozycje języka i głosu, a Siri nie uruchamiała się. Trzy odczyty `pl-PL` potwierdziły zapis preferencji. Próba rozmowy zakończyła się przed rozpoznaniem mowy. Po wydaniu naprawczym użytkownik potwierdził, że Siri na tym 6s ponownie działa po angielsku. Przyczyna po stronie iOS pozostaje nieustalona. Nowa próba w alpha.6 wykorzystuje angielską sesję oraz tekst z polskiej klawiatury.

## Próba alpha.6 i przytrzymanie przycisku Początek

Tester zgłosił, że Siri nadal nie rozumie polecenia. Przyczyna pozostaje otwarta. Testy kompilacji odtwarzały delegata na obiektach zastępczych. Na tym urządzeniu trzeba rozróżnić tekst otrzymany z dyktowania, wywołanie metody wysyłającej oraz rzeczywisty wynik w Zegarze.

Alpha.6 przetwarza tekst przekazany przez pole Siri. Po zwykłym przytrzymaniu Początku angielska Siri rozpoczyna własne rozpoznawanie mowy. Kod tej wersji nie zmienia rozpoznawania dla tego wywołania. W nagłówkach 15.3.1 właściwość `languageCodeOverride` znajduje się na opcjach **dyktowania**, a na opcjach żądania mowy występuje m.in. `preheatLanguage`. Same deklaracje nie potwierdzają, że zmiana którejkolwiek wartości ustawi polski rozpoznawacz dla głosowej sesji Siri. [AFDictationOptions](https://github.com/yuzhouheike/iOS15.3.1-Runtime-Headers/blob/44a5b62df41f5f20d8af6dead3b426a7b401e118/PrivateFrameworks/AssistantServices.framework/AFDictationOptions.h) · [AFSpeechRequestOptions](https://github.com/yuzhouheike/iOS15.3.1-Runtime-Headers/blob/44a5b62df41f5f20d8af6dead3b426a7b401e118/PrivateFrameworks/AssistantServices.framework/AFSpeechRequestOptions.h)

Kryterium dla trybu głosowego: po jednym przytrzymaniu Początku i jednej wypowiedzi po polsku powstaje jeden 90-sekundowy minutnik w Zegarze, a polskie potwierdzenie Zosi odpowiada rzeczywistemu wynikowi tej sesji. Wymaga to próby z wyłączoną funkcją „Napisz do Siri”.

<a name="proby-kontrolne"></a>
## Próby kontrolne

Zanotować model, pełną wersję i numer kompilacji iOS, wariant jailbreaka, język Siri i język dyktowania. Dla każdej próby zapisać osobno stan internetu, sposób wywołania, stan blokady i źródło dźwięku. W pierwszej serii używać mikrofonu i głośnika telefonu przy włączonych odpowiedziach głosowych Siri. Zanotować język klawiatury oddzielnie od języka Siri.

| Próba | Czynność | Co zapisać |
| --- | --- | --- |
| 0. Język Siri | Przy oficjalnie obsługiwanym języku Siri odczytać `INPreferences.siriLanguageCode()`. Po wybraniu „Polski” powtórzyć odczyt po ponownym otwarciu ustawień i przy innej klawiaturze. Po testach przełączyć z powrotem na pierwszy język i sprawdzić go ponownie. | Wybrany język w interfejsie oraz dokładny identyfikator zwracany przez SiriKit, z uwzględnieniem opcjonalnego regionu. Każdy odczyt przypisać do konkretnej konfiguracji. [Opis Apple](https://developer.apple.com/documentation/intents/inpreferences/sirilanguagecode%28%29) |
| 1. Natywna Siri | Online, na odblokowanym 6s z Siri ustawioną na angielski, przytrzymać Początek. Powiedzieć „Start a seven-minute timer”. Otworzyć Zegar. | Czy licznik ruszył od 7 minut, co dokładnie pokazała i powiedziała Siri. Gdy angielska kontrola zawodzi, wynik polskiej próby tej usługi jest nierozstrzygający. |
| 2. Rozumienie niezależne od mikrofonu | W menu **Ustawienia → Dostępność → Siri** włączyć „Napisz do Siri”. Osobno wpisać angielskie i polskie polecenie tego samego minutnika. Przed każdą próbą zatrzymać poprzedni minutnik. Powtórzyć dla godziny i przypomnienia. | Zapisać język Siri, język wpisanego tekstu, odpowiedź i rzeczywisty efekt. Wynik po polsku przy angielskim ustawieniu to oddzielna kontrola. Po próbie przywrócić zwykłe wejście głosowe przed użyciem przycisku Początek. [Instrukcja Apple dla iOS 15](https://support.apple.com/pl-pl/guide/iphone/iphaff1d606/15.0/ios/15.0) |
| 3. Polskie dyktowanie | W Notatkach wybrać polską klawiaturę i podyktować „minutnik na półtorej minuty”. Gdy dostępne będzie `pl-PL` w Siri, powiedzieć to samo zdanie po naciśnięciu przycisku Początek. | Tekst rozpoznany w obu miejscach, poprawność liczby, karta Siri i stan Zegara. |
| 4. Speech w aplikacji | Tę samą krótką próbkę audio `pl-PL` podać online z `requiresOnDeviceRecognition = false`. Powtórzyć online z `true` i w trybie samolotowym z `true`, po wyłączeniu Wi-Fi i danych. W razie braku wsparcia zapisać przyczynę. | Rzeczywiste locale, obie flagi dostępności i ostateczny tekst albo błąd. Wartość `false` jedynie zezwala na sieć. Wynik przy `true` i bez połączenia potwierdza lokalne wykonanie. [SDK 15.2](https://github.com/xybp888/iOS-SDKs/blob/9443257262ad5c51615a3af6e781682ccbeffb47/iPhoneOS15.2.sdk/System/Library/Frameworks/Speech.framework/Headers/SFSpeechRecognitionRequest.h#L29-L34) · [WWDC19](https://developer.apple.com/videos/play/wwdc2019/256/) |
| 5. Polski TTS | Odszukać Zosię wśród zainstalowanych głosów `pl-PL`, zapisać jej identyfikator i odsłuchać wzorzec. Jeśli głos jest oferowany do pobrania w Dostępności, powtórzyć po pobraniu. Następnie uzyskać polską odpowiedź w samej Siri. | `language`, `name`, `identifier`, `quality`, wynik odsłuchu kontrolnego oraz osobno głos i tekst słyszany podczas odpowiedzi Siri. Jeżeli Zosi brakuje lub nie można potwierdzić jej tożsamości, zapisać to w wyniku. [Pobieranie głosów](https://support.apple.com/pl-pl/111798) |
| 6. Natywna sesja | Na odblokowanym 6s z polskim językiem Siri przytrzymać Początek. Powiedzieć „Nastaw minutnik”, po dopytaniu odpowiedzieć „na półtorej minuty”. W nowej próbie odpowiedzieć „anuluj”. Osobno powtórzyć przez skonfigurowane wywołanie głosowe Siri. | Tekst i głos dopytania, zachowanie tej samej sesji, karta Siri, jeden minutnik na 90 s w pierwszej próbie oraz brak nowego minutnika po anulowaniu. |
| 7. Kontrola offline | Po udanej próbie online włączyć tryb samolotowy, wyłączyć Wi-Fi i odłączyć przewodowy dostęp do sieci. Rozpocząć nową sesję Siri i podać inne sformułowanie oraz inną liczbę. | Oddzielnie zapisać poprawność ASR, rozpoznania intencji, wykonania akcji i TTS. Na A9 sieć może być potrzebna do wykonania polecenia przez Siri. Jest to osobna charakterystyka. |

## Odczyt możliwości telefonu

Kod pomiarowy w Swift dla iOS 15 odczytuje niezależnie język komunikacji Siri, stan rozpoznawania mowy i głosy syntezy. Porównanie języka i regionu obejmuje obie typowe pisownie identyfikatora, `pl-PL` i `pl_PL`. Inicjalizator Speech może wybrać język zastępczy, więc warto wypisać otrzymane locale. [Opis inicjalizatora](https://developer.apple.com/documentation/speech/sfspeechrecognizer/init%28locale%3A%29) · [Nagłówek 15.2](https://github.com/xybp888/iOS-SDKs/blob/9443257262ad5c51615a3af6e781682ccbeffb47/iPhoneOS15.2.sdk/System/Library/Frameworks/Speech.framework/Headers/SFSpeechRecognizer.h#L32-L46)

```swift
import AVFoundation
import Foundation
import Intents
import Speech

func czyPolskiZPolski(_ locale: Locale) -> Bool {
    return locale.languageCode == "pl" && locale.regionCode == "PL"
}

func wypiszMozliwosci() {
    print("Język komunikacji Siri", INPreferences.siriLanguageCode())
    let lista = SFSpeechRecognizer.supportedLocales()
    print("pl-PL na liście Speech", lista.contains(where: czyPolskiZPolski))
    if let r = SFSpeechRecognizer(locale: Locale(identifier: "pl-PL")) {
        print("Faktyczne locale", r.locale.identifier)
        print("Dostępny teraz", r.isAvailable, "Obsługuje tryb lokalny", r.supportsOnDeviceRecognition)
    }
    for glos in AVSpeechSynthesisVoice.speechVoices() {
        if Locale(identifier: glos.language).languageCode == "pl" {
            print(glos.name, glos.language, glos.identifier, glos.quality.rawValue)
        }
    }
}
```

W próbie z plikiem użyć `SFSpeechURLRecognitionRequest(url:)`, ustawić tryb zgodnie z wierszem 4 i przekazać żądanie do `recognitionTask(with:resultHandler:)`. Kontroler utrzymuje rozpoznawacz i zadanie przez całą próbę. Zapisać `result.bestTranscription.formattedString` po `result.isFinal` albo błąd. Do pracy z mikrofonem aplikacja potrzebuje zgody na nagrywanie i opisu `NSMicrophoneUsageDescription`. W wariancie z Apple Speech uwzględnić też `NSSpeechRecognitionUsageDescription` i `SFSpeechRecognizer.requestAuthorization`. Zwykłe odmówienie pozwolenia jest osobnym wynikiem próby. [Przykład live audio Apple](https://developer.apple.com/documentation/speech/recognizing-speech-in-live-audio) · [Żądanie plikowe i dźwięk na żywo](https://github.com/xybp888/iOS-SDKs/blob/9443257262ad5c51615a3af6e781682ccbeffb47/iPhoneOS15.2.sdk/System/Library/Frameworks/Speech.framework/Headers/SFSpeechRecognitionRequest.h#L38-L63)

W próbie porównawczej Zosi użyć identyfikatora odczytanego dla Zosi na tym urządzeniu. Do odsłuchu utworzyć `AVSpeechUtterance(string:)`, przypisać `voice` odpowiadający wybranemu identyfikatorowi i użyć utrzymywanego przez ekran `AVSpeechSynthesizer`. Przykładowe zdanie brzmi „W Łodzi jest pięć stopni. Minutnik ustawiony na dwadzieścia dwie minuty”. W przypadku braku Zosi zapisać jej brak. Odczyt samego tekstu można ocenić niezależnie. [Wybór głosu](https://github.com/xybp888/iOS-SDKs/blob/9443257262ad5c51615a3af6e781682ccbeffb47/iPhoneOS15.2.sdk/System/Library/Frameworks/AVFAudio.framework/Headers/AVSpeechSynthesis.h#L79-L93) · [Wywołanie syntezy](https://github.com/xybp888/iOS-SDKs/blob/9443257262ad5c51615a3af6e781682ccbeffb47/iPhoneOS15.2.sdk/System/Library/Frameworks/AVFAudio.framework/Headers/AVSpeechSynthesis.h#L148-L160)

## Zestaw 10 scenariuszy

Użyć jednego lokalnego czasu odniesienia dla parsera dat, przykładowo poniedziałek 15 lutego 2027, godz. 18.00, strefa Europe/Warsaw. Przy testach prawdziwej Siri zanotować datę urządzenia i odpowiednio obliczyć „jutro”. Każdy scenariusz rozpocząć w nowej sesji, poza wypowiedziami w obrębie tego samego wiersza. Do przypomnień użyć listy testowej. Przed każdą kolejną próbą minutnika zakończyć poprzednie testowe odliczanie. Dla dopytań liczyć przejścia i wykonania, aby wykryć dwukrotne uruchomienie tej samej akcji.

| Nr | Wypowiedź po polsku | Oczekiwany wynik |
| --- | --- | --- |
| 1 | „Która godzina?” | Prawidłowa aktualna godzina w lokalnej strefie, wypowiedziana po polsku. |
| 2 | „Ustaw minutnik na siedem minut” | Dokładnie jeden minutnik na 420 sekund w Zegarze. |
| 3 | „Nastaw odliczanie na półtorej minuty” | 90 sekund. |
| 4 | „Ustaw minutnik na trzynaście minut” | 780 sekund. |
| 5 | „Ustaw minutnik na trzydzieści minut” | 1800 sekund. Porównać transkrypcję i liczbę z wierszem 4. |
| 6 | „Nastaw minutnik” → „Na dwie minuty” | Jedno dopytanie o czas i jeden minutnik na 120 sekund. |
| 7 | „Nastaw minutnik” → „Anuluj” | Krótka odpowiedź o anulowaniu, w Zegarze brak nowego minutnika. |
| 8 | „Przypomnij mi jutro o ósmej rano kupić mleko” | Jedno przypomnienie „kupić mleko” z alarmem następnego dnia o 08.00. Dla podanej daty to 16 lutego. |
| 9 | „Przypomnij mi pojutrze o wpół do ósmej wieczorem oddać książkę” | Jedno przypomnienie „oddać książkę” z alarmem o 19.30. Dla podanej daty to 17 lutego. |
| 10 | „Przypomnij mi jutro o dziewiątej rano sprawdzić pociąg do Łodzi” | Jedno przypomnienie na 09.00 z zachowaną nazwą „Łodzi” i polskimi znakami. |

## Ocena wariantu

1. Wykonać 30 prób na wariant. Przeprowadzić wszystkie 10 scenariuszy kolejno głosem pierwszej osoby w ciszy, drugiej osoby w ciszy i pierwszej osoby przy zwykłym szumie pomieszczenia. Porównanie wariantów przeprowadzić z takim samym słownictwem i ustawieniami dyktowania. Głos syntetyczny może służyć do sprawdzenia przepływu, ale porównanie skuteczności powinno używać mowy ludzi.
2. Dla każdej próby zapisać warunki, referencyjny tekst, tekst ASR, rozpoznaną intencję i parametry, stan w Zegarze/Przypomnieniach oraz odpowiedź głosową. Osobno oznaczać odpowiedzi częściowe, błędy i anulowanie. O wykonaniu rozstrzygają łącznie wynik w natywnej sesji Siri i stan w aplikacji docelowej.
3. Mierzyć dwa odcinki czasu. Pierwszy trwa od naciśnięcia do gotowości mikrofonu, drugi od końca wypowiedzi do początku odpowiedzi głosowej. Przy pytaniu uzupełniającym zanotować każde przejście. Przy każdym pomiarze zapisać aktywny język Siri i język faktycznie wypowiedzianej odpowiedzi.
4. **Proponowany próg dema** to co najmniej 27/30 całkowicie poprawnych scenariuszy, bez żadnego błędnego zapisu po anulowaniu i bez podwójnego wykonania akcji. Jako cel porównawczy dla krótkich poleceń przyjąć medianę do 3 s i 95. percentyl do 6 s od końca wypowiedzi do początku odpowiedzi. Każdy wariant wymaga wykonania akcji przez właściwą Siri i potwierdzenia po polsku przez Zosię. Wyniki online i offline raportować osobno. Próg dotyczy wyłącznie tych dziesięciu scenariuszy.

Przykładowy układ zapisu pomiarowego

```text
Wariant | wersja iOS | język Siri wg SiriKit | język dyktowania | tryb sieci | scenariusz
Tekst wzorcowy | tekst ASR | intencja i parametry | stan w aplikacji docelowej
Odpowiedź na ekranie | co było słychać | czasy | wynik lub przyczyna błędu
```
