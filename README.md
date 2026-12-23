# SiriPL

SiriPL ma dodać **Polski (`pl-PL`)** do listy języków klasycznej Siri na iOS 15. Na iPhonie 6s wybierasz polski w ustawieniach Siri i przytrzymujesz przycisk Początek tak jak zwykle. Polskie dyktowanie iOS rozpoznaje wypowiedź, Siri prowadzi rozmowę i wykonuje polecenie, a systemowy głos **Zosia** czyta polską odpowiedź. Karta wyniku, dopytania i anulowanie należą do tej samej sesji.

**Pierwszy sprawdzian** to rozmowa „Nastaw minutnik” → „Na jak długo?” → „Na półtorej minuty”. Efektem ma być jeden 90-sekundowy minutnik w Zegarze, karta Siri i potwierdzenie Zosi po polsku. Osobną próbą jest wywołanie Siri głosem przy wybranym języku polskim. Zakres docelowy wyznaczają funkcje Siri działające w oficjalnie obsługiwanym języku na tym samym telefonie.

## Co już wiadomo

- Apple wymienia polski dla dyktowania na 6s. W publicznym API można osobno odczytać język ustawiony dla Siri, języki rozpoznawania mowy i głosy dostępne dla syntezatora. [Specyfikacja iPhone’a 6s](https://support.apple.com/pl-pl/111952) · [Język Siri w SDK 15.2](https://github.com/xybp888/iOS-SDKs/blob/9443257262ad5c51615a3af6e781682ccbeffb47/iPhoneOS15.2.sdk/System/Library/Frameworks/Intents.framework/Headers/INPreferences.h#L12-L17) · [Języki Speech](https://developer.apple.com/documentation/speech/sfspeechrecognizer/supportedlocales%28%29)
- Do potwierdzenia na urządzeniu pozostaje interpretacja polskiej wypowiedzi przez oryginalną Siri i wypowiedzenie jej rzeczywistej odpowiedzi głosem Zosi. W przejrzanych źródłach brak potwierdzonego sposobu rejestrowania kompletnego nowego języka Siri na iOS 15.
- Kod tweaka, kompilację i poprawki przygotowuje Codex. Właściciel określa, jak ma się zachowywać produkt. [Ustalenia projektu](AGENTS.md)

## Badanie

- [Jak Siri przetwarza mowę, polecenia i odpowiedzi](badania/architektura-ios15.md)
- [Mapa kodu z odnośnikami do konkretnych linii](badania/mapa-kodu.md)
- [Trzy sposoby integracji polskiego z jedną systemową Siri](badania/plany.md)
- [Próby języka, Zosi i natywnych akcji na iPhonie 6s](badania/proby-iphone.md)

Etap badawczy. Weryfikacja obejmuje dokumentację Apple, SDK 15.2 i rekonstrukcję interfejsów 15.3.1. Działanie gotowego tweaka na fizycznym iPhonie pozostaje do potwierdzenia.
