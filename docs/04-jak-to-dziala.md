# Jak działa baza – od strony użytkownika nakładki

> Wygenerowane przez `narzedzia/gen_jak_to_dziala.py` (nie edytuj ręcznie). Pełna wersja z kartą firmy, kalkulatorem
> i wierszami z przykładów: [`web/jak_to_dziala.html`](../web/jak_to_dziala.html).

Ghost-Job Scanner to nakładka na portale z ogłoszeniami o pracę. Osoba szukająca pracy zakłada w niej konto
(imię, nazwisko, e-mail) i przy każdym ogłoszeniu widzi kartę firmy: Trust Score od 0 do 100, odznakę zaufania
i to, co stało się z aplikacjami innych osób.

## 1. Widok główny bazy

Tylko 15 z 178 tabel – te, z którymi styka się użytkownik nakładki. Firma (`Employer`) łączy się
z platformą (`SourcePlatform`) przez konto firmy na platformie (`EmployerAccount`: `SourcePlatformKey` +
`EmployerKey`). Reszta modelu (technika API w organizmie 1, liczenie Trust Score, moderacja, RODO, zaplecze) jest
na stronie organizmów.

```mermaid
erDiagram
    UserSession }o--|| AppUser : "kto się logował"
    Consent }o--|| AppUser : "czyja zgoda"
    Application }o--|| AppUser : "kto aplikował"
    Application }o--|| JobPosting : "na które ogłoszenie"
    Reminder }o--|| Application : "o którą aplikację pytamy"
    RecruitmentReport }o--|| Application : "której aplikacji dotyczy"
    RecruitmentReport }o--o| Reminder : "po którym przypomnieniu"
    JobPosting }o--|| EmployerAccount : "które konto opublikowało"
    PostingCard }o--|| JobPosting : "karta tego ogłoszenia"
    PostingCard }o--o| Employer : "firma"
    PostingCard }o--|| SourcePlatform : "platforma"
    PostingCard }o--|| BadgeLevel : "odznaka"
    EmployerAccount }o--|| SourcePlatform : "na której platformie"
    EmployerAccount }o--o| Employer : "do której firmy należy"
    EmployerScoreCard }o--|| Employer : "karta tej firmy"
    EmployerScoreCard }o--o| PublishedScore : "pokazywany wynik"
    EmployerScoreCard }o--|| BadgeLevel : "odznaka"
    PublishedScore }o--|| Employer : "czyj wynik"
    PublishedScore }o--|| TrustScore : "który wynik pokazujemy"
    UserSession {
        NUMBER UserSessionKey PK
        NUMBER AppUserKey FK
        TIMESTAMP StartedAt
        TIMESTAMP EndedAt
        NUMBER IsSuccessful
        VARCHAR2 ClientHash
    }
    AppUser {
        NUMBER AppUserKey PK
        VARCHAR2 FirstName
        VARCHAR2 LastName
        VARCHAR2 Email
        VARCHAR2 PhoneNumber
        VARCHAR2 PasswordHash
        TIMESTAMP CreatedAt
        NUMBER IsActive
        TIMESTAMP DeactivatedAt
    }
    Consent {
        NUMBER ConsentKey PK
        NUMBER AppUserKey FK
        NUMBER ConsentTextVersionKey FK
        NUMBER IsGranted
        TIMESTAMP DecidedAt
    }
    Application {
        NUMBER ApplicationKey PK
        NUMBER AppUserKey FK
        NUMBER JobPostingKey FK
        NUMBER ApplicationSourceKey FK
        TIMESTAMP AppliedAt
        TIMESTAMP PlatformConfirmedAt
        NUMBER DataDeliveryKey FK
    }
    Reminder {
        NUMBER ReminderKey PK
        NUMBER ApplicationKey FK
        NUMBER ReminderNumber
        NUMBER ReminderChannelKey FK
        NUMBER ReminderStatusKey FK
        TIMESTAMP PlannedAt
        TIMESTAMP SentAt
        TIMESTAMP AnsweredAt
    }
    RecruitmentReport {
        NUMBER RecruitmentReportKey PK
        NUMBER ApplicationKey FK
        NUMBER ReportOutcomeKey FK
        NUMBER RecruitmentStageKey FK
        NUMBER ReportChannelKey FK
        NUMBER ReminderKey FK
        TIMESTAMP ReportedAt
        NUMBER DaysSinceApplication
    }
    JobPosting {
        NUMBER JobPostingKey PK
        NUMBER EmployerAccountKey FK
        VARCHAR2 ExternalPostingId
        VARCHAR2 PostingTitle
        NUMBER PostingStatusKey FK
        NUMBER VacancyCount
        DATE PublishedDate
        DATE ExpiryDate
        NUMBER RawRecordKey FK
    }
    PostingCard {
        NUMBER PostingCardKey PK
        NUMBER JobPostingKey FK
        NUMBER EmployerKey FK
        NUMBER SourcePlatformKey FK
        NUMBER PostingFamilyKey FK
        NUMBER PublicationCount
        DATE FirstPublishedDate
        NUMBER DaysVisible
        NUMBER HasSalaryRange
        NUMBER TrackedApplicationCount
        NUMBER ResponseCount
        NUMBER SilenceCount
        NUMBER BadgeLevelKey FK
        TIMESTAMP CardUpdatedAt
    }
    EmployerAccount {
        NUMBER EmployerAccountKey PK
        NUMBER SourcePlatformKey FK
        NUMBER EmployerKey FK
        VARCHAR2 ExternalAccountId
        NUMBER AccountTypeKey FK
        TIMESTAMP FirstSeenAt
    }
    SourcePlatform {
        NUMBER SourcePlatformKey PK
        VARCHAR2 SourcePlatformName
        VARCHAR2 MainHomePage
        DATE AddedDate
    }
    Employer {
        NUMBER EmployerKey PK
        VARCHAR2 OfficialName
        NUMBER LegalFormKey FK
        NUMBER CountryKey FK
        NUMBER EmployerStatusKey FK
        DATE RegistrationDate
    }
    EmployerScoreCard {
        NUMBER EmployerScoreCardKey PK
        NUMBER EmployerKey FK
        VARCHAR2 DisplayName
        VARCHAR2 NIP
        NUMBER RegistryStatusKey FK
        NUMBER PublishedScoreKey FK
        NUMBER TrustScoreValue
        NUMBER ScoreConfidence
        NUMBER BadgeLevelKey FK
        NUMBER PlatformCount
        NUMBER ActivePostingCount
        NUMBER PostingCount12M
        NUMBER RepostPercent
        NUMBER SalaryRangePercent
        NUMBER TrackedApplicationCount
        NUMBER ResponseCount
        NUMBER ResponseRatePercent
        NUMBER MedianDaysToResponse
        NUMBER SilenceCount
        NUMBER RejectionCount
        NUMBER HireCount
        TIMESTAMP LastReportAt
        TIMESTAMP CardUpdatedAt
    }
    BadgeLevel {
        NUMBER BadgeLevelKey PK
        VARCHAR2 BadgeLevelName
        NUMBER MinScore
        NUMBER MaxScore
    }
    PublishedScore {
        NUMBER PublishedScoreKey PK
        NUMBER EmployerKey FK
        NUMBER TrustScoreKey FK
        NUMBER PublicationStatusKey FK
        TIMESTAMP PublishedFrom
        TIMESTAMP PublishedTo
        NUMBER IsCurrent
    }
    TrustScore {
        NUMBER TrustScoreKey PK
        NUMBER SignalSnapshotKey FK
        NUMBER ScoringMethodKey FK
        NUMBER ScoreValue
        NUMBER ScoreConfidence
        NUMBER ApplicationCountUsed
        NUMBER PostingCountUsed
        NUMBER SignalCountUsed
        TIMESTAMP CalculatedAt
    }
```

