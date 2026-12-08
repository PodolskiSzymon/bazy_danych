"""Przepływ danych – widok „Przepływ” na stronie organizmy.html: droga danych krok po kroku.

Każdy krok: który program działa (klucze z mapy warstw, narzedzia/data.py), co się dzieje, przykład (ta sama historia
co w opisach: Przykład Logistyka), co czyta z wcześniejszych kroków, które tabele zapisuje, jakich list wartości używa
i co przekazuje dalej. Każda tabela modelu jest w dokładnie jednym kroku (w „tabele” albo w „slowniki”) – generator
to sprawdza. Zadanie tabeli (jedno zdanie) generator bierze z modelu (organizmy.py), a nazwę po polsku z opisów.
"""

CZESCI = [
    ("A", "Przygotowanie – zanim popłyną dane"),
    ("B", "Odbiór danych"),
    ("C", "Kto publikuje: konto i firma"),
    ("D", "Co publikuje: ogłoszenie"),
    ("E", "Co spotkało kandydata"),
    ("F", "Ocena firmy i publikacja"),
    ("G", "Gdy ktoś się nie zgadza albo pyta"),
    ("H", "Przez cały czas: zaplecze"),
]

PRZEPLYW_WSTEP = (
    "Ta strona prowadzi drogą danych: od platformy, która przysyła dane, przez konto i firmę, ogłoszenie i kandydata, "
    "do oceny firmy, odwołań i zaplecza. Przy każdym kroku jest program, który go wykonuje, tabele, które czyta z "
    "wcześniejszych kroków, tabele, które zapisuje (z jednym zdaniem o zadaniu każdej), i to, co przekazuje dalej. "
    "Przykład w każdym kroku to ta sama historia firmy Przykład Logistyka, którą znasz z opisów organizmów."
)


def krok(nr, czesc, tytul, programy, opis, przyklad, czyta, tabele, slowniki, dalej):
    return {"nr": nr, "part": czesc, "title": tytul, "programs": programy, "text": opis, "example": przyklad,
            "reads": czyta, "tables": tabele, "dicts": slowniki, "next": dalej}


