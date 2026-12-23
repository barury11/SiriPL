**Alpha.5 przywraca język Siri po teście alpha.4.** Na iPhonie 6s z Dopamine zainstaluj paczkę z końcówką `rootless.deb` jako aktualizację w Sileo. Wariant `rootful.deb` jest przeznaczony dla jailbreaków rootful.

1. Po instalacji odśwież SpringBoard. Zamknij Ustawienia w przełączniku aplikacji i otwórz je ponownie. Samo otwarcie Ustawień uruchamia próbę przywrócenia.
2. Jeśli alpha.4 zapisała poprzedni język, a w kluczu sesji nadal jest polski, aktualizacja przywraca zachowaną wartość. Potwierdzenie języka przez Siri pozwala zamknąć operację. Nowszy wybór użytkownika ma pierwszeństwo.
3. Otwórz **Siri i wyszukiwanie**. Jeśli chcesz sprawdzić wynik, stuknij **SiriPL** w tym głównym widoku. W raportowanym przypadku poprzednim językiem był `en-US`.
4. Sprawdź, czy wróciły pozycje języka i głosu oraz czy przytrzymanie przycisku Początek wywołuje Siri. Jeśli ustawienie wywoływania Siri przyciskiem jest wyłączone, możesz włączyć je ręcznie. Jeżeli problem trwa, podaj odczyty panelu i wersję iOS.

Alpha.5 działa wyłącznie w Ustawieniach. Eksperymentalny wybór polskiego i ustawianie Zosi zostały wycofane z paczki po zgłoszeniu, że Siri przestała się uruchamiać. Gdy odzyskasz działającą Siri, możesz usunąć SiriPL w Sileo.
