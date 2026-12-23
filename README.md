# SiriPL

Badanie klasycznej Siri na iOS 15. Pytanie projektu brzmi, czy na iPhonie 6s można powiedzieć „Ustaw minutnik na siedem minut”, dostać prawdziwy minutnik w Zegarze i usłyszeć odpowiedź po polsku.

Apple wymienia polski wśród języków dyktowania na iPhonie 6s. Na liście języków Siri polskiego brakuje. W tej generacji systemu lokalne przetwarzanie mowy przez samą Siri wymaga A12 i pobranych modeli. Publiczny framework Speech może wykonywać rozpoznawanie lokalne już na A9 dla wybranych języków. Dostępność `pl-PL` offline i lista zainstalowanych głosów wymagają pomiaru na konkretnym 6s. [Specyfikacja iPhone’a 6s](https://support.apple.com/pl-pl/111952) · [iOS 15, przypis 6](https://www.apple.com/newsroom/2021/09/ios-15-is-available-today/) · [WWDC19, Speech](https://developer.apple.com/videos/play/wwdc2019/256/)

| Plan | Kto rozumie polecenie i wykonuje akcję | Co rozstrzyga o powodzeniu |
| --- | --- | --- |
| A · Polska warstwa wokół systemowej Siri | SiriPL rozpoznaje polską wypowiedź i przekłada ją na obsługiwany język. Właściwa Siri interpretuje żądanie i wykonuje akcję. | Czy na iOS 15 można w tej samej sesji przekazać tekst, odebrać faktyczny wynik i wypowiedzieć go po polsku? |
| B · Siri i Skróty | Siri uruchamia nazwany skrót albo użytkownik wywołuje go gestem jailbreaka. Skrót odbiera polskie polecenie, wybiera akcję systemową i odczytuje wynik. | Czy polskie dyktowanie, akcja i polski głos działają kolejno po jednym wywołaniu? |
| C · Polski asystent na urządzeniu | Przycisk z jailbreaka otwiera SiriPL. Lokalny model rozpoznaje polski, aplikacja prowadzi rozmowę i korzysta z usług iOS. | Czy pełna interakcja działa bez sieci, z akceptowalnym opóźnieniem na A9? |

- [Architektura Siri, modele i zasoby językowe](badania/architektura-ios15.md)
- [Mapa kodu z odnośnikami do konkretnych linii](badania/mapa-kodu.md)
- [Plany A, B i C, ich zakres i próby rozstrzygające](badania/plany.md)
- [Protokół prób na iPhonie 6s i polskie polecenia porównawcze](badania/proby-iphone.md)

Stan na 23 grudnia 2026 r. Ustalenia pochodzą z dokumentacji Apple, SDK 15.2, rekonstrukcji interfejsów 15.3.1 i kodu społeczności. Repozytorium zawiera badanie i projekt eksperymentów. Wyniki z fizycznego 6s oraz wybór wariantu pozostają otwarte.