Firmy z przykładów i ich konta na platformach:

| Firma | Konta na platformach |
|---|---|
| DataNest S.A. | pracuj.pl (konto 91002), justjoin.it (konto datanest) |
| Gmina Przykładowo | praca.gov.pl (konto PUP-GM-0042) |
| Kadry Przykład sp. z o.o. | pracuj.pl (konto 80455), OLX (konto 3108842) |
| Nordlicht Logistik GmbH | pracuj.pl (konto 93310) |
| Piekarnia Kłos s.c. | praca.gov.pl (konto PUP-KR-1188) |
| Przykład Logistyka sp. z o.o. | pracuj.pl (konto 77120) |
| Transport Kowalczyk Jan Kowalczyk | OLX (konto 4410023) |

## 2. Co widzi użytkownik

Karta firmy to jeden wiersz tabeli zbiorczej `ORG08_EmployerScoreCard` (przeliczanej co noc):

```sql
SELECT c.DisplayName, c.TrustScoreValue, b.BadgeLevelName, c.ScoreConfidence,
       s.EmployerStatusName AS RegistryStatus, c.PlatformCount,
       c.TrackedApplicationCount, c.ResponseRatePercent, c.SilenceCount, c.HireCount
FROM ORG08_EmployerScoreCard c
JOIN ORG08_BadgeLevel b    ON b.BadgeLevelKey = c.BadgeLevelKey
JOIN ORG03_EmployerStatus s ON s.EmployerStatusKey = c.RegistryStatusKey
ORDER BY c.TrustScoreValue DESC NULLS LAST, c.DisplayName;
```