KROKI = [
    # ───────────── A. Przygotowanie ─────────────
    krok(1, "A", "Platforma i umowa z nią", ["edytor-ustawien"],
         "Zanim dostaniemy jakiekolwiek dane, zapisujemy, skąd będą przychodzić: platformę (serwis z ofertami pracy), "
         "jej rodzaje, adresy stron, kraje, w których działa, i etapy umowy z nią. Platformy dopisuje administrator w "
         "panelu ustawień. Każdą daną w bazie da się potem połączyć z platformą, z której przyszła.",
         "pracuj.pl to portal z ofertami pracy (adresy pracuj.pl i it.pracuj.pl, Polska), a OLX – serwis ogłoszeń "
         "drobnych i portal z ofertami w trzech krajach. Umowa z pracuj.pl przechodzi przez negocjacje i pilotaż do "
         "etapu „Aktywna”.",
         [], ["SourcePlatform", "PlatformClassification", "PlatformDomain", "PlatformMarket", "PartnerAgreement"],
         ["PlatformType", "AgreementStatus", "Country"],
         "Numer platformy (`SourcePlatformKey`) – przy nim zapisujemy API, konta firm i ich ogłoszenia."),
    krok(2, "A", "Kanał danych: API, wersje, endpointy i pola", ["edytor-ustawien", "kontroler-kluczy-api"],
         "Opisujemy, jak platforma przekazuje dane: jakim API (rodzaj, format, zabezpieczenie, kierunek), w której "
         "wersji, pod jakim adresem (testowym i produkcyjnym), którymi endpointami i jakie pola zwraca każda odpowiedź. "
         "Na końcu przypisujemy pola platformy do naszych nazw, żeby dalsze kroki nie zależały od tego, jak dana "
         "platforma nazywa dane.",
         "„Partner API” pracuj.pl: REST, JSON, klucz API, wersja v2. Endpoint GET /v2/jobs zwraca pole salary.from, "
         "które przypisujemy do naszej nazwy „Wynagrodzenie od” – tak samo jak pole wynagrodzenie_min z OLX.",
         ["SourcePlatform"],
         ["PlatformAPI", "APIVersion", "APIEnvironment", "APIEndpoint", "EndpointResponse", "EndpointData",
          "CanonicalField", "FieldMapping"],
         ["APIType", "DataFormat", "AuthMethod", "APIDirection", "EnvironmentType", "HTTPMethod", "DataSubject",
          "FieldDataType"],
         "Endpoint i środowisko, z których program pobiera dane, oraz przepis, jak czytać pola."),
    krok(3, "A", "Role, programy i ustawienia", ["edytor-ustawien"],
         "Nadajemy role kontom zespołu (same konta są w tej samej tabeli co konta użytkowników nakładki – krok 11), "
         "wpisujemy nasze programy (każdy ma własne konto w bazie), ustawienia systemu (progi, terminy, limity) z "
         "wartościami startowymi i harmonogram, według którego programy się uruchamiają.",
         "Anna Nowak dostaje rolę „Moderator”, a Tomasz Lewandowski – „Administrator”. Ustawienie „Dni od aplikacji do "
         "przypomnienia” ma wartość 30. Importer ogłoszeń ma harmonogram „co godzinę”.",
         [], ["UserRole", "SystemProgram", "SystemParameter", "ParameterValue", "JobSchedule"], ["Role"],
         "Role ludzi i konta programów (autorzy decyzji w dalszych krokach), progi i harmonogram."),
    # ───────────── B. Odbiór danych ─────────────
    krok(4, "B", "Odbiór danych od platformy", ["uruchamiacz-zadan", "importer-ogloszen", "importer-kont"],
         "O ustalonej porze program pyta endpoint platformy o nowe dane (albo platforma sama je wysyła). Każde takie "
         "pobranie to dostawa: kiedy, którym endpointem i środowiskiem, ile rekordów przyszło i ile przyjęliśmy. Każdy "
         "rekord zapisujemy dokładnie w takiej postaci, w jakiej przyszedł, a błędy – osobno, przy dostawie albo przy "
         "rekordzie.",
         "3 listopada o 6:00 przychodzi 120 rekordów z GET /v2/jobs, w tym ogłoszenie „Magazynier/ka”. Dwa rekordy nie "
         "mają wymaganych pól, więc dostawa kończy się wynikiem „Zakończona częściowo”.",
         ["APIEndpoint", "APIEnvironment", "JobSchedule"], ["DataDelivery", "RawRecord", "DeliveryError"],
         ["DeliveryMode", "DeliveryStatus", "ErrorType"],
         "Surowe rekordy – z nich powstają konta firm, ogłoszenia i aplikacje."),
    # ───────────── C. Konto i firma ─────────────
    krok(5, "C", "Konto firmy na platformie", ["importer-kont"],
         "Z rekordu odczytujemy konto, które publikuje ogłoszenia: na której platformie, jaki ma numer i kto je prowadzi "
         "(firma, agencja, osoba prywatna). Dane konta (nazwa, podany NIP, strona www, stan) się zmieniają, więc każda "
         "zmiana to nowa wersja konta.",
         "Konto 77120 na pracuj.pl, prowadzone przez firmę, podaje nazwę „Przykład Logistyka” i NIP 1234563218. 20 "
         "listopada zmienia nazwę – powstaje druga wersja konta.",
         ["RawRecord", "SourcePlatform"], ["EmployerAccount", "EmployerAccountVersion"], ["AccountType", "AccountStatus"],
         "Podany NIP i strona www – po nich szukamy prawdziwej firmy. Importer zostawia w kolejce zlecenie „Sprawdź "
         "firmę w rejestrach”."),
    krok(6, "C", "Prawdziwa firma z rejestrów publicznych", ["weryfikator-firm"],
         "Konto to tylko to, co ktoś wpisał na platformie. Prawdziwą firmę sprawdzamy w rejestrach (KRS, CEIDG, REGON, "
         "biała lista VAT): nazwę urzędową, formę prawną, status, numery (NIP, REGON, KRS) i rodzaje działalności (PKD). "
         "Każde sprawdzenie w rejestrze to osobny wiersz, więc widać, kiedy zmienił się status.",
         "„Przykład Logistyka sp. z o.o.”: forma prawna 117, trzy numery, działalność główna 52.10.B. 5 grudnia KRS "
         "podaje status „W likwidacji”.",
         ["EmployerAccountVersion", "TaskQueueItem"],
         ["Employer", "EmployerIdentifier", "EmployerPKD", "PKDCode", "RegistryCheck"],
         ["LegalForm", "PKDClassification", "IdentifierType", "EmployerStatus", "PublicRegistry"],
         "Sprawdzona firma – dla niej, a nie dla konta, liczymy potem Trust Score."),
    krok(7, "C", "Kto naprawdę stoi za kontem", ["laczyciel-kont"],
         "Jedna firma może mieć wiele kont na różnych platformach, a konto może należeć do agencji, która rekrutuje dla "
         "firmy. Łączymy każde konto z firmą: sposobem (ten sam NIP, podobna nazwa, decyzja moderatora), z pewnością od "
         "0 do 1 i z dowodami. Zmiany powiązań mają historię i autora, a agencje mają zapisanych klientów.",
         "Konto 77120 łączymy z Przykład Logistyka (ten sam NIP, pewność 0,98). Konto z OLX moderator przenosi do "
         "agencji Kadry Przykład, która rekrutuje dla Przykład Logistyka.",
         ["EmployerAccount", "Employer", "AppUser"],
         ["AccountEmployerLink", "LinkEvidence", "LinkChange", "AgencyClient"],
         ["MatchMethod", "EvidenceType", "LinkChangeType"],
         "Odpowiedź na pytanie „czyje to ogłoszenie?” – ogłoszenia konta liczą się do wyniku tej firmy."),
    # ───────────── D. Ogłoszenie ─────────────
    krok(8, "D", "Ogłoszenie i warunki pracy", ["importer-ogloszen"],
         "Z rekordu powstaje ogłoszenie: tytuł, stan, liczba osób, daty. Rzeczy, których ogłoszenie może mieć kilka, są "
         "w osobnych tabelach: poziomy stanowiska, tryby pracy, miejsca pracy, widełki (osobno dla każdego rodzaju "
         "umowy, z historią zmian) i benefity.",
         "„Magazynier/ka – praca od zaraz”: 3 osoby, Kraków (główne miejsce) i Wieliczka, umowa o pracę 5200–6000 zł "
         "albo zlecenie 32–36 zł za godzinę. 24 listopada widełki umowy o pracę spadają do 4800–5500 zł.",
         ["RawRecord", "EmployerAccount"],
         ["JobPosting", "PostingSeniority", "PostingWorkMode", "PostingLocation", "Location", "PostingSalary",
          "PostingBenefit", "Benefit"],
         ["PostingStatus", "SeniorityLevel", "WorkMode", "Region", "Currency", "ContractType", "SalaryPeriod",
          "BenefitCategory"],
         "Ogłoszenie – do porównań z innymi, do aplikacji kandydatów i do sygnałów (np. odsetek ogłoszeń z widełkami)."),
    krok(9, "D", "Treść, wymagania i historia ogłoszenia", ["czysciciel-tresci", "ekstraktor-wymagan"],
         "Treść ogłoszenia zapisujemy w wersjach – każda edycja to nowa wersja. Program usuwa z treści powtarzalne "
         "fragmenty (klauzule RODO, stopki „O nas”), a model AI wyciąga wymagania i obowiązki i przypisuje je do "
         "umiejętności z listy. Każde zdarzenie w życiu ogłoszenia (publikacja, odświeżenie, edycja, wygaśnięcie, "
         "ponowna publikacja) to nowy wiersz.",
         "„Magazynier/ka” jest odświeżane co tydzień, 24 listopada edytowane, 3 grudnia wygasa, a 5 grudnia wraca. "
         "Wymagania: prawo jazdy kat. B i uprawnienia UDT.",
         ["JobPosting", "RawRecord", "DataDelivery"],
         ["PostingVersion", "BoilerplatePattern", "VersionBoilerplate", "PostingEvent", "PostingRequirement",
          "PostingResponsibility", "Skill", "SkillSynonym"],
         ["BoilerplateType", "PostingEventType", "EventSource", "RequirementLevel", "ProficiencyLevel",
          "ExtractionMethod", "SkillCategory"],
         "Oczyszczona treść i historia zdarzeń – z nich wykrywamy powtórki."),
    krok(10, "D", "Powtórki: podobne ogłoszenia i rodziny",
         ["zamieniacz-na-wektory", "wyszukiwacz-podobnych", "grupowacz-ogloszen"],
         "Ogłoszenie porównujemy z innymi ogłoszeniami tej samej firmy: kopia, ta sama treść innymi słowami, ten sam "
         "etat z innym poziomem albo to samo ogłoszenie na innej platformie. Podobne ogłoszenia łączymy w rodzinę – "
         "jedno stanowisko jednej firmy w czasie – i co miesiąc liczymy jej historię: ile publikacji, dni widoczności, "
         "przerw i odświeżeń.",
         "Rodzina „Magazynier/ka, Kraków”: 7 publikacji od marca na 2 platformach, 160 dni widoczności, 6 razy "
         "znikało i wracało.",
         ["PostingVersion", "PostingEvent", "JobPosting"],
         ["SimilarityPair", "SimilarityMethodVersion", "PostingFamily", "FamilyMember", "FamilyLifecycle"],
         ["SimilarityType", "SimilarityMethod"],
         "Liczby o powtórkach – najważniejsze sygnały widmowych ogłoszeń."),
    # ───────────── E. Kandydat ─────────────
    krok(11, "E", "Użytkownik zakłada konto w nakładce i loguje się", ["kontroler-kluczy-api", "rejestrator-zgod"],
         "Osoba szukająca pracy instaluje nakładkę (dodatek do przeglądarki) i zakłada konto: imię, nazwisko, e-mail, "
         "hasło (zapisujemy tylko jego skrót). Dostaje rolę „Użytkownik nakładki”, akceptuje regulamin i – jeśli chce – "
         "zgadza się na przypomnienia e-mailem. Każde logowanie zapisujemy jako sesję. Od tej chwili przy każdym "
         "ogłoszeniu widzi kartę firmy (krok 17).",
         "4 listopada o 18:12 Katarzyna Wójcik zakłada konto k.wojcik@poczta.example, akceptuje regulamin i zgodę na "
         "przypomnienia (wersja 1.2) i loguje się.",
         ["Role"], ["AppUser", "UserSession", "Consent", "ConsentTextVersion"], ["ConsentType"],
         "Zalogowany użytkownik z zgodą na przypomnienia – może zaznaczać aplikacje."),
    krok(12, "E", "Aplikacja, przypomnienie po 30 dniach i zgłoszenie wyniku",
         ["przyjmowacz-zgloszen", "importer-logu-aplikacji", "wysylacz-przypomnien"],
         "Użytkownik wysyła CV przez portal i zaznacza w nakładce „wysłałem CV” – powstaje aplikacja. Gdy platforma jest "
         "partnerem, potwierdza aplikację w swoim logu (i podaje stany rekrutacji, jeśli je zna). Od razu planujemy "
         "przypomnienie: dzień aplikacji + 30 dni (ustawienie z kroku 3), godzina 10:00. Wtedy wysyłamy e-mail: „Czy "
         "firma odpowiedziała?”. Odpowiedź – cisza, odmowa, "
         "rozmowa, oferta albo zatrudnienie, z etapem – to zgłoszenie wyniku. Zgłoszeń się nie poprawia.",
         "4 listopada Katarzyna zaznacza aplikację na „Magazynier/ka”; wieczorem pracuj.pl ją potwierdza. 4 grudnia "
         "dostaje e-mail z przypomnieniem, a 5 grudnia odpowiada: „Brak odpowiedzi (cisza)”, etap „Po wysłaniu CV” – "
         "31 dni od aplikacji.",
         ["AppUser", "JobPosting", "DataDelivery", "Consent", "ParameterValue"],
         ["Application", "ApplicationStatusChange", "Reminder", "RecruitmentReport"],
         ["ApplicationSource", "ApplicationStatus", "ReminderChannel", "ReminderStatus", "ReportOutcome",
          "RecruitmentStage", "ReportChannel"],
         "Zgłoszenie, którego jeszcze nie wolno liczyć – najpierw trzeba je sprawdzić."),
    krok(13, "E", "Sprawdzenie zgłoszenia",
         ["odsiewacz-botow", "weryfikator-aplikacji", "porownywacz-odciskow", "oceniacz-wiarygodnosci"],
         "Każde zgłoszenie przechodzi cztery sprawdzenia: czy wysłał je człowiek, czy platforma potwierdziła aplikację "
         "tego konta, czy z tego urządzenia nie przyszło wiele zgłoszeń i czy nie ma fali zgłoszeń o firmie. Urządzenie "
         "zapisujemy tylko jako skrót jego cech. Na końcu program wystawia ocenę według reguł w danej wersji: przyjęte, "
         "do moderacji albo odrzucone, z wagą.",
         "Zgłoszenie z 5 grudnia przechodzi wszystkie cztery sprawdzenia i dostaje ocenę „Przyjęte” z wagą 0,9.",
         ["RecruitmentReport", "Application", "AbuseAlert"],
         ["ReportCheck", "ReportVerdict", "VerdictRuleSet", "DeviceFingerprint", "ReportDevice"],
         ["CheckType", "CheckResult", "VerdictDecision"],
         "Ocenione zgłoszenia – do wyniku firmy wchodzą tylko aktualne oceny „Przyjęte”."),
    krok(14, "E", "Wykrywanie nadużyć", ["wykrywacz-kampanii"],
         "Program szuka wzorców, które wskazują na atak na firmę albo sztuczne poprawianie jej wyniku: fala negatywnych "
         "zgłoszeń, fala pozytywnych od samej firmy, jedno urządzenie z wieloma kontami, zgłoszenia bez potwierdzonej "
         "aplikacji. Wykryty wzorzec to alert z listą zgłoszeń i historią stanów (nowy, w moderacji, potwierdzony albo "
         "fałszywy alarm).",
         "8 grudnia w 3 godziny przychodzi 12 zgłoszeń z jednego urządzenia od 12 świeżo założonych kont – powstaje "
         "alert, który trafia do moderatora.",
         ["RecruitmentReport", "ReportDevice", "Employer"], ["AbuseAlert", "AlertStatusChange", "AlertReport"],
         ["AlertType", "AlertStatus"],
         "Alert – sprawa dla moderatora (krok 19); zgłoszenia z potwierdzonego nadużycia dostają ocenę „Odrzucone”."),
    # ───────────── F. Ocena i publikacja ─────────────
    krok(15, "F", "Sygnały o firmie", ["wyliczacz-sygnalow"],
         "Co jakiś czas (np. pierwszego dnia miesiąca) program liczy dla każdej firmy sygnały: odsetek powtórek, średnią "
         "liczbę publikacji jednego stanowiska, zatrudnienia i ciszę na 100 aplikacji, odsetek ogłoszeń z widełkami, "
         "wiek firmy w rejestrze. Każde liczenie to stan firmy na dany dzień; przy każdej wartości jest zapisane, z "
         "ilu danych powstała, i ile daje punktów od 0 do 100 (wzór jest przy rodzaju sygnału).",
         "Przykład Logistyka na 1 grudnia: 38% powtórek (z 21 ogłoszeń) = 24 punkty i 34 zgłoszenia ciszy na 100 "
         "aplikacji (z 410 aplikacji) = 66 punktów.",
         ["FamilyLifecycle", "PostingSalary", "ReportVerdict", "Application", "Employer"],
         ["SignalSnapshot", "SignalValue", "SignalType"], ["SignalGroup", "MeasureUnit"],
         "Stan sygnałów firmy na dany dzień – z niego liczymy wynik."),
    krok(16, "F", "Trust Score", ["wystawiacz-trust-score"],
         "Z punktów sygnałów program liczy wynik: suma punktów razy wagi z metody (wagi sumują się do 1), od 0 do 100. "
         "Pewność od 0 do 1 mówi, ile danych za nim stoi (aplikacje, ogłoszenia, liczba sygnałów). Do wyniku zapisuje "
         "najważniejsze powody w kolejności, żeby firma i użytkownik wiedzieli, skąd się wziął. Cały wzór z przykładem "
         "jest na stronie „Jak to działa”.",
         "Przykład Logistyka: 24 × 0,25 + 20 × 0,15 + 12,5 × 0,20 + 66 × 0,20 + 86 × 0,10 + 77,29 × 0,10 = 41 na 100, "
         "pewność 0,70; powód nr 1: „to samo ogłoszenie 7 razy w 9 miesięcy”.",
         ["SignalSnapshot", "SignalValue"], ["TrustScore", "ScoreReason", "ScoringMethod", "ScoringWeight"],
         ["ScoringMethodType"],
         "Wynik roboczy – jeszcze niepubliczny."),
    krok(17, "F", "Publikacja wyniku, karta firmy i odznaka przy ofercie",
         ["publikator-trust-score", "wyswietlacz-odznak"],
         "Program decyduje, co zobaczy użytkownik: przy pewności poniżej 0,6 – „za mało danych”, przy dużym spadku "
         "wyniku – najpierw decyzja moderatora. Co noc przelicza karty: kartę firmy (wynik, odznaka, status w rejestrze, "
         "powtórki, odsetek odpowiedzi, cisza, zatrudnienia) i kartę ogłoszenia (ile razy publikowano stanowisko, ile "
         "osób aplikowało i ile dostało odpowiedź). Nakładka czyta tylko te dwie tabele i pokazuje odznakę przy "
         "ofercie; liczymy, ile razy dziennie ją pokazano – bez danych tych osób.",
         "Wynik 41 jest opublikowany od 1 grudnia. Gdy Katarzyna otwiera „Magazynier/ka” na pracuj.pl, nakładka czyta "
         "kartę ogłoszenia 1 i kartę firmy 1: „Średnie zaufanie, 41/100 · firma w likwidacji · stanowisko publikowane "
         "7 razy od marca · połowa aplikacji bez odpowiedzi”.",
         ["TrustScore", "ParameterValue", "JobPosting", "EmployerAccount", "FamilyLifecycle", "RecruitmentReport",
          "RegistryCheck"],
         ["PublishedScore", "EmployerScoreCard", "PostingCard", "BadgeViewDaily"],
         ["PublicationStatus", "BadgeLevel"],
         "To, co widzi użytkownik nakładki – i od czego firma może się odwołać."),
    krok(18, "F", "Raporty publiczne", ["generator-raportow"],
         "Raz w miesiącu (albo dla branży czy województwa) program składa raport z liczb zbiorczych – każda z co "
         "najmniej 5 firm, żeby nie dało się rozpoznać jednej. Poprawiony raport dostaje nową wersję, a publikację "
         "zatwierdza człowiek.",
         "Raport „Ogłoszenia-widma w listopadzie 2026”: średni odsetek powtórek 21,5% z 1840 firm; 5 grudnia wychodzi "
         "wersja 2 z poprawką.",
         ["SignalValue", "PublishedScore", "BadgeViewDaily", "PKDCode", "Region"],
         ["PublicReport", "PublicReportVersion", "ReportFigure"], ["PublicReportType"],
         "Pliki dla mediów, inspekcji pracy i badaczy – bez danych osób."),
    # ───────────── G. Odwołania i RODO ─────────────
    krok(19, "G", "Odwołanie firmy i decyzja moderatora",
         ["przyjmowacz-odwolan", "kompletowacz-teczek", "zapisywacz-decyzji"],
         "Przedstawiciel firmy (potwierdzona osoba z firmy) może się odwołać od opublikowanego wyniku – z powodem z "
         "listy i plikami. Odwołanie, alert o nadużyciu, zgłoszenie „do moderacji” albo wstrzymana publikacja stają się "
         "sprawą w kolejce moderatora. Program przygotowuje teczkę z faktami, a moderator decyduje i pisze "
         "uzasadnienie.",
         "10 grudnia Przykład Logistyka odwołuje się od wyniku 41: dwie publikacje dotyczyły innego magazynu. 14 "
         "grudnia moderator uznaje odwołanie częściowo – liczbę powtórek trzeba przeliczyć.",
         ["PublishedScore", "AbuseAlert", "RecruitmentReport", "AppUser", "FamilyLifecycle"],
         ["EmployerRepresentative", "Appeal", "AppealAttachment", "ModerationCase", "CaseFile", "CaseAssignment",
          "ModeratorDecision"],
         ["AppealReason", "DecisionType"],
         "Decyzja – po niej przeliczamy sygnały i wynik (kroki 15–17), a zgłoszenia z nadużycia dostają nową ocenę."),
    krok(20, "G", "Wnioski RODO", ["realizator-rodo"],
         "Użytkownik nakładki może zapytać, co o nim wiemy, poprawić dane albo kazać je usunąć – w nakładce albo "
         "e-mailem. Wniosek ma rodzaj, termin (miesiąc) i zakres (kategorie danych: konto, aplikacje, zgody, "
         "przypomnienia…). Program rozsyła zlecenia do programów, które są właścicielami tych danych, i zapisuje, co "
         "zrobiono – bez kopii samych danych. Usunięcie konta to anonimizacja: znikają imię, nazwisko i e-mail, a "
         "aplikacje zostają w statystykach firm.",
         "11 grudnia Katarzyna Wójcik prosi o dostęp do danych; 15 grudnia dostaje kopię: 1 aplikacja i 3 zgody.",
         ["AppUser", "Application", "Consent", "Reminder"],
         ["PrivacyRequest", "PrivacyRequestStatusChange", "PrivacyRequestScope", "PrivacyAction"],
         ["PrivacyRequestType", "PrivacyRequestStatus", "DataCategory", "PrivacyActionType"],
         "Dowód, że wniosek wykonano w terminie."),
    # ───────────── H. Zaplecze ─────────────
    krok(21, "H", "Uruchomienia programów, kolejka zleceń i alarmy", ["uruchamiacz-zadan", "obserwator-systemu"],
         "Programy nie przekazują sobie pracy bezpośrednio: zostawiają zlecenia w kolejce, a wykonawca bierze je, gdy "
         "działa. Każde uruchomienie programu (według harmonogramu albo ręcznie) zapisujemy z wynikiem i liczbą błędów. "
         "Gdy program nie działa albo kolejka rośnie, administrator dostaje alarm.",
         "Importer kont firm zostawia zlecenie „Sprawdź firmę w rejestrach”, a Weryfikator firm bierze je 5 listopada "
         "o 10:00. 3 listopada platforma odpowiadała „za dużo zapytań” – powstał alarm, który zamknął administrator.",
         ["SystemProgram", "JobSchedule", "AppUser"], ["JobRun", "TaskQueueItem", "SystemAlert"],
         ["JobRunStatus", "TaskType", "TaskStatus", "SystemAlertType"],
         "Żadne zlecenie nie ginie, a awarię widać od razu."),
    krok(22, "H", "Zapytania do AI", ["posrednik-ai"],
         "Programy, które korzystają z modeli AI (wymagania z treści, wektory, teczki spraw), pytają przez jednego "
         "pośrednika. Przy każdym zapytaniu zapisujemy model, wersję polecenia, tokeny i koszt. Ta sama treść z tym "
         "samym poleceniem do tego samego modelu bierze odpowiedź z pamięci – bez opłaty. Na każdy miesiąc jest "
         "budżet.",
         "Odczyt wymagań z ogłoszenia „Magazynier/ka” kosztuje 0,00915 $; to samo zapytanie 4 minuty później – 0 $, "
         "z pamięci.",
         ["SystemProgram", "Currency"],
         ["AIModel", "AIModelPrice", "PromptVersion", "AIResponseCache", "AIUsageLog", "AIBudget"], ["AIProvider"],
         "Koszty AI pod kontrolą – kończący się budżet daje alarm (krok 21)."),
    krok(23, "H", "Dziennik audytu", ["zapisywacz-audytu"],
         "Każde ważne działanie – logowanie, odczyt danych osobowych, zmiana wyniku, decyzji albo ustawienia, usunięcie "
         "danych – trafia do dziennika: kto (człowiek przez sesję logowania albo program), kiedy i na czym. Wpisów nikt "
         "nie poprawia – to nasz dowód, gdy ktoś zapyta, kto i dlaczego coś zrobił.",
         "9 grudnia o 9:30 moderator (zalogowany o 8:55) uznaje alert za zasadny – w dzienniku jest wpis z jego sesją "
         "i numerem decyzji.",
         ["AppUser", "UserSession", "SystemProgram"], ["AuditEntry"], ["AuditActionType", "AuditedObjectType"],
         "Pełny ślad działań w całym systemie."),
]
