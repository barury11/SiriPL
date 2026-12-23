**Dla iPhone’a 6s na iOS 15 z Dopamine pobierz plik z końcówką `rootless.deb` i otwórz go w Sileo.** Plik `rootful.deb` jest przeznaczony dla urządzeń ze środowiskiem rootful. Po instalacji odśwież SpringBoard i otwórz ponownie Ustawienia.

1. W **Ustawienia → Siri i wyszukiwanie → Język** poszukaj **Polski**. Wybierz go, zaakceptuj zwykły komunikat systemowy, wróć na poprzedni ekran i otwórz listę ponownie. Przycisk **SiriPL** pokazuje język odczytany z Siri i głosy dostępne na urządzeniu. Jeżeli wiersza „Polski” brakuje, spróbuj **SiriPL → Wybierz polski**. Ta opcja używa tej samej systemowej operacji zapisu.
2. **Posłuchaj Zosi** odtwarza próbkę. **Ustaw Zosię w Siri** próbuje zapisać ten głos w ustawieniach Siri i sprawdza odpowiedź systemu. Głosy do pobrania znajdziesz w **Dostępność → Zawartość mówiona → Głosy → Polski**. Nazwa „Zosia” obok próbki i zapisany głos Siri to dwa osobne wyniki.
3. Na odblokowanym iPhonie połączonym z internetem przytrzymaj Początek i powiedz „Ustaw minutnik na 90 sekund”. Sprawdź transkrypcję na ekranie Siri, język karty i głosu oraz czas w Zegarze. Odczekaj lub anuluj ten minutnik przed następną próbą.
4. Jeśli Siri źle zapisze słowa, włącz **Dostępność → Siri → Napisz do Siri**. W tej samej Siri wpisz polecenie albo użyj mikrofonu polskiej klawiatury, jeśli iOS go udostępnia. Spróbuj również rozmowy „Nastaw minutnik” → „Na półtorej minuty”.

Gramatyka w polu tekstowym Siri zapisuje „nastaw odliczanie na półtorej minuty” jako „Ustaw minutnik na 90 sekund”. Nieznany tekst, np. polecenie z nazwą minutnika, przekazuje w całości. Pakiet zawiera polskie odpowiedniki wybranych komunikatów minutnika i dla zgodnego żądania syntezy korzysta z istniejącego odtwarzania Siri. Usługa Apple na iOS 15 może odrzucić język albo polecenie. Bezpośrednie dyktowanie po przytrzymaniu Początku, aktywacja głosowa, dopytania, rzeczywisty głos odpowiedzi i wykonanie w Zegarze wymagają weryfikacji na telefonie.

W alpha.2, jeżeli Siri nie zapisze Zosi jako stałego głosu, tweak szuka jej zainstalowanego zasobu również przy polskiej odpowiedzi. Obsługuje zwykły tekst i osobne pole wypowiedzi w VoiceServices. Zgodność słów i parametrów głosu sprawdzają testy na obiektach zastępczych. Odsłuch prawdziwej odpowiedzi wymaga sesji na telefonie.

Żeby cofnąć zmianę, wybierz poprzedni język w tym samym menu, usuń SiriPL w Sileo i odśwież SpringBoard.