| Firma | Trust Score | Odznaka | Pewność | Status w rejestrze | Platformy | Aplikacje | Odpowiedzi % | Cisza | Zatrudnienia |
|---|---|---|---|---|---|---|---|---|---|
| DataNest S.A. | 88 | Wysokie zaufanie | 0,76 | Aktywna | 2 | 380 | 76,3 | 46 | 11 |
| Przykład Logistyka sp. z o.o. | 41 | Średnie zaufanie | 0,70 | W likwidacji | 1 | 410 | 50 | 139 | 2 |
| Gmina Przykładowo | — | Za mało danych | — | Aktywna | 1 | 0 | — | 0 | 0 |
| Kadry Przykład sp. z o.o. | — | Za mało danych | 0,32 | Aktywna | 2 | 100 | 85 | 12 | 2 |
| Nordlicht Logistik GmbH | — | Za mało danych | — | Aktywna | 1 | 0 | — | 0 | 0 |
| Piekarnia Kłos s.c. | — | Za mało danych | 0,14 | Aktywna | 1 | 1 | 0 | 0 | 0 |
| Transport Kowalczyk Jan Kowalczyk | — | Za mało danych | 0,21 | Zawieszona | 1 | 1 | 0 | 0 | 0 |

## 3. Jak liczymy Trust Score

1. Dla firmy liczymy 6 sygnałów z ostatnich 12 miesięcy (`SignalValue`).
2. Każdą wartość zamieniamy na punkty od 0 do 100 wzorem z `SignalType.PointsFormula` (poza przedziałem – ucinamy).
3. Trust Score = suma punktów × wag (`ScoringWeight`, razem 1). Brakujący sygnał pomijamy, a wagi pozostałych
   dzielimy przez ich sumę.
4. Pewność = 0,5 × min(1; aplikacje / 600) + 0,3 × min(1; ogłoszenia / 40) + 0,2 × sygnały / 6.
5. Wynik pokazujemy tylko przy pewności ≥ 0,6 (ustawienie w organizmie 10); inaczej – „za mało danych”.
   Odznaka: 70–100 wysokie, 40–69 średnie, 0–39 niskie zaufanie.

| Nr | Sygnał | Jak liczymy | Punkty | Waga |
|---|---|---|---|---|
| 1 | Odsetek ogłoszeń będących powtórkami | Ogłoszenia z ostatnich 12 miesięcy, które wróciły po przerwie (to samo stanowisko wystawione znowu po wygaśnięciu poprzedniego ogłoszenia), przez wszystkie ogłoszenia firmy z tego okresu, razy 100 | `100 − 2 × wartość` | 0,25 |
| 2 | Średnia liczba publikacji jednego stanowiska | Ogłoszenia firmy z ostatnich 12 miesięcy (ze wszystkich platform) przez liczbę różnych stanowisk, czyli rodzin ogłoszeń; ogłoszenie bez rodziny to osobne stanowisko | `100 − 25 × (wartość − 1)` | 0,15 |
| 3 | Zatrudnienia na 100 aplikacji | Suma wag przyjętych zgłoszeń „zatrudnienie” (waga z oceny zgłoszenia, od 0 do 1) przez liczbę aplikacji użytkowników nakładki, razy 100 | `25 × wartość` | 0,2 |
| 4 | Zgłoszenia ciszy na 100 aplikacji | Suma wag przyjętych zgłoszeń „brak odpowiedzi” (waga z oceny zgłoszenia, od 0 do 1) przez liczbę aplikacji użytkowników nakładki, razy 100 | `100 − wartość` | 0,2 |
| 5 | Odsetek ogłoszeń z widełkami | Ogłoszenia z kwotą od–do przez wszystkie ogłoszenia firmy z ostatnich 12 miesięcy, razy 100 | `wartość` | 0,1 |
| 6 | Wiek firmy w rejestrze | Dni od wpisu do rejestru do dnia liczenia | `wartość / 3650 × 100` | 0,1 |

