# Polski jako język systemowej Siri

W każdym wariancie użytkownik wybiera **Polski** obok innych języków Siri. Przycisk Początek rozpoczyna zwykłą sesję. Polskie dyktowanie dostarcza słowa, oryginalna Siri obsługuje akcję i kolejne tury rozmowy, a Zosia wypowiada polski wynik. Poniższe hipotezy różnią się sposobem, w jaki Siri uzyska znaczenie wypowiedzi. Żadna nie ma jeszcze potwierdzenia na iPhonie 6s.

## Trzy rzeczy do sprawdzenia oddzielnie

| Pytanie | Dowód |
| --- | --- |
| Jaki język wybrano dla Siri? | Po wybraniu „Polski” ponowne otwarcie ustawień pokazuje tę samą opcję. `INPreferences.siriLanguageCode()` raportuje polski jako język Siri także wtedy, gdy klawiatura ma ustawiony angielski. Zapisać surowy identyfikator z opcjonalnym regionem. [Dokumentacja Apple](https://developer.apple.com/documentation/intents/inpreferences/sirilanguagecode%28%29) · [SDK 15.2](https://github.com/xybp888/iOS-SDKs/blob/9443257262ad5c51615a3af6e781682ccbeffb47/iPhoneOS15.2.sdk/System/Library/Frameworks/Intents.framework/Headers/INPreferences.h#L12-L17) |
| Czy Siri rozumie polskie słowa? | Po włączeniu funkcji „Napisz do Siri” wpisać polskie polecenie i sprawdzić właściwą kartę, wynik oraz dopytanie. Potem przywrócić wejście głosowe i powtórzyć rozmowę w tej samej konfiguracji językowej. Porażka przy angielskim języku Siri opisuje wyłącznie próbę z tym ustawieniem. [Instrukcja iOS 15](https://support.apple.com/pl-pl/guide/iphone/iphaff1d606/15.0/ios/15.0) |
| Kto odpowiada i co zostało wykonane? | Siri pokazuje właściwy wynik lub błąd w swojej sesji. Zosia czyta zgodną z nim odpowiedź po polsku. Próbny odsłuch Zosi potwierdza dostępność głosu. Wykonanie potwierdza stan w Zegarze albo Przypomnieniach. [Reprezentacje odpowiedzi Siri i żądania syntezy](mapa-kodu.md) |

<a name="plan-a"></a>
## Plan A. Sprawdzić polski w istniejącym mechanizmie rozumienia Siri

Pytanie badawcze brzmi, czy mechanizm używany przez iOS 15 potrafi już zinterpretować polski tekst w przynajmniej jednej domenie. Na 6s najpierw potrzebna jest działająca kontrola online w języku oficjalnie obsługiwanym przez Siri. Uzyskany w niej wynik można porównać z polskim tekstem. Próba docelowa wymaga potwierdzonego polskiego języka Siri.

Jeśli Siri przyjmie polski tekst, kolejną próbą jest ta sama akcja z polskiego dyktowania, wraz z błędem, anulowaniem i pytaniem uzupełniającym. Jeśli da się potwierdzić wyłącznie wpis w ustawieniach lub transkrypcję, interpretacja pozostaje niewykazana. Źródła iOS 15 opisują wybór języka oraz język zastępczy, a dostępność kompletnego modelu polskiego wymaga odrębnego dowodu. [Mapa kodu](mapa-kodu.md)

<a name="plan-b"></a>
## Plan B. Dostarczyć polskie zasoby dla parsera i dialogu Siri

W tym wariancie istniejący parser Apple musiałby umieć załadować dodatkowe zasoby dla `pl-PL`. Minimalny zestaw dla minutnika obejmuje polskie formy poleceń, jednostki czasu i odmiany liczebników. Dialog potrzebuje tekstu pytania o czas, potwierdzenia oraz komunikatu o błędzie. Wykonanie i stan minutnika obsługuje systemowa domena Zegara.

Pierwszy dowód byłby prosty do zaobserwowania. Zwroty „nastaw odliczanie na półtorej minuty” i „ustaw minutnik na dziewięćdziesiąt sekund” prowadzą do tego samego wyniku. Następnie Siri rozumie „na półtorej minuty” jako odpowiedź na własne dopytanie. W SDK widać komponenty do analizy języka i dialogu. Do ustalenia pozostają format i sposób przyjęcia zasobów oraz miejsce interpretacji danej domeny na A9. Jeżeli ten etap realizuje wyłącznie usługa Apple, lokalny pakiet ma wpływ jedynie na część wykonywaną przez telefon. [Komponenty w SDK 15.2](mapa-kodu.md)

<a name="plan-c"></a>
## Plan C. Napisać polską interpretację jako część tweaka

Gdy zasobów z B nie da się wykorzystać, tweak może próbować dostarczyć wyłącznie warstwę językową. Dla „nastaw odliczanie na półtorej minuty” jej wynikiem byłoby znaczenie „uruchom minutnik”, czas 90 sekund. Taka reprezentacja jest przydatna tylko wtedy, gdy oryginalna domena Siri może ją przyjąć w otwartej sesji, poprowadzić dialog i zwrócić rzeczywisty wynik. Z tego wyniku pochodzą polski tekst karty i wypowiedź Zosi.

Najpierw trzeba potwierdzić tę granicę dla jednej zwykłej akcji, jednego dopytania i jednego anulowania. Nagłówki 15.3.1 pokazują strukturę danych minutnika i reprezentację wypowiedzi. To dowód na istnienie typów. Dostępność integracji dla tweaka i zachowanie w oryginalnej sesji pozostają do sprawdzenia. Rozszerzenie gramatyki na przypomnienia miałoby sens po przejściu tego testu. [Reprezentacje minutnika i odpowiedzi](mapa-kodu.md) · [Scenariusze pomiaru](proby-iphone.md)

## Zakres pierwszego wyniku

Jeden działający minutnik potwierdzi jedną domenę. Zakres całego języka trzeba porównać z funkcjami działającymi w oficjalnie obsługiwanym języku na tym samym 6s i w tym samym regionie. Po Zegarze i Przypomnieniach porównać m.in. Kalendarz, Pogodę oraz rozróżnianie kontaktów w Telefonie i Wiadomościach. Sprawdzić nazwy własne, naturalne warianty poleceń, obsługę błędu, polską treść kart i mowy oraz przełączanie języka w obie strony. Na A9 działanie online jest częścią badania. Pomiar offline opisuje dostępność poszczególnych funkcji.

Wcześniejsze porównanie Skrótów, oddzielnego asystenta i tłumaczenia do innego języka zachowano w historii projektu. [Pierwotne badanie](https://github.com/barury11/SiriPL/blob/3f46a83ec6c9748785835d26535e67e9a2427905/badania/plany.md)
