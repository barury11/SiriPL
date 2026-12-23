# Próby na iPhonie 6s

**Pomiary czekają na fizycznego iPhone’a 6s.** Tabele podają procedurę i wyniki oczekiwane dla każdego planu.

<a name="proby-kontrolne"></a>
## Próby kontrolne

Zanotować model, pełną wersję i numer kompilacji iOS, wariant jailbreaka, język Siri i język dyktowania. Dla każdej próby zapisać osobno stan internetu, sposób wywołania, stan blokady i źródło dźwięku. W pierwszej serii używać mikrofonu i głośnika telefonu.

| Próba | Czynność | Co zapisać |
| --- | --- | --- |
| 1. Natywna Siri | Online, na odblokowanym 6s z Siri ustawioną na angielski, przytrzymać Początek. Powiedzieć „Start a seven-minute timer”. Otworzyć Zegar. | Czy licznik ruszył od 7 minut, co dokładnie pokazała i powiedziała Siri. Gdy angielska kontrola zawodzi, wynik polskiej próby tej usługi jest nierozstrzygający. |
| 2. Rozumienie niezależne od mikrofonu | W menu **Ustawienia → Dostępność → Siri** włączyć „Napisz do Siri”. Osobno wpisać angielskie i polskie polecenie tego samego minutnika. Przed każdą próbą zatrzymać poprzedni minutnik. Powtórzyć dla godziny i przypomnienia. | Język wpisanego tekstu, odczytana odpowiedź i rzeczywisty efekt. Sugestię wyszukania w sieci liczyć jako brak wykonania zadania. [Instrukcja Apple dla iOS 15](https://support.apple.com/pl-pl/guide/iphone/iphaff1d606/15.0/ios/15.0) |
| 3. Polskie dyktowanie | W Notatkach wybrać polską klawiaturę, podyktować „minutnik na półtorej minuty”. Powtórzyć identyczne zdanie w Skrótach przez akcję dyktowania z wybranym polskim. | Dokładne obie transkrypcje, ewentualny błąd lub konieczność otwarcia aplikacji. To dwa osobne punkty wejścia. |
| 4. Speech w aplikacji | Tę samą krótką próbkę audio `pl-PL` podać online z `requiresOnDeviceRecognition = false`. Powtórzyć online z `true` i w trybie samolotowym z `true`, po wyłączeniu Wi-Fi i danych. W razie braku wsparcia zapisać przyczynę. | Rzeczywiste locale, obie flagi dostępności i ostateczny tekst albo błąd. Wartość `false` jedynie zezwala na sieć. Wynik przy `true` i bez połączenia potwierdza lokalne wykonanie. [SDK 15.2](https://github.com/xybp888/iOS-SDKs/blob/9443257262ad5c51615a3af6e781682ccbeffb47/iPhoneOS15.2.sdk/System/Library/Frameworks/Speech.framework/Headers/SFSpeechRecognitionRequest.h#L29-L34) · [WWDC19](https://developer.apple.com/videos/play/wwdc2019/256/) |
| 5. Polski TTS | Wyliczyć głosy, odsłuchać każdy dostępny głos PL na tym samym zdaniu. Gdy brakuje wybranej Zosi lub Ewy, sprawdzić w Dostępności, czy można ją pobrać. Po pobraniu ponownie wyliczyć głosy i powtórzyć odsłuch bez sieci. | `language`, `name`, `identifier`, `quality`, czy dźwięk jest słyszalny z głośnika i czy polskie słowa są zrozumiałe. [Pobieranie głosów](https://support.apple.com/pl-pl/111798) |
| 6. Wejście z jailbreaka | Tym samym przyciskiem dwukrotnie uruchomić pusty ekran próby, następnie interakcję z mikrofonem. Powtórzyć po zwykłym odblokowaniu. Anulować w trakcie nasłuchu i spróbować ponownie. | Liczba wywołań przypadająca na jedno naciśnięcie, moment uzyskania mikrofonu i powrót dźwięku po anulowaniu. |
| 7. Kontrola offline | Po załadowaniu głosu i modelu włączyć tryb samolotowy, wyłączyć Wi-Fi, odłączyć przewodowy dostęp do sieci. Uruchomić aplikację ponownie i podać nowe sformułowanie oraz inną liczbę. | Oddzielnie zapisać poprawność ASR, rozpoznania intencji, wykonania akcji i TTS. Pozwala odróżnić np. lokalne rozpoznanie od braku działania akcji Zegara. |

## Odczyt możliwości telefonu

Fragment Swift do uruchomienia we własnej aplikacji iOS 15. Porównanie języka i regionu obejmuje obie typowe pisownie identyfikatora, `pl-PL` i `pl_PL`. Inicjalizator Speech może wybrać język zastępczy, więc warto wypisać otrzymane locale. [Opis inicjalizatora](https://developer.apple.com/documentation/speech/sfspeechrecognizer/init%28locale%3A%29) · [Nagłówek 15.2](https://github.com/xybp888/iOS-SDKs/blob/9443257262ad5c51615a3af6e781682ccbeffb47/iPhoneOS15.2.sdk/System/Library/Frameworks/Speech.framework/Headers/SFSpeechRecognizer.h#L32-L46)

```swift
import AVFoundation
import Foundation
import Speech

func czyPolskiZPolski(_ locale: Locale) -> Bool {
    return locale.languageCode == "pl" && locale.regionCode == "PL"
}

func wypiszMozliwosci() {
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

Do odsłuchu utworzyć `AVSpeechUtterance(string:)`, przypisać `voice` odpowiadający wybranemu identyfikatorowi i użyć utrzymywanego przez ekran `AVSpeechSynthesizer`. Przykładowe zdanie brzmi „W Łodzi jest pięć stopni. Minutnik ustawiony na dwadzieścia dwie minuty”. W razie braku głosu PL zapisać „tylko tekst” i sprawdzić pobranie głosu. [Wybór głosu](https://github.com/xybp888/iOS-SDKs/blob/9443257262ad5c51615a3af6e781682ccbeffb47/iPhoneOS15.2.sdk/System/Library/Frameworks/AVFAudio.framework/Headers/AVSpeechSynthesis.h#L79-L93) · [Wywołanie syntezy](https://github.com/xybp888/iOS-SDKs/blob/9443257262ad5c51615a3af6e781682ccbeffb47/iPhoneOS15.2.sdk/System/Library/Frameworks/AVFAudio.framework/Headers/AVSpeechSynthesis.h#L148-L160)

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

1. Wykonać 30 prób na wariant. Przeprowadzić wszystkie 10 scenariuszy kolejno głosem pierwszej osoby w ciszy, drugiej osoby w ciszy i pierwszej osoby przy zwykłym szumie pomieszczenia. Do porównania silników ASR wykorzystać te same próbki. Głos syntetyczny może służyć do sprawdzenia przepływu, ale porównanie skuteczności powinno używać mowy ludzi.
2. Dla każdej próby zapisać warunki, referencyjny tekst, tekst ASR, rozpoznaną intencję i parametry, stan w Zegarze/Przypomnieniach oraz odpowiedź głosową. Osobno oznaczać odpowiedzi częściowe, brak callbacku, błąd lub anulowanie. Przy pustym wyniku skrótu o wykonaniu rozstrzyga stan w aplikacji docelowej.
3. Mierzyć dwa odcinki czasu. Pierwszy trwa od naciśnięcia do gotowości mikrofonu, drugi od końca wypowiedzi do początku odpowiedzi głosowej. Przy pytaniu uzupełniającym zanotować każde przejście. Dla C zapisać też czas ładowania modelu, szczyt pamięci procesu, stan termiczny po serii i stosunek czasu obliczeń ASR do czasu nagrania (RTF). Wartość RTF poniżej 1 oznacza obliczenia szybsze niż czas trwania klipu.
4. **Proponowany próg dema** to co najmniej 27/30 całkowicie poprawnych scenariuszy, bez żadnego błędnego zapisu po anulowaniu i bez podwójnego wykonania akcji. Jako cel porównawczy dla krótkich poleceń przyjąć medianę do 3 s i 95. percentyl do 6 s od końca wypowiedzi do początku odpowiedzi. Wyniki online i offline, z zimnym i rozgrzanym modelem, raportować oddzielnie. W A dodatkowo potwierdzić wykonanie przez właściwą Siri, w C pełną serię bez sieci.

Przykładowy układ zapisu pomiarowego

```text
Wariant | wersja iOS | tryb sieci | zimny/ciepły start | scenariusz
Tekst wzorcowy | tekst ASR | intencja i parametry | stan w aplikacji docelowej
Odpowiedź na ekranie | co było słychać | czasy | wynik lub przyczyna błędu
```