Przykład: Przykład Logistyka, 1 grudnia 2026 – wynik 41, pewność
0,70:

| Sygnał | Wartość | Na podstawie | Punkty | Waga | Punkty × waga |
|---|---|---|---|---|---|
| 1. Odsetek ogłoszeń będących powtórkami | 38 | 21 | 24,00 | 0,25 | 6,00 |
| 2. Średnia liczba publikacji jednego stanowiska | 4,2 | 5 | 20,00 | 0,15 | 3,00 |
| 3. Zatrudnienia na 100 aplikacji | 0,5 | 410 | 12,50 | 0,2 | 2,50 |
| 4. Zgłoszenia ciszy na 100 aplikacji | 34 | 410 | 66,00 | 0,2 | 13,20 |
| 5. Odsetek ogłoszeń z widełkami | 86 | 21 | 86,00 | 0,1 | 8,60 |
| 6. Wiek firmy w rejestrze | 2821 | – | 77,29 | 0,1 | 7,73 |
| **Razem** |  |  |  | 1 | **41,03 → 41** |

Wszystkie wyniki z przykładów, policzone jeszcze raz w SQL z punktów i wag:

```sql
SELECT ts.TrustScoreKey, e.OfficialName, ts.ScoringMethodKey,
       ts.ScoreValue AS saved,
       ROUND(SUM(sv.PointsValue * w.WeightValue) / SUM(w.WeightValue)) AS recomputed,
       COUNT(*) AS signals, ts.ScoreConfidence
FROM ORG08_TrustScore ts
JOIN ORG08_SignalSnapshot sn ON sn.SignalSnapshotKey = ts.SignalSnapshotKey
JOIN ORG03_Employer e        ON e.EmployerKey = sn.EmployerKey
JOIN ORG08_SignalValue sv    ON sv.SignalSnapshotKey = ts.SignalSnapshotKey
JOIN ORG08_ScoringWeight w   ON w.ScoringMethodKey = ts.ScoringMethodKey
                            AND w.SignalTypeKey = sv.SignalTypeKey
GROUP BY ts.TrustScoreKey, e.OfficialName, ts.ScoringMethodKey, ts.ScoreValue, ts.ScoreConfidence
ORDER BY ts.TrustScoreKey;
```

| TS | Firma | Metoda | Zapisany wynik | Policzony w SQL | Sygnały | Pewność |
|---|---|---|---|---|---|---|
| 1 | Przykład Logistyka sp. z o.o. | 1 | 41 | 41 | 6 | 0,70 |
| 2 | Kadry Przykład sp. z o.o. | 1 | 78 | 78 | 5 | 0,32 |
| 3 | DataNest S.A. | 1 | 88 | 88 | 6 | 0,76 |
| 4 | Piekarnia Kłos s.c. | 1 | 100 | 100 | 4 | 0,14 |
| 5 | Transport Kowalczyk Jan Kowalczyk | 1 | 76 | 76 | 6 | 0,21 |
| 6 | Przykład Logistyka sp. z o.o. | 1 | 47 | 47 | 6 | 0,57 |
| 7 | Przykład Logistyka sp. z o.o. | 2 | 43 | 43 | 6 | 0,57 |

## 4. Jak płyną dane

### 4.1. Dodajemy nowy portal (justjoin.it)

Portal podpisuje z nami umowę i udostępnia API. Najpierw opisujemy portal i jego API (organizm 1), potem przychodzą pierwsze dane (organizm 2), z nich powstają konta firm i ogłoszenia.

1. Dopisujemy platformę: nazwa, strona główna, data dodania.  
   Wiersze: `ORG01_SourcePlatform` 3 (nowy wiersz).
2. Zapisujemy, jakiego rodzaju to serwis i pod jakimi adresami działa – po adresie nakładka rozpoznaje portal.  
   Wiersze: `ORG01_PlatformClassification` 4 (nowy wiersz), `ORG01_PlatformDomain` 5 (nowy wiersz).  
   Połączenia: `PlatformClassification.SourcePlatformKey → SourcePlatform`; `PlatformDomain.SourcePlatformKey → SourcePlatform`.
3. Umowa: najpierw negocjacje, od 1 grudnia umowa aktywna z umową powierzenia danych (RODO).  
   Wiersze: `ORG01_PartnerAgreement` 7 (nowy wiersz).  
   Połączenia: `PartnerAgreement.SourcePlatformKey → SourcePlatform`.
