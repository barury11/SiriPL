# SiriPL

SiriPL ma dodać **Polski (`pl-PL`)** do listy języków klasycznej Siri na iOS 15. Docelowo na iPhonie 6s wybierasz polski w ustawieniach Siri i przytrzymujesz przycisk Początek. Siri ma wtedy używać polskiego dyktowania, prowadzić rozmowę w jednej sesji i odpowiadać głosem **Zosi**. Poniżej opisano zakres pierwszej paczki.

**Pierwszy sprawdzian** to rozmowa „Nastaw minutnik” → „Na jak długo?” → „Na półtorej minuty”. Efektem ma być jeden 90-sekundowy minutnik w Zegarze, karta Siri i potwierdzenie Zosi po polsku. Osobną próbą jest wywołanie Siri głosem przy wybranym języku polskim. Zakres docelowy wyznaczają funkcje Siri działające w oficjalnie obsługiwanym języku na tym samym telefonie.

## Aktualna paczka dla iOS 15

**Alpha.6 obsługuje polskie polecenia w polu angielskiej Siri.** Po przywróceniu działania Siri po angielsku na 6s nowy tryb zachowuje jej działającą konfigurację. Mikrofon polskiej klawiatury dostarcza tekst, a SiriPL rozpoznaje m.in. minutnik, pytania o czas, datę i pogodę. Oryginalna Siri otrzymuje angielską komendę, wykonuje akcję i obsługuje kartę wyniku. W tej wersji jej odpowiedzi i zwykły mikrofon nadal używają ustawionego języka angielskiego. [Instalacja i przykłady](packaging/release.md) · [Wydanie alpha.6](https://github.com/barury11/SiriPL/releases/tag/v0.1.0-alpha.6)

## Archiwalna alpha.4

Kod pierwszego wydania jest w [Sources](Sources). Wersję i gotowe paczki można sprawdzić w [GitHub Releases](https://github.com/barury11/SiriPL/releases). Dla Dopamine na iPhonie 6s właściwa jest paczka **rootless**. [Przebieg prób na urządzeniu](badania/proby-iphone.md)

| Element | Zakres próby w alpha.4 |
| --- | --- |
| Wybór języka | Uzupełnia wartości i podpisy w systemowym selektorze języka Siri. iOS obsługuje dotknięcie wiersza, potwierdzenie i zapis. Panel SiriPL pokazuje oddzielnie preferencję telefonu i wynik `INPreferences.siriLanguageCode`. Na iPhonie 6s w próbie alpha.3 oba odczyty dały `en-US` zaraz po zapisie i po dwóch sekundach. Alpha.4 sprawdza istniejący klucz `Session Language` w `com.apple.assistant.backedup`. Zmienia go na życzenie po sprawdzeniu zgodności odczytów i umożliwia przywrócenie poprzedniej wartości. Przyjęcie polskiego przez Siri wymaga próby na urządzeniu. |
| Mowa na wejściu | W polu „Napisz do Siri” preferuje włączoną klawiaturę polską, jeśli Siri używa zwykłego pola tekstowego UIKit i system potwierdził polski język. Mikrofon tej klawiatury należy do dyktowania iOS. Ścieżka używana po przytrzymaniu Początku zależy od obsługi locale przez Siri. |
| Interpretacja i wykonanie | W polu Siri mała polska gramatyka sprowadza m.in. „nastaw odliczanie na półtorej minuty” do „Ustaw minutnik na 90 sekund”. Przekazuje wynik jako pojedynczą polską wypowiedź w bieżącej sesji. Za przyjęcie polecenia, dopytanie i wykonanie w Zegarze odpowiada Siri. Te etapy wymagają sprawdzenia na 6s. |
| Mowa na wyjściu | Wybiera zainstalowaną Zosię, pozwala odsłuchać ją w Ustawieniach i próbuje zapisać zgodny obiekt głosu w Siri. W polskiej sesji lokalizuje wybrane teksty minutnika. W zgodnych żądaniach VoiceServices w interfejsie Siri dobiera parametry rzeczywistego zasobu głosu i zachowuje systemową kolejkę odtwarzania. |

Jeżeli system nie zachowa Zosi w preferencjach, alpha.2 próbuje wykorzystać gotowy zasób tego głosu bezpośrednio w polskiej wypowiedzi Siri. Zachowuje jej kolejkę audio i odróżnia zwykły tekst od sformatowanej wypowiedzi.

Kompilacja używa Clanga z Xcode i określonej rewizji Logos. Testy na macOS obejmują wartości listy języków, polskie czasy, odmianę jednostek oraz dobór głosu także dla odpowiedzi z osobnym polem wypowiedzi. Pakowanie na Linuksie sprawdza metadane `.deb`, układ katalogów i identyczność biblioteki po rozpakowaniu. [Konfiguracja kompilacji](.github/workflows/release.yml) · [Testy](Tests/PolishTests.m)

## Co już wiadomo

- Apple wymienia polski dla dyktowania na 6s. W publicznym API można osobno odczytać język ustawiony dla Siri, języki rozpoznawania mowy i głosy dostępne dla syntezatora. [Specyfikacja iPhone’a 6s](https://support.apple.com/pl-pl/111952) · [Język Siri w SDK 15.2](https://github.com/xybp888/iOS-SDKs/blob/9443257262ad5c51615a3af6e781682ccbeffb47/iPhoneOS15.2.sdk/System/Library/Frameworks/Intents.framework/Headers/INPreferences.h#L12-L17) · [Języki Speech](https://developer.apple.com/documentation/speech/sfspeechrecognizer/supportedlocales%28%29)
- Do potwierdzenia na urządzeniu pozostaje interpretacja polskiej wypowiedzi przez oryginalną Siri i wypowiedzenie jej rzeczywistej odpowiedzi głosem Zosi. W przejrzanych źródłach brak potwierdzonego sposobu rejestrowania kompletnego nowego języka Siri na iOS 15.
- Kod tweaka, kompilację i poprawki przygotowuje Codex. Właściciel określa, jak ma się zachowywać produkt. [Ustalenia projektu](AGENTS.md)

## Badanie

- [Jak Siri przetwarza mowę, polecenia i odpowiedzi](badania/architektura-ios15.md)
- [Mapa kodu z odnośnikami do konkretnych linii](badania/mapa-kodu.md)
- [Trzy sposoby integracji polskiego z jedną systemową Siri](badania/plany.md)
- [Próby języka, Zosi i natywnych akcji na iPhonie 6s](badania/proby-iphone.md)

Źródła opisują SDK 15.2 i rekonstrukcję interfejsów 15.3.1. Efekt na fizycznym iPhonie, w tym działanie konkretnej kompilacji 15.8.x, pozostaje do potwierdzenia.