4. Opisujemy API portalu: rodzaj, format danych, sposób logowania i kierunek (my pobieramy dane).  
   Wiersze: `ORG01_PlatformAPI` 4 (nowy wiersz).  
   Połączenia: `PlatformAPI.SourcePlatformKey → SourcePlatform`.
5. Wersja API i adres serwera produkcyjnego z limitem zapytań.  
   Wiersze: `ORG01_APIVersion` 5 (nowy wiersz), `ORG01_APIEnvironment` 7 (nowy wiersz).  
   Połączenia: `APIVersion.PlatformAPIKey → PlatformAPI`; `APIEnvironment.APIVersionKey → APIVersion`.
6. Endpoint z ofertami i pola w jego odpowiedzi. Każde pole wiążemy z naszym polem – np. employment.salary_from to u nas „Wynagrodzenie od”.  
   Wiersze: `ORG01_APIEndpoint` 8 (nowy wiersz), `ORG01_EndpointData` 20 (nowy wiersz), `ORG01_FieldMapping` 11 (nowy wiersz).  
   Połączenia: `APIEndpoint.APIVersionKey → APIVersion`; `EndpointData.EndpointResponseKey → EndpointResponse → APIEndpoint`; `FieldMapping.EndpointDataKey → EndpointData`.
7. 1 grudnia o 6:00 pierwsza dostawa: 230 rekordów, 229 przyjętych. Każdy rekord zapisujemy w surowej postaci – można do niego wrócić.  
   Wiersze: `ORG02_DataDelivery` 11 (nowy wiersz), `ORG02_RawRecord` 9 (nowy wiersz).  
   Połączenia: `DataDelivery.APIEndpointKey → APIEndpoint`; `RawRecord.DataDeliveryKey → DataDelivery`.
8. Z rekordów powstaje konto firmy na platformie i ogłoszenie. Program rozpoznaje firmę po NIP i wpisuje ją do konta – od tej chwili wiadomo, że to DataNest S.A.  
   Wiersze: `ORG02_EmployerAccount` 5 (nowy wiersz), `ORG03_AccountEmployerLink` 5 (nowy wiersz), `ORG04_JobPosting` 6 (nowy wiersz).  
   Połączenia: `EmployerAccount.SourcePlatformKey → SourcePlatform`; `EmployerAccount.EmployerKey → Employer`; `JobPosting.EmployerAccountKey → EmployerAccount`; `JobPosting.RawRecordKey → RawRecord`.
9. W nocy program przelicza karty: ogłoszenie ma kartę, a karta firmy liczy już 2 platformy (justjoin.it i pracuj.pl).  
   Wiersze: `ORG08_PostingCard` 6 (nowy wiersz (co noc)), `ORG08_EmployerScoreCard` 3 (zmiana (co noc)).  
   Połączenia: `PostingCard.JobPostingKey → JobPosting`; `EmployerScoreCard.EmployerKey → Employer`.

### 4.2. Nowy użytkownik zakłada konto i loguje się

Katarzyna Wójcik instaluje nakładkę i zakłada konto. Zapisujemy jej dane, zgody i każde logowanie.

1. Konto: imię, nazwisko, e-mail (to także login) i skrót hasła – samego hasła nie zapisujemy. Ten sam e-mail może być tylko raz.  
   Wiersze: `ORG06_AppUser` 6 (nowy wiersz).
2. Akceptuje regulamin i zgadza się na przypomnienia e-mailem. Zapisujemy, którą wersję treści zgody widziała – gdy treść się zmieni, wiadomo, na co się zgodziła.  
   Wiersze: `ORG06_Consent` 1 (nowy wiersz), `ORG06_Consent` 2 (nowy wiersz).  
   Połączenia: `Consent.AppUserKey → AppUser`; `Consent.ConsentTextVersionKey → ConsentTextVersion → ConsentType`.
3. Dostaje rolę „Użytkownik nakładki”. Ta sama tabela kont obsługuje też personel i przedstawicieli firm – różnią się rolą.  
   Wiersze: `ORG09_UserRole` 7 (nowy wiersz).  
   Połączenia: `UserRole.AppUserKey → AppUser`; `UserRole.RoleKey → Role`.
4. Logowanie to sesja. Zamiast adresu IP zapisujemy skrót przeglądarki i adresu.  
   Wiersze: `ORG06_UserSession` 5 (nowy wiersz).  
   Połączenia: `UserSession.AppUserKey → AppUser`.

### 4.3. Użytkownik ogląda ogłoszenie i widzi kartę firmy

Katarzyna otwiera na pracuj.pl ogłoszenie „Magazynier/ka – praca od zaraz”. Nakładka wysyła adres strony i numer ogłoszenia, a baza odpowiada kartą ogłoszenia i kartą firmy (część 2).

1. Po adresie strony baza znajduje platformę, a po numerze ogłoszenia w tej platformie – ogłoszenie.  
   Wiersze: `ORG01_PlatformDomain` 1 (odczyt), `ORG04_JobPosting` 1 (odczyt).  
   Połączenia: `PlatformDomain.SourcePlatformKey → SourcePlatform`; `JobPosting.EmployerAccountKey → EmployerAccount → SourcePlatform`.
2. Karta ogłoszenia: ile razy publikowano stanowisko i co stało się z aplikacjami z nakładki.  
   Wiersze: `ORG08_PostingCard` 1 (odczyt).  
   Połączenia: `PostingCard.JobPostingKey → JobPosting`; `PostingCard.EmployerKey → Employer`.
3. Karta firmy – jeden wiersz ze wszystkim, co pokazujemy.  
   Wiersze: `ORG08_EmployerScoreCard` 1 (odczyt).  
   Połączenia: `EmployerScoreCard.EmployerKey → Employer`; `EmployerScoreCard.BadgeLevelKey → BadgeLevel`.
4. Powody wyniku: aktualna publikacja wskazuje wynik, a do wyniku należą powody.  
   Wiersze: `ORG08_PublishedScore` 1 (odczyt), `ORG08_ScoreReason` 1 (odczyt).  
   Połączenia: `PublishedScore.TrustScoreKey → TrustScore`; `ScoreReason.TrustScoreKey → TrustScore`.
5. Nakładka liczy wyświetlenia odznaki – raz dziennie zbiorczo, bez zapisywania, kto oglądał.  
   Wiersze: `ORG08_BadgeViewDaily` 1 (zmiana (licznik dnia)).  
   Połączenia: `BadgeViewDaily.JobPostingKey → JobPosting`.

### 4.4. Aplikacja, przypomnienie po 30 dniach i odpowiedź użytkownika

Katarzyna wysyła CV i zaznacza w nakładce „wysłałam CV”. Po 30 dniach pytamy, czy firma odpowiedziała. Jej odpowiedź to zgłoszenie wyniku, które – po sprawdzeniu – wpływa na Trust Score.

1. 4 listopada 18:20: powstaje aplikacja i od razu plan przypomnienia: dzień aplikacji + 30 dni (liczba dni jest w ustawieniach), godzina 10:00.  
   Wiersze: `ORG06_Application` 1 (nowy wiersz), `ORG10_ParameterValue` 1 (odczyt), `ORG06_Reminder` 1 (nowy wiersz).  
   Połączenia: `Application.AppUserKey → AppUser`; `Application.JobPostingKey → JobPosting`; `Reminder.ApplicationKey → Application`.
2. Wieczorem pracuj.pl przysyła log aplikacji. Platforma nie podaje e-maila, tylko jego skrót – porównujemy go ze skrótem e-maila Katarzyny. Zgadza się, więc aplikacja jest potwierdzona.  
   Wiersze: `ORG02_RawRecord` 4 (odczyt), `ORG06_Application` 1 (zmiana).  
   Połączenia: `Application.DataDeliveryKey → DataDelivery`; `RawRecord.DataDeliveryKey → DataDelivery`.
3. Platforma podaje też stany rekrutacji: 6 listopada firma wyświetliła aplikację. Potem nic.  
   Wiersze: `ORG06_ApplicationStatusChange` 2 (nowy wiersz).  
   Połączenia: `ApplicationStatusChange.ApplicationKey → Application`.
4. 4 grudnia o 10:00 program wysyłający przypomnienia (codziennie o 10:00) wysyła e-mail: „Czy firma odpowiedziała?”.  
   Wiersze: `ORG06_Reminder` 1 (zmiana).
5. 5 grudnia Katarzyna odpowiada: brak odpowiedzi (cisza), etap „po wysłaniu CV”. To zgłoszenie wyniku – wskazuje aplikację i przypomnienie; liczba dni od aplikacji zapisuje się sama.  
   Wiersze: `ORG06_RecruitmentReport` 1 (nowy wiersz), `ORG06_Reminder` 1 (zmiana).  
   Połączenia: `RecruitmentReport.ApplicationKey → Application`; `RecruitmentReport.ReminderKey → Reminder`.
6. Zgłoszenie przechodzi 4 sprawdzenia (człowiek czy bot, dowód aplikacji, urządzenie, fala zgłoszeń) i dostaje ocenę „Przyjęte” z wagą 0,9.  
   Wiersze: `ORG07_ReportCheck` 2 (nowy wiersz), `ORG07_ReportVerdict` 1 (nowy wiersz).  
   Połączenia: `ReportCheck.RecruitmentReportKey → RecruitmentReport`; `ReportVerdict.RecruitmentReportKey → RecruitmentReport`.
7. Wpływ na Trust Score: przy najbliższym liczeniu (1 stycznia) zgłoszenie wejdzie do sygnału 4 „Zgłoszenia ciszy na 100 aplikacji” z wagą 0,9. Wynik zmieni się o ułamek punktu (część 3, „Ile znaczy jedno zgłoszenie”), a karta firmy już następnej nocy pokaże o jedno zgłoszenie ciszy więcej.

### 4.5. Comiesięczne liczenie Trust Score (1 grudnia)

Pierwszego dnia miesiąca programy liczą sygnały, wynik i publikują go. Każde przeliczenie to nowe wiersze – stare zostają, więc widać historię.

1. 2:00 – stan firmy na dzień i 6 wartości sygnałów, każda z punktami.  
   Wiersze: `ORG08_SignalSnapshot` 2 (nowy wiersz), `ORG08_SignalValue` 4 (nowy wiersz).  
   Połączenia: `SignalValue.SignalSnapshotKey → SignalSnapshot`; `SignalValue.SignalTypeKey → SignalType`.
2. 3:00 – wynik metodą 1.0: suma punktów × wag = 41, pewność 0,70; 3 powody.  
   Wiersze: `ORG08_TrustScore` 1 (nowy wiersz), `ORG08_ScoreReason` 2 (nowy wiersz).  
   Połączenia: `TrustScore.SignalSnapshotKey → SignalSnapshot`; `TrustScore.ScoringMethodKey → ScoringMethod`; `ScoreReason.TrustScoreKey → TrustScore`.
3. 3:05 – publikacja: pewność ≥ 0,6, więc stan „Opublikowany”. Kadry Przykład (pewność 0,32) dostaje stan „Za mało danych”.  
   Wiersze: `ORG08_PublishedScore` 1 (nowy wiersz), `ORG08_PublishedScore` 2 (nowy wiersz).  
   Połączenia: `PublishedScore.TrustScoreKey → TrustScore`; `PublishedScore.EmployerKey → Employer`.
4. Co noc o 2:00 – karta firmy bierze wynik z aktualnej publikacji i bieżące liczby.  
   Wiersze: `ORG08_EmployerScoreCard` 1 (zmiana (co noc)).  
   Połączenia: `EmployerScoreCard.PublishedScoreKey → PublishedScore`.

### 4.6. Fala fałszywych zgłoszeń

8 grudnia wieczorem ktoś zakłada 12 kont i z każdego zgłasza „cisza” o ogłoszeniu Przykład Logistyka, żeby obniżyć jej wynik. Sprawdzenia i moderator to zatrzymują – wynik się nie zmienia.

1. 19:54–22:28: 12 nowych kont, każde od razu zaznacza aplikację i zgłasza ciszę (0 dni od aplikacji).  
   Wiersze: `ORG06_AppUser` 8 (nowy wiersz), `ORG06_RecruitmentReport` 2 (nowy wiersz).  
   Połączenia: `Application.AppUserKey → AppUser`; `RecruitmentReport.ApplicationKey → Application`.
2. Sprawdzenia: platforma nie potwierdziła żadnej aplikacji, wszystkie zgłoszenia z jednego urządzenia. Ocena: „Do moderacji” – takie zgłoszenie jeszcze się nie liczy.  
   Wiersze: `ORG07_ReportCheck` 6 (nowy wiersz), `ORG07_ReportVerdict` 2 (nowy wiersz).  
   Połączenia: `ReportCheck.RecruitmentReportKey → RecruitmentReport`.
3. 23:05 – program wykrywający fale podnosi alert i otwiera sprawę dla moderatora; teczkę sprawy przygotowuje AI.  
   Wiersze: `ORG07_AbuseAlert` 1 (nowy wiersz), `ORG09_ModerationCase` 2 (nowy wiersz), `ORG09_CaseFile` 1 (nowy wiersz).  
   Połączenia: `AlertReport.AbuseAlertKey → AbuseAlert (12 wierszy: które zgłoszenia)`; `ModerationCase.AbuseAlertKey → AbuseAlert`.
4. 9 grudnia 9:30 – moderatorka Anna Nowak potwierdza nadużycie: zgłoszenia odrzucone (waga 0), konta wyłączone, wszystko w dzienniku audytu.  
   Wiersze: `ORG09_ModeratorDecision` 1 (nowy wiersz), `ORG07_ReportVerdict` 3 (nowy wiersz), `ORG06_AppUser` 8 (zmiana), `ORG10_AuditEntry` 2 (nowy wiersz).  
   Połączenia: `ModeratorDecision.ModerationCaseKey → ModerationCase`; `AuditEntry.UserSessionKey → UserSession`.
5. Druga, odwrotna fala jest w danych do ściągawek: 5 grudnia 4 nowe konta zgłaszają „zatrudnienie” w firmie Transport Kowalczyk. Jej pierwszy wynik (6 grudnia) dostaje stan „Wstrzymany do decyzji moderatora”, a po odrzuceniu fali – „Za mało danych”.  
   Wiersze: `ORG08_PublishedScore` 4 (nowy wiersz), `ORG08_PublishedScore` 5 (nowy wiersz).

### 4.7. Firma odwołuje się od wyniku

Ewa Kowalska z Przykład Logistyka uważa, że część „powtórek” to ogłoszenia z innego magazynu.

1. Ewa ma konto w tej samej tabeli kont co użytkownicy nakładki; jest przedstawicielką firmy (sprawdzoną 10 grudnia).  
   Wiersze: `ORG09_EmployerRepresentative` 1 (nowy wiersz).  
   Połączenia: `EmployerRepresentative.AppUserKey → AppUser`; `EmployerRepresentative.EmployerKey → Employer`.
2. Odwołanie dotyczy konkretnej publikacji wyniku; dołącza plik.  
   Wiersze: `ORG09_Appeal` 1 (nowy wiersz), `ORG09_AppealAttachment` 1 (nowy wiersz).  
   Połączenia: `Appeal.PublishedScoreKey → PublishedScore`; `Appeal.EmployerRepresentativeKey → EmployerRepresentative`.
3. Sprawa dla moderatora z terminem 14 dni, teczka i prowadząca.  
   Wiersze: `ORG09_ModerationCase` 1 (nowy wiersz), `ORG09_CaseAssignment` 2 (nowy wiersz).  
   Połączenia: `ModerationCase.AppealKey → Appeal`; `CaseAssignment.AppUserKey → AppUser`.
4. Decyzja: „Uznano częściowo” – dwie publikacje dotyczyły innego magazynu, liczba powtórek zostanie przeliczona przy najbliższym liczeniu.  
   Wiersze: `ORG09_ModeratorDecision` 2 (nowy wiersz).  
   Połączenia: `ModeratorDecision.ModerationCaseKey → ModerationCase`.

### 4.8. Wniosek RODO: „pokażcie, co o mnie macie”

Skoro zapisujemy imię, nazwisko i e-mail, musimy obsłużyć wnioski RODO. Katarzyna prosi o kopię danych (art. 15).

1. Wniosek z terminem miesiąca i stanem „Przyjęty”.  
   Wiersze: `ORG09_PrivacyRequest` 1 (nowy wiersz), `ORG09_PrivacyRequestStatusChange` 1 (nowy wiersz).  
   Połączenia: `PrivacyRequest.AppUserKey → AppUser`.
2. Zakres: których kategorii danych dotyczy (aplikacje, zgody).  
   Wiersze: `ORG09_PrivacyRequestScope` 1 (nowy wiersz), `ORG09_PrivacyRequestScope` 2 (nowy wiersz).  
   Połączenia: `PrivacyRequestScope.PrivacyRequestKey → PrivacyRequest`; `PrivacyRequestScope.DataCategoryKey → DataCategory`.
3. Programy-właściciele danych dostają zadania w kolejce i zapisują, co zrobiły.  
   Wiersze: `ORG10_TaskQueueItem` 3 (nowy wiersz), `ORG09_PrivacyAction` 1 (nowy wiersz).  
   Połączenia: `PrivacyAction.PrivacyRequestScopeKey → PrivacyRequestScope`; `PrivacyAction.TaskQueueItemKey → TaskQueueItem`.
4. 15 grudnia – wniosek zrealizowany; wydanie kopii danych jest w dzienniku audytu.  
   Wiersze: `ORG09_PrivacyRequestStatusChange` 2 (nowy wiersz), `ORG10_AuditEntry` 5 (nowy wiersz).

