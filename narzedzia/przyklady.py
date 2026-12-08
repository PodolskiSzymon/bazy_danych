"""Przykład na danych przy każdej tabeli – jeden spójny zestaw wierszy dla całej bazy.

Wiersze idą za wspólnym przykładem z opisów: firma „Przykład Logistyka sp. z o.o.” z Krakowa, agencja „Kadry
Przykład”, ogłoszenie „Magazynier/ka” na pracuj.pl i OLX, osoba, która aplikuje i zgłasza ciszę. Klucze obce
wskazują na wiersze z tego samego zestawu, więc całość da się wstawić do bazy i sprawdzić (generator robi z niej
skrypt INSERT).

p(tabela, wstęp, koniec, ...):
  wiersze   – krotki w kolejności kolumn tabeli, z kluczem głównym na początku; dla tabel z wierszami startowymi
              (słowników) pomijamy je – przykład bierze wiersze startowe, a „dodatkowe” dopisuje do nich,
  pokaz     – które kolumny pokazać (domyślnie wszystkie oprócz CLOB),
  znaczy    – zdanie przy każdym pokazanym wierszu (kolumna „co to znaczy”),
  ile       – ile pierwszych wierszy pokazać (reszta jako „… i jeszcze N wierszy”),
  klucze    – pokaż tylko wiersze o tych kluczach.
Daty: 'RRRR-MM-DD', daty z godziną: 'RRRR-MM-DD GG:MM'. Nazwy firm i wszystkie liczby są wymyślone; adresy API
mają domenę .example, bo też są wymyślone.
"""
from datetime import datetime, timedelta

import trust_score as ts  # wzór Trust Score – te same liczby na stronie, w przykładach i w opisie
from organizmy import ORGANIZMY, program  # numer programu z mapy warstw, np. program("importer-ogloszen")
from opisy_organizmow import tu  # „z organizmu 8” w organizmie 8 → „z tego organizmu”

_ORGANIZM_TABELI = {t["name"]: o["id"] for o in ORGANIZMY for t in o["tables"]}

PRZYKLADY = {}


def p(tabela, wstep, koniec, wiersze=None, pokaz=None, dodatkowe=None, znaczy=None, ile=None, klucze=None):
    nr = _ORGANIZM_TABELI[tabela]
    wstep, koniec, znaczy = tu(wstep, nr), tu(koniec, nr), tu(znaczy, nr)
    PRZYKLADY[tabela] = {"wstep": wstep, "koniec": koniec, "wiersze": wiersze, "pokaz": pokaz,
                         "dodatkowe": dodatkowe or [], "znaczy": znaczy, "ile": ile, "klucze": klucze}


# Jak podpisać numer klucza obcego, np. „1 (pracuj.pl)”. {Kolumna>} = podpis wiersza, na który kolumna wskazuje.
# Bez wpisu: pierwsza kolumna z końcówką Name; pusty napis = sam numer.
ETYKIETY = {
    "APIVersion": "{PlatformAPIKey>} {VersionLabel}",
    "APIEndpoint": "{HTTPMethodKey>} {EndpointPath}",
    "EndpointResponse": "{APIEndpointKey>} → {HTTPStatusCode}",
    "EndpointData": "{DataPath}",
    "DataDelivery": "{StartedAt}",
    "RawRecord": "rekord {ExternalRecordId}",
    "EmployerAccount": "{SourcePlatformKey>} {ExternalAccountId}",
    "Currency": "{CurrencyCode}",
    "PKDCode": "{PKDSymbol}",
    "JobPosting": "{PostingTitle}",
    "PostingVersion": "wersja {VersionNumber}",
    "BoilerplatePattern": "{BoilerplateTypeKey>}",
    "SimilarityMethodVersion": "{SimilarityMethodKey>} {VersionLabel}",
    "PostingFamily": "{FamilyLabel}",
    "Application": "",
    "ConsentTextVersion": "wersja {VersionLabel}",
    "Reminder": "przypomnienie {ReminderNumber}",
    "RecruitmentReport": "",
    "VerdictRuleSet": "wersja {VersionLabel}",
    "DeviceFingerprint": "{FingerprintHash}",
    "AbuseAlert": "",
    "SignalSnapshot": "stan z {SnapshotDate}",
    "ScoringMethod": "wersja {MethodVersion}",
    "TrustScore": "wynik {ScoreValue}",
    "AppUser": "{FirstName} {LastName}",
    "UserSession": "{StartedAt}",
    "EmployerScoreCard": "", "PostingCard": "",
    "Appeal": "", "AppealAttachment": "{FileName}", "ModerationCase": "", "CaseFile": "", "CaseAssignment": "",
    "ModeratorDecision": "",
    "PrivacyRequest": "{PrivacyRequestTypeKey>}", "PrivacyRequestScope": "{DataCategoryKey>}", "PrivacyAction": "",
    "BadgeViewDaily": "", "PublicReport": "{ReportTitle}", "PublicReportVersion": "wersja {VersionNumber}",
    "ReportFigure": "",
    "ParameterValue": "", "JobSchedule": "{CronExpression}", "JobRun": "{StartedAt}", "TaskQueueItem": "{TaskTypeKey>}",
    "SystemAlert": "",
    "AIModelPrice": "", "PromptVersion": "{PromptName} {VersionLabel}", "AIResponseCache": "", "AIUsageLog": "",
    "AIBudget": "",
    "UserSession": "", "AuditEntry": "",
}


# ───────────── 1. Źródło danych: platforma, API i endpointy ─────────────
p("PlatformType", "Przykład na danych – cała lista rodzajów:",
  "Numer rodzaju (`PlatformTypeKey`) to zwykły numer wiersza. Tabela `PlatformClassification` zapisuje tylko ten "
  "numer: pracuj.pl ma rodzaj 1, a OLX – rodzaje 2 i 1. Nowy rodzaj, np. aplikacja mobilna z ofertami, to jeden nowy "
  "wiersz: 7 – „Aplikacja mobilna z ofertami”. Żadnej tabeli nie trzeba przebudowywać.")
p("PlatformClassification", "Przykład na danych – rodzaje dwóch platform:",
  "OLX ma dwa wiersze, bo jest dwóch rodzajów naraz – jak lekarz, który jest chirurgiem i onkologiem. Rodzaj główny "
  "(`IsMainType` = 1) może być tylko jeden: drugiego wiersza OLX z flagą 1 baza nie przyjmie. Nie przyjmie też drugi "
  "raz tej samej pary „platforma – rodzaj”.",
  znaczy=["pracuj.pl to portal z ofertami pracy", "OLX to głównie serwis ogłoszeń drobnych…",
          "…a dodatkowo portal z ofertami pracy (dział OLX Praca)"])
p("SourcePlatform", "Przykład na danych – dwie platformy, z których bierzemy dane:",
  "Inne tabele nie powtarzają nazwy platformy, tylko zapisują jej numer: `SourcePlatformKey` = 1 znaczy pracuj.pl w "
  "każdej tabeli bazy – w adresach, umowach, API i kontach firm. Drugiej platformy o nazwie "
  "„OLX” baza nie przyjmie.")
p("PlatformDomain", "Przykład na danych – adresy dwóch platform:",
  "pracuj.pl ma dwa aktualne adresy, ale główny jest jeden (`IsMainDomain` = 1). Załóżmy, że 15 października OLX "
  "przestał używać adresu praca.olx.pl: nie usuwamy go, tylko zamykamy – data końca i flaga 0. Dzięki temu wiemy, "
  "skąd przychodziły dane przed tą datą. Drugiego aktualnego wiersza z adresem olx.pl baza nie przyjmie.",
  wiersze=[(1, 1, "pracuj.pl", 1, "2026-10-01", None, 1),
           (2, 1, "it.pracuj.pl", 0, "2026-10-01", None, 1),
           (3, 2, "olx.pl", 1, "2026-10-01", None, 1),
           (4, 2, "praca.olx.pl", 0, "2026-10-01", "2026-10-15", 0)])
p("PlatformMarket", "Przykład na danych – w jakich krajach działają dwie platformy:",
  "Para „OLX – Portugalia” nie ma daty początku, bo nie wiemy, od kiedy OLX tam działa – ta kolumna może być pusta. "
  "Załóżmy, że pracuj.pl publikował też oferty na Ukrainie, ale z końcem października przestał: ten wiersz dostał "
  "datę końca i flagę 0. Gdy pracuj.pl tam wróci, powstanie nowy wiersz z flagą 1.",
  wiersze=[(1, 1, 1, "2026-10-01", None, 1),
           (2, 2, 1, "2026-10-01", None, 1),
           (3, 2, 4, "2026-10-01", None, 1),
           (4, 2, 5, None, None, 1),
           (5, 1, 6, "2026-10-01", "2026-10-31", 0)])
p("PartnerAgreement", "Przykład na danych – trzy etapy umowy z pracuj.pl:",
  "Tak jak w przykładzie prowadzącego z lekarzem, który przechodzi między klinikami: dwa wiersze są zamknięte (flaga 0 "
  "i data końca), jeden jest aktualny (flaga 1). Starych etapów nie usuwamy. Gdyby ktoś chciał dać flagę 1 drugiemu "
  "wierszowi pracuj.pl, baza tego nie przyjmie. Flaga `HasDataProcessingAgreement` mówi, czy na danym etapie mamy "
  "umowę powierzenia danych osobowych (wymaga jej RODO, gdy dane o ludziach naprawdę płyną). W negocjacjach dane nie "
  "płyną, więc jest 0. Pilotaż to już prawdziwe dane – log aplikacji kandydatów – dlatego umowę podpisaliśmy "
  "30 października, dzień przed pilotażem (`SignedDate`), i od pilotażu flaga ma 1.",
  wiersze=[(1, 1, 1, None, "2026-10-01", "2026-10-31", 0, 0),
           (2, 1, 2, "2026-10-30", "2026-11-01", "2026-12-31", 0, 1),
           (3, 1, 3, "2026-12-20", "2027-01-01", None, 1, 1)],
  pokaz=["PartnerAgreementKey", "SourcePlatformKey", "AgreementStatusKey", "SignedDate", "ValidFrom", "ValidTo",
         "IsCurrent", "HasDataProcessingAgreement"])
p("AgreementStatus", "Przykład na danych – lista etapów umowy:",
  "Historia umowy z pracuj.pl (`PartnerAgreement`) używa trzech pierwszych: 1 – Negocjacje, 2 – Pilotaż, 3 – Aktywna. "
  "Gdy umowa zostanie zawieszona, powstanie nowy wiersz z etapem 4, a etap 3 dostanie datę końca.")
p("Country", "Przykład na danych – lista krajów:",
  "Kod kraju (`CountryCode`) to tekst z dokładnie dwiema wielkimi literami – „pl” albo „P1” baza odrzuci. Numerem "
  "wiersza jest `CountryKey`, a nie kod: tabele `PlatformMarket`, `Employer` i `Location` zapisują `CountryKey` = 1, "
  "czyli Polskę.")
p("APIType", "Przykład na danych – lista rodzajów API:",
  "API pracuj.pl (`PlatformAPI`, wiersz 1) ma rodzaj 1 – REST, a kanał ofert OLX (wiersz 2) – rodzaj 6 – kanał RSS.")
p("DataFormat", "Przykład na danych – lista formatów:",
  "Ani nazwa, ani typ MIME nie mogą się powtórzyć. API pracuj.pl przesyła domyślnie JSON (1), a kanał OLX – XML (2). "
  "Ten sam numer formatu zapisujemy przy każdej możliwej odpowiedzi endpointu (`EndpointResponse`).")
p("AuthMethod", "Przykład na danych – lista sposobów zabezpieczenia:",
  "API pracuj.pl wymaga klucza API (1), a kanał ofert OLX nie ma zabezpieczenia (5). Samego klucza nie ma w bazie – "
  "jest tylko informacja, jakim sposobem się logujemy.")
p("PlatformAPI", "Przykład na danych – dwa kanały wymiany danych:",
  "Każda kolumna z końcówką Key to numer z innej tabeli – w nawiasie jest to, co ten numer znaczy. pracuj.pl ma "
  "„Partner API”: REST, JSON, klucz API, to my pytamy o dane. OLX nie ma z nami umowy, więc czytamy jego publiczny "
  "kanał ofert w XML, bez zabezpieczenia. Gdy pracuj.pl doda drugie API, będzie to po prostu trzeci wiersz z "
  "`SourcePlatformKey` = 1.",
  wiersze=[(1, 1, 1, 1, 1, 1, "Partner API", "https://api.pracuj.example/docs"),
           (2, 2, 6, 2, 5, 1, "Kanał ofert pracy", None)],
  pokaz=["PlatformAPIKey", "SourcePlatformKey", "APITypeKey", "DataFormatKey", "AuthMethodKey", "APIDirectionKey",
         "PlatformAPIName"])
p("APIDirection", "Przykład na danych – oba kierunki:",
  "Oba kanały z przykładu (`PlatformAPI`) mają kierunek 1 – sami pytamy o dane. Powiadomienie wysyłane przez "
  "platformę (webhook) miałoby kierunek 2.")
p("APIVersion", "Przykład na danych – wersje obu kanałów:",
  "„Partner API” pracuj.pl ma dwie wersje. Z v2 korzystamy teraz (`IsInUse` = 1), a v1 platforma wyłączy 30 czerwca "
  "2027. Drugiej używanej wersji tego samego API baza nie przyjmie, a daty wyłączenia wcześniejszej niż data wydania – "
  "też nie. Nazwa „v1” może się powtórzyć w API innej platformy, ale w jednym API jest tylko raz.",
  wiersze=[(1, 1, "v1", "2023-03-01", "2027-06-30", 0),
           (2, 1, "v2", "2025-09-01", None, 1),
           (3, 2, "1.0", "2024-05-01", None, 1)])
p("EnvironmentType", "Przykład na danych – oba rodzaje środowisk:",
  "Wersja v2 API pracuj.pl ma oba środowiska (`APIEnvironment`): testowe (1) i produkcyjne (2).")
p("APIEnvironment", "Przykład na danych – środowiska wersji API (adresy są wymyślone):",
  "Wersja v2 ma osobny adres testowy i produkcyjny, każdy z własnym limitem zapytań na minutę. W adresie nie ma numeru "
  "wersji – jest w ścieżce endpointu, więc pełny adres to adres bazowy i ścieżka, np. https://api.pracuj.example + "
  "/v2/jobs. Para „wersja – rodzaj środowiska” nie może się powtórzyć: drugiego środowiska produkcyjnego dla v2 baza "
  "nie przyjmie. Każda dostawa danych zapisuje, którego środowiska użyła (organizm 2).",
  wiersze=[(1, 2, 1, "https://sandbox.api.pracuj.example", 60),
           (2, 2, 2, "https://api.pracuj.example", 600),
           (3, 1, 2, "https://api.pracuj.example", 300),
           (4, 3, 2, "https://rss.olx.example", None)])
p("HTTPMethod", "Przykład na danych – lista metod:",
  "Endpointy z przykładu (`APIEndpoint`) to głównie GET – pobranie danych. Prośba o przypomnienie dla kandydata to "
  "POST – wysłanie danych do platformy.")
p("DataSubject", "Przykład na danych – lista rodzajów danych:",
  "Endpoint /v2/jobs zwraca ogłoszenia (2), a /v2/applications – aplikacje kandydatów (4). Ten sam numer jest przy "
  "naszych nazwach pól (`CanonicalField`): „Wynagrodzenie od” dotyczy ogłoszenia.")
p("APIEndpoint", "Przykład na danych – endpointy obu kanałów:",
  "Ogłoszenia w wersji v2 są pod /v2/jobs, a w starej v1 – pod /v1/offers, dlatego endpoint należy do wersji, a nie do "
  "całego API. Ta sama ścieżka z tą samą metodą może być w jednej wersji tylko raz. `IsPaginated` = 1 znaczy, że "
  "wyniki przychodzą stronami, więc program musi pobrać kolejne strony.",
  wiersze=[(1, 2, 1, 2, "/v2/jobs", 1, "Nowe i zmienione ogłoszenia"),
           (2, 2, 1, 1, "/v2/employers/{id}", 0, "Dane jednego konta firmy"),
           (3, 2, 1, 4, "/v2/applications", 1, "Log aplikacji – ze skrótem e-maila kandydata"),
           (4, 2, 2, 4, "/v2/applications/verify", 0, "Pytanie, czy aplikacja naprawdę była"),
           (5, 1, 1, 2, "/v1/offers", 1, "Ogłoszenia – stara wersja"),
           (6, 3, 1, 2, "/praca/rss", 0, "Kanał nowych ofert pracy OLX")],
  pokaz=["APIEndpointKey", "APIVersionKey", "HTTPMethodKey", "DataSubjectKey", "EndpointPath", "IsPaginated"])
p("EndpointResponse", "Przykład na danych – możliwe odpowiedzi trzech endpointów:",
  "GET /v2/jobs może odpowiedzieć na trzy sposoby: 200 (są dane), 429 (za dużo zapytań) albo 401 (zły klucz). Kod "
  "HTTP jest tekstem z trzech cyfr, a nie liczbą – to kod, a nie ilość. Przy odpowiedzi z błędem "
  "(`IsErrorResponse` = 1) program wie, że ma zapisać błąd dostawy, a nie szukać danych.",
  wiersze=[(1, 1, "200", 1, 0, "Lista ogłoszeń"),
           (2, 1, "429", 1, 1, "Za dużo zapytań – trzeba poczekać"),
           (3, 1, "401", 1, 1, "Odrzucony klucz API"),
           (4, 3, "200", 1, 0, "Lista aplikacji"),
           (5, 6, "200", 2, 0, "Lista ofert w XML")])
p("FieldDataType", "Przykład na danych – lista typów pól:",
  "W odpowiedzi GET /v2/jobs (`EndpointData`) pole salary ma typ 8 – Obiekt, bo zawiera inne pola, a salary.from – "
  "typ 3 – Liczba dziesiętna.")
p("EndpointData", "Przykład na danych – pola w odpowiedziach:",
  "Pole salary to obiekt, w którym są pola from, to i currency. To, że są wewnątrz salary, widać w ścieżce "
  "(`DataPath`): salary.from, salary.to, salary.currency – nie potrzeba do tego klucza obcego do tej samej tabeli. "
  "Ścieżka nie może się powtórzyć w jednej odpowiedzi.",
  wiersze=[(1, 1, "id", "id", 1, 1, "1004567"),
           (2, 1, "title", "title", 1, 1, "Magazynier/ka – praca od zaraz"),
           (3, 1, "salary", "salary", 8, 0, None),
           (4, 1, "from", "salary.from", 3, 0, "5200"),
           (5, 1, "to", "salary.to", 3, 0, "6000"),
           (6, 1, "currency", "salary.currency", 1, 0, "PLN"),
           (7, 4, "applied_at", "applied_at", 6, 1, "2026-11-04T17:20:00Z"),
           (8, 5, "wynagrodzenie_min", "wynagrodzenie_min", 2, 0, "500000")],
  pokaz=["EndpointDataKey", "EndpointResponseKey", "DataName", "DataPath", "FieldDataTypeKey",
         "ExampleValue"])
p("CanonicalField", "Przykład na danych – nasze nazwy pól:",
  "Nasza nazwa jest jedna, niezależnie od platformy: „Wynagrodzenie od” (1) to i salary.from z pracuj.pl, i "
  "wynagrodzenie_min z OLX – zobacz `FieldMapping`.")
p("FieldMapping", "Przykład na danych – trzy pola platform przypisane do naszych nazw:",
  "Dwa różne pola – salary.from z pracuj.pl i wynagrodzenie_min z OLX – prowadzą do jednej naszej nazwy "
  "„Wynagrodzenie od”. OLX podaje kwotę w groszach, więc zapisujemy regułę przeliczenia. Dalsze organizmy korzystają "
  "już tylko z naszych nazw i nie muszą wiedzieć, jak nazywa je każda platforma.",
  wiersze=[(1, 4, 1, None),
           (2, 8, 1, "grosze na złote: /100"),
           (3, 7, 4, "czas UTC na czas polski")])

# ───────────── 4. Odbiór danych z platformy ─────────────
p("DeliveryMode", "Przykład na danych – lista sposobów dostawy:",
  "Wszystkie dostawy z przykładu (`DataDelivery`) mają sposób 1 – sami pobieramy dane o ustalonej porze.")
p("DeliveryStatus", "Przykład na danych – lista wyników dostawy:",
  "Dostawa z 3 listopada o 6:00 skończyła się wynikiem 3 – Zakończona częściowo (2 ze 120 rekordów odrzucone), a ta o "
  "7:00 – wynikiem 4 – Nieudana (`DataDelivery`).")
p("DataDelivery", "Przykład na danych – cztery dostawy z pracuj.pl:",
  "Dostawa 1 to poranne pobranie ogłoszeń: przyszło 120 rekordów, przyjęliśmy 118. Dostawa 2 godzinę później się nie "
  "udała (za dużo zapytań) – też ją zapisujemy, żeby wiedzieć, że wtedy nie mamy danych. Dostawy 3 i 4 to aplikacje "
  "kandydatów. Wszystkie przyszły ze środowiska produkcyjnego wersji v2 (`APIEnvironmentKey` = 2) – dane z "
  "testowego miałyby 1 i nie wymieszałyby się z prawdziwymi. Baza nie przyjmie więcej przyjętych rekordów niż "
  "otrzymanych ani końca przed początkiem.",
  wiersze=[(1, 1, 2, 1, 3, "2026-11-03 06:00", "2026-11-03 06:02", 120, 118),
           (2, 1, 2, 1, 4, "2026-11-03 07:00", "2026-11-03 07:00", 0, 0),
           (3, 3, 2, 1, 2, "2026-11-04 19:00", "2026-11-04 19:01", 35, 35),
           (4, 3, 2, 1, 2, "2026-11-05 19:00", "2026-11-05 19:01", 28, 28)],
  pokaz=["DataDeliveryKey", "APIEndpointKey", "APIEnvironmentKey", "DeliveryStatusKey", "StartedAt", "FinishedAt",
         "RecordsReceived", "RecordsAccepted"])
p("RawRecord", "Przykład na danych – cztery surowe rekordy (treść i skrót skrócone):",
  "Rekord 1 to ogłoszenie „Magazynier/ka” firmy Przykład Logistyka. Rekordom 2 i 3 brakuje wymaganych pól – i tak je "
  "zapisujemy, a błędy są w `DeliveryError`. Po skrócie treści (`PayloadHash`) program poznaje, że platforma "
  "przysłała drugi raz dokładnie to samo.",
  wiersze=[(1, 1, "1004567", '{"id": "1004567", "title": "Magazynier/ka – praca od zaraz", "salary": {…}}',
            "9f2c41ab…e07d", "2026-11-03 06:01"),
           (2, 1, "1004568", '{"id": "1004568", "title": null, …}', "51d0c8e2…a913", "2026-11-03 06:01"),
           (3, 1, "1004571", '{"id": "1004571", "employer_id": null, …}', "07be33f1…c4d2", "2026-11-03 06:01"),
           (4, 3, "APP-88213", '{"candidate_email_hash": "c3f9a7e1…", "job_id": "1004567", …}', "d41e9b07…5a6c",
            "2026-11-04 19:00")],
  pokaz=["RawRecordKey", "DataDeliveryKey", "ExternalRecordId", "RecordPayload", "PayloadHash", "ReceivedAt"])
p("DeliveryError", "Przykład na danych – trzy błędy:",
  "Błędy 1 i 2 dotyczą pojedynczych rekordów z dostawy 1. Błąd 3 dotyczy całej dostawy 2, dlatego `RawRecordKey` "
  "jest pusty – żaden rekord nie przyszedł.",
  wiersze=[(1, 1, 2, 1, "Brak pola title", "2026-11-03 06:01"),
           (2, 1, 3, 1, "Brak pola employer_id", "2026-11-03 06:01"),
           (3, 2, None, 4, "Odpowiedź 429: za dużo zapytań", "2026-11-03 07:00")])
p("ErrorType", "Przykład na danych – lista rodzajów błędów:",
  "W przykładzie (`DeliveryError`) są dwa błędy rodzaju 1 – brak wymaganego pola – i jeden rodzaju 4 – przekroczony "
  "limit zapytań.")

# ───────────── 5. Konto firmy na platformie ─────────────
p("AccountType", "Przykład na danych – lista rodzajów konta:",
  "Konto 77120 na pracuj.pl ma rodzaj 1 – Firma, a konto „Praca od zaraz – Kraków” na OLX – rodzaj 2 – Agencja "
  "rekrutacyjna (`EmployerAccount`).")
p("AccountStatus", "Przykład na danych – lista stanów konta:",
  "Wszystkie wersje kont z przykładu (`EmployerAccountVersion`) mają stan 1 – Aktywne. Gdyby platforma zawiesiła "
  "konto, powstałaby nowa wersja ze stanem 2.")
p("EmployerAccount", "Przykład na danych – trzy konta na platformach:",
  "Konto łączy firmę z platformą: konto 1 to Przykład Logistyka na pracuj.pl, a konto 2 – agencja Kadry Przykład na "
  "OLX. Konto 3 prowadzi osoba prywatna, więc firmy nie ma (puste). Konto 1 i konto 3 mają ten sam numer 77120, ale na "
  "różnych platformach – to dwa różne konta, więc baza je przyjmie; nie przyjmie drugiego konta 77120 na pracuj.pl. "
  "Nazwy konta tu nie ma, bo nazwa się zmienia – jest w wersjach konta.",
  wiersze=[(1, 1, 1, "77120", 1, "2026-11-03 06:01"),
           (2, 2, 2, "3108842", 2, "2026-11-03 09:15"),
           (3, 2, None, "77120", 3, "2026-11-05 12:40")])
p("EmployerAccountVersion", "Przykład na danych – wersje danych trzech kont:",
  "20 listopada konto 77120 zmieniło nazwę: pierwsza wersja dostała datę końca i flagę 0, a druga – z nową nazwą – "
  "flagę 1. Konto z OLX też podaje NIP 1234563218 – na tej podstawie organizm 3 połączy je z firmą. Drugiej aktualnej "
  "wersji tego samego konta baza nie przyjmie.",
  wiersze=[(1, 1, "Przykład Logistyka", "1234563218", "przyklad-logistyka.pl", 1, 0, "2026-11-03 06:01",
            "2026-11-20 10:00", 0, 1),
           (2, 1, "PL Logistics Kraków", "1234563218", "przyklad-logistyka.pl", 1, 0, "2026-11-20 10:00", None, 1, None),
           (3, 2, "Praca od zaraz – Kraków", "1234563218", None, 1, 0, "2026-11-03 09:15", None, 1, None),
           (4, 3, "Konto prywatne", None, None, 1, 0, "2026-11-05 12:40", None, 1, None)],
  pokaz=["EmployerAccountVersionKey", "EmployerAccountKey", "AccountName", "DeclaredNIP", "ValidFrom", "ValidTo",
         "IsCurrent"])

# ───────────── 6. Firma w rejestrach publicznych ─────────────
p("LegalForm", "Przykład na danych – cała lista form prawnych:",
  "`LegalFormKey` to zwykły numer wiersza. Kod 099 zapisany jako liczba zamieniłby się w 99, dlatego kod jest tekstem, "
  "a baza sprawdza, że ma dokładnie trzy cyfry. Dwie ostatnie formy nie mają jednego kodu, więc kolumna jest pusta. "
  "Firma Przykład Logistyka (`Employer`) ma formę 1 – spółka z o.o.")
p("PKDClassification", "Przykład na danych – dwie wersje klasyfikacji:",
  "Wszystkie kody w przykładzie (`PKDCode`) są z klasyfikacji 1 – PKD 2007. Kody z PKD 2025 będą osobnymi wierszami z "
  "`PKDClassificationKey` = 2, bo ten sam symbol może w nowej klasyfikacji znaczyć co innego.")
p("PKDCode", "Przykład na danych – trzy kody działalności:",
  "Symbol ma stały format: dwie cyfry, kropka, dwie cyfry, kropka, wielka litera – inny baza odrzuci. Symbol nie jest "
  "kluczem: kluczem jest `PKDCodeKey`, bo ten sam symbol może się pojawić w dwóch wersjach klasyfikacji.",
  wiersze=[(1, "52.10.B", "Magazynowanie i przechowywanie pozostałych towarów", 1),
           (2, "49.41.Z", "Transport drogowy towarów", 1),
           (3, "78.10.Z", "Działalność związana z wyszukiwaniem miejsc pracy i pozyskiwaniem pracowników", 1)])
p("EmployerIdentifier", "Przykład na danych – numery dwóch firm:",
  "Przykład Logistyka ma trzy numery, więc ma trzy wiersze – a nie trzy kolumny. Numer KRS 0000123456 zaczyna się od "
  "zer, dlatego numer jest tekstem. Ten sam numer tego samego rodzaju może być w bazie tylko raz: drugiego wiersza z "
  "NIP-em 1234563218 baza nie przyjmie.",
  wiersze=[(1, 1, 1, "1234563218", 1),
           (2, 1, 2, "123456785", 1),
           (3, 1, 3, "0000123456", 1),
           (4, 2, 1, "9876543210", 1)])
p("Employer", "Przykład na danych – dwie firmy:",
  "To dwie osobne firmy, choć jedna rekrutuje dla drugiej (organizm 3). Status Przykład Logistyka to teraz „W "
  "likwidacji” – zmienił się po sprawdzeniu w KRS 5 grudnia, a poprzedni status widać w historii sprawdzeń "
  "(`RegistryCheck`).",
  wiersze=[(1, "Przykład Logistyka sp. z o.o.", 1, 1, 3, "2019-03-12"),
           (2, "Kadry Przykład sp. z o.o.", 1, 1, 1, "2015-06-01")])
p("EmployerPKD", "Przykład na danych – działalności dwóch firm:",
  "Przykład Logistyka ma działalność główną (magazynowanie) i dodatkową (transport). Kadry Przykład kiedyś też "
  "zajmowała się transportem, ale od 2021 roku już nie – ten wiersz jest zamknięty, a nie usunięty. Główna "
  "działalność może być tylko jedna, a ta sama para „firma – kod” może być aktualna tylko raz.",
  wiersze=[(1, 1, 1, 1, "2019-03-12", None, 1),
           (2, 1, 2, 0, "2019-03-12", None, 1),
           (3, 2, 3, 1, "2015-06-01", None, 1),
           (4, 2, 2, 0, "2015-06-01", "2020-12-31", 0)])
p("IdentifierType", "Przykład na danych – lista rodzajów numerów:",
  "Numery z przykładu (`EmployerIdentifier`) są trzech rodzajów: NIP (1), REGON (2) i KRS (3). Opis formatu "
  "(`ValueFormat`) mówi programowi, jak sprawdzić numer.")
p("RegistryCheck", "Przykład na danych – trzy sprawdzenia firmy Przykład Logistyka:",
  "5 listopada KRS podał status „Aktywna”, a 5 grudnia – „W likwidacji”. Drugie sprawdzenie to nowy wiersz, pierwsze "
  "zostaje bez zmian, więc widać, kiedy status się zmienił. Biała lista VAT nie podaje statusu z naszej listy, więc "
  "ta kolumna jest pusta.",
  wiersze=[(1, 1, 1, "2026-11-05 10:00", 1, 1, "PRZYKŁAD LOGISTYKA SPÓŁKA Z OGRANICZONĄ ODPOWIEDZIALNOŚCIĄ"),
           (2, 1, 4, "2026-11-05 10:01", 1, None, "PRZYKŁAD LOGISTYKA SP. Z O.O."),
           (3, 1, 1, "2026-12-05 10:00", 1, 3,
            "PRZYKŁAD LOGISTYKA SPÓŁKA Z OGRANICZONĄ ODPOWIEDZIALNOŚCIĄ W LIKWIDACJI")],
  pokaz=["RegistryCheckKey", "EmployerKey", "PublicRegistryKey", "CheckedAt", "WasFound", "ReportedStatusKey"])
p("EmployerStatus", "Przykład na danych – lista statusów:",
  "Firma Przykład Logistyka (`Employer`) ma teraz status 3 – W likwidacji, a Kadry Przykład – 1 – Aktywna. Z tej samej "
  "listy zapisujemy, co podał rejestr przy sprawdzeniu.")
p("PublicRegistry", "Przykład na danych – lista rejestrów:",
  "Przy każdym rejestrze jest rodzaj numeru, po którym w nim szukamy: KRS – po numerze KRS (3), CEIDG i białą listę – "
  "po NIP (1). Limit zapytań na dzień jest pusty, bo go jeszcze nie znamy.")

# ───────────── 7. Powiązanie kont z firmą ─────────────
p("MatchMethod", "Przykład na danych – lista sposobów powiązania:",
  "Konto 77120 połączyliśmy z firmą sposobem 1 – Ten sam NIP, a konto z OLX z agencją – sposobem 3 – Decyzja "
  "moderatora (`AccountEmployerLink`).")
p("LinkEvidence", "Przykład na danych – dowody przy trzech powiązaniach:",
  "Powiązanie 1 ma dwa dowody, a powiązania 2 i 3 – po jednym. Dowód należy do powiązania (pary „konto – firma”), a "
  "nie do samego konta: gdy konto przenosimy do innej firmy, dowody starego powiązania zostają przy nim.",
  wiersze=[(1, 1, 1, "NIP 1234563218 w koncie i w rejestrze"),
           (2, 1, 3, "przyklad-logistyka.pl"),
           (3, 2, 1, "NIP 1234563218 w koncie i w rejestrze"),
           (4, 3, 4, "Adres w koncie to adres agencji z KRS")])
p("AccountEmployerLink", "Przykład na danych – powiązania dwóch kont:",
  "Konto z OLX najpierw połączyliśmy z Przykład Logistyka, bo podało ten sam NIP. 6 listopada moderator przeniósł je "
  "do agencji Kadry Przykład: stare powiązanie dostało datę rozłączenia i flagę 0, nowe – flagę 1. Konto może mieć "
  "tylko jedno aktywne powiązanie, a pewność (`MatchConfidence`) musi być między 0 a 1.",
  wiersze=[(1, 1, 1, 1, 0.98, "2026-11-03 06:05", None, 1),
           (2, 2, 1, 1, 0.9, "2026-11-03 09:20", "2026-11-06 14:00", 0),
           (3, 2, 2, 3, 1.0, "2026-11-06 14:00", None, 1)])
p("AgencyClient", "Przykład na danych – agencja i jej klient:",
  "Oba klucze prowadzą do tej samej tabeli firm: `AgencyEmployerKey` = 2 to agencja, a `ClientEmployerKey` = 1 – "
  "firma, dla której agencja rekrutuje. Baza nie przyjmie wiersza, w którym firma byłaby agencją sama dla siebie. Gdy "
  "współpraca się skończy, wiersz dostanie datę końca i flagę 0.",
  wiersze=[(1, 2, 1, "2026-11-01", None, 1)])
p("EvidenceType", "Przykład na danych – lista rodzajów dowodu:",
  "W przykładzie (`LinkEvidence`) są dowody trzech rodzajów: zgodny NIP (1), ta sama domena (3) i ten sam adres (4).")
p("LinkChange", "Przykład na danych – historia zmian powiązań:",
  "Pierwsze dwa połączenia zrobił program, dlatego `AppUserKey` jest pusty. Przeniesienie konta z OLX zrobił "
  "moderator (użytkownik 1) – zapisujemy, kto to zrobił i dlaczego. Wierszy w tej tabeli się nie poprawia ani nie "
  "usuwa.",
  wiersze=[(1, 1, 1, "2026-11-03 06:05", None, None),
           (2, 2, 1, "2026-11-03 09:20", None, None),
           (3, 2, 3, "2026-11-06 14:00", "Konto należy do agencji Kadry Przykład, która rekrutuje dla tej firmy", 1),
           (4, 3, 1, "2026-11-06 14:00", "Nowe powiązanie z agencją", 1)])
p("LinkChangeType", "Przykład na danych – lista rodzajów zmiany:",
  "W historii z przykładu (`LinkChange`) są trzy zmiany rodzaju 1 – Połączono i jedna rodzaju 3 – Przeniesiono do "
  "innej firmy.")

# ───────────── 8. Ogłoszenie i miejsce pracy ─────────────
p("PostingStatus", "Przykład na danych – lista stanów ogłoszenia:",
  "Ogłoszenie „Magazynier/ka” z listopada (`JobPosting`) ma stan 1 – Aktywne, a to samo stanowisko z października – "
  "stan 2 – Wygasłe.")
p("SeniorityLevel", "Przykład na danych – lista poziomów:",
  "Kolejność (`SeniorityRank`) pozwala porównać poziomy: Mid (3) jest wyżej niż Junior (2). Ogłoszenie "
  "„Specjalista/ka ds. planowania transportu” (`PostingSeniority`) szuka dwóch poziomów naraz: 2 i 3.")
p("JobPosting", "Przykład na danych – cztery ogłoszenia:",
  "Ogłoszenia 1, 3 i 4 opublikowało to samo konto 77120 z pracuj.pl, a ogłoszenie 2 – konto agencji na OLX. Agencja "
  "nie podała liczby osób ani daty końca, więc te kolumny są puste. Poziomów i trybów pracy tu nie ma, bo ogłoszenie "
  "może mieć ich kilka – są w osobnych tabelach.",
  wiersze=[(1, 1, "1004567", "Magazynier/ka – praca od zaraz", 1, 3, "2026-11-03", "2026-12-03", 1),
           (2, 2, "889120", "Magazynier/ka od zaraz – Kraków", 1, None, "2026-11-03", None, None),
           (3, 1, "1001890", "Magazynier/ka", 2, 3, "2026-10-02", "2026-11-01", None),
           (4, 1, "1004890", "Specjalista/ka ds. planowania transportu", 1, 1, "2026-11-10", "2026-12-10", None)],
  pokaz=["JobPostingKey", "EmployerAccountKey", "ExternalPostingId", "PostingTitle", "PostingStatusKey", "VacancyCount",
         "PublishedDate", "ExpiryDate"])
p("PostingSeniority", "Przykład na danych – poziomy jednego ogłoszenia:",
  "Ogłoszenie 4 szuka osoby na poziomie Junior albo Mid, więc ma dwa wiersze – jak lekarz z dwiema specjalizacjami. "
  "Ogłoszenie „Magazynier/ka” nie ma tu żadnego wiersza, bo firma nie podała poziomu. Ta sama para „ogłoszenie – "
  "poziom” może być tylko raz.",
  wiersze=[(1, 4, 2), (2, 4, 3)])
p("WorkMode", "Przykład na danych – lista trybów pracy:",
  "„Magazynier/ka” ma tryb 1 – Stacjonarna, a „Specjalista/ka ds. planowania transportu” – dwa tryby: 2 – Hybrydowa i "
  "3 – Zdalna (`PostingWorkMode`).")
p("PostingWorkMode", "Przykład na danych – tryby pracy czterech ogłoszeń:",
  "Trzy ogłoszenia magazyniera mają po jednym trybie, a ogłoszenie 4 – dwa naraz: hybrydowy albo zdalny. Gdyby tryb "
  "był kolumną w tabeli ogłoszeń, drugi tryb nie miałby gdzie się zmieścić.",
  wiersze=[(1, 1, 1), (2, 2, 1), (3, 3, 1), (4, 4, 2), (5, 4, 3)])
p("PostingLocation", "Przykład na danych – miejsca pracy ogłoszeń:",
  "Ogłoszenie 1 ma dwa miejsca pracy: Kraków (główne, flaga 1) i Wieliczkę. Główne miejsce może być tylko jedno – "
  "drugiego wiersza ogłoszenia 1 z flagą 1 baza nie przyjmie.",
  wiersze=[(1, 1, 1, 1), (2, 1, 2, 0), (3, 2, 1, 1), (4, 3, 1, 1), (5, 4, 1, 1)])
p("Location", "Przykład na danych – trzy miejscowości:",
  "Kraków ma urzędowy kod SIMC z rejestru TERYT – tekst z 7 cyfr, bo może zaczynać się od zera. Wieliczka nie ma "
  "jeszcze wpisanego kodu: kolumna może być pusta, a gdy ją uzupełnimy, baza nie pozwoli, żeby dwie miejscowości "
  "miały ten sam kod. Berlin leży za granicą, więc nie ma kodu SIMC ani polskiego województwa.",
  wiersze=[(1, "Kraków", "0950463", 6, 1),
           (2, "Wieliczka", None, 6, 1),
           (3, "Berlin", None, None, 2)])
p("Region", "Przykład na danych – początek listy województw:",
  "Kod województwa z rejestru TERYT (np. 12 – małopolskie) jest tekstem, a numerem wiersza jest `RegionKey`. Kraków i "
  "Wieliczka (`Location`) mają `RegionKey` = 6, czyli małopolskie. Każde województwo wskazuje kraj – Polskę (1); "
  "regiony innych krajów dopiszemy tak samo.", ile=6)

# ───────────── 9. Warunki zatrudnienia ─────────────
p("Currency", "Przykład na danych – lista walut:",
  "Widełki ogłoszenia „Magazynier/ka” (`PostingSalary`) są w złotych – `CurrencyKey` = 1. Kod waluty to tekst z "
  "trzech wielkich liter.")
p("ContractType", "Przykład na danych – lista rodzajów umowy:",
  "Ogłoszenie „Magazynier/ka” daje do wyboru umowę o pracę (1) albo umowę zlecenie (3) – zobacz `PostingSalary`.")
p("SalaryPeriod", "Przykład na danych – lista okresów:",
  "Umowa o pracę w ogłoszeniu „Magazynier/ka” ma kwoty miesięczne (2), a umowa zlecenie – za godzinę (1).")
p("PostingSalary", "Przykład na danych – widełki dwóch ogłoszeń:",
  "Ogłoszenie 1 daje do wyboru dwie umowy, więc ma dwa aktualne wiersze – po jednym na umowę. 24 listopada firma "
  "obniżyła widełki umowy o pracę: stary wiersz (1) dostał datę końca i flagę 0, a nowy (3) – flagę 1. Agencja na OLX "
  "nie podała kwot, więc wiersz 4 ma puste kwoty – brak widełek też jest informacją. Baza nie przyjmie kwoty „od” "
  "większej niż „do” ani kwot bez waluty i okresu.",
  wiersze=[(1, 1, 1, 5200, 6000, 1, 2, 1, "2026-11-03 06:01", "2026-11-24 06:00", 0),
           (2, 1, 3, 32, 36, 1, 1, 1, "2026-11-03 06:01", None, 1),
           (3, 1, 1, 4800, 5500, 1, 2, 1, "2026-11-24 06:00", None, 1),
           (4, 2, 1, None, None, None, None, None, "2026-11-03 09:20", None, 1)],
  pokaz=["PostingSalaryKey", "JobPostingKey", "ContractTypeKey", "SalaryFrom", "SalaryTo", "SalaryPeriodKey",
         "ValidFrom", "ValidTo", "IsCurrent"])
p("PostingBenefit", "Przykład na danych – benefity ogłoszenia „Magazynier/ka”:",
  "Dwa benefity to dwa wiersze. Ten sam benefit może być przy ogłoszeniu tylko raz.",
  wiersze=[(1, 1, 1), (2, 1, 2)])
p("Benefit", "Przykład na danych – lista benefitów:",
  "Każdy benefit należy do grupy: prywatna opieka medyczna – do grupy 1 (Zdrowie), karta sportowa – do grupy 2 (Sport "
  "i rekreacja). Nazwa benefitu nie może się powtórzyć.")
p("BenefitCategory", "Przykład na danych – lista grup benefitów:",
  "Grupy pozwalają porównać ogłoszenia, nawet gdy firmy nazywają benefity inaczej. Oba benefity ogłoszenia "
  "„Magazynier/ka” są z grup 1 i 2.")

# ───────────── 10. Wymagania i obowiązki ─────────────
p("RequirementLevel", "Przykład na danych – oba poziomy wymagania:",
  "W ogłoszeniu „Magazynier/ka” (`PostingRequirement`) prawo jazdy i uprawnienia UDT są wymagane (1), a angielski i "
  "komunikatywność – mile widziane (2).")
p("PostingResponsibility", "Przykład na danych – obowiązki ogłoszenia „Magazynier/ka”:",
  "Każdy obowiązek to osobny wiersz z jednym zdaniem. Zapisujemy też, jak go znaleźliśmy: oba znalazł model AI (3), "
  "więc w razie wątpliwości wiadomo, że trzeba je sprawdzić.",
  wiersze=[(1, 1, "Kompletowanie zamówień według listy", 3),
           (2, 1, "Rozładunek i przyjmowanie dostaw", 3)])
p("ProficiencyLevel", "Przykład na danych – lista poziomów znajomości:",
  "Poziom należy do grupy umiejętności: A2–C1 to poziomy języka (grupa 3), a „Podstawowy”–„Zaawansowany” – poziomy "
  "narzędzi (grupa 1). Wymaganie angielskiego w ogłoszeniu „Magazynier/ka” ma poziom 2 – B1.")
p("PostingRequirement", "Przykład na danych – wymagania ogłoszenia „Magazynier/ka”:",
  "Cztery wymagania to cztery wiersze. Poziom jest tylko przy języku, a lata doświadczenia – tylko przy uprawnieniach "
  "UDT, dlatego te kolumny mogą być puste. Ta sama umiejętność może być w ogłoszeniu tylko raz, a liczba lat nie może "
  "być ujemna.",
  wiersze=[(1, 1, 5, 1, None, None, 3),
           (2, 1, 6, 1, None, 1, 3),
           (3, 1, 2, 2, 2, None, 3),
           (4, 1, 3, 2, None, None, 3)],
  pokaz=["PostingRequirementKey", "JobPostingKey", "SkillKey", "RequirementLevelKey", "ProficiencyLevelKey",
         "MinYearsExperience"])
p("ExtractionMethod", "Przykład na danych – lista sposobów odczytania:",
  "Wszystkie wymagania i obowiązki z przykładu znalazł model AI (3). Gdyby platforma podała umiejętności w osobnym "
  "polu API, zapisalibyśmy sposób 1.")
p("SkillCategory", "Przykład na danych – lista grup umiejętności:",
  "Prawo jazdy i uprawnienia UDT są w grupie 6 – Uprawnienie, a język angielski – w grupie 3 – Język obcy (`Skill`).")
p("Skill", "Przykład na danych – lista umiejętności:",
  "Lista jest wspólna dla wszystkich ogłoszeń: ogłoszenie zapisuje tylko numer umiejętności. Uprawnienia UDT (6) "
  "dopisaliśmy jednym wierszem, gdy pojawiły się w ogłoszeniu „Magazynier/ka”.",
  dodatkowe=[(6, "Uprawnienia UDT na wózek widłowy", 6)])
p("SkillSynonym", "Przykład na danych – inne zapisy umiejętności:",
  "Firma napisała „angielski komunikatywny” – program znajduje tu słowo „angielski” i wie, że chodzi o umiejętność 2 – "
  "Język angielski. Ten sam zapis może prowadzić tylko do jednej umiejętności.")

# ───────────── 11. Historia i treść ogłoszenia ─────────────
p("EventSource", "Przykład na danych – lista źródeł informacji:",
  "Większość zdarzeń ogłoszenia „Magazynier/ka” (`PostingEvent`) zgłosiła platforma (1); zmianę treści wykrył nasz "
  "program (2).")
p("PostingEventType", "Przykład na danych – lista rodzajów zdarzeń:",
  "Ogłoszenie „Magazynier/ka” ma w historii zdarzenia rodzajów 1, 2, 3, 4 i 6 – zobacz `PostingEvent`.")
p("PostingEvent", "Przykład na danych – historia ogłoszenia „Magazynier/ka”:",
  "Każde zdarzenie to nowy wiersz – wierszy się nie zmienia ani nie usuwa. Z tej listy widać, że ogłoszenie było "
  "odświeżane co tydzień, wygasło 3 grudnia i po dwóch dniach wróciło. Właśnie takie powtórki liczy ten organizm.",
  wiersze=[(1, 1, 1, 1, "2026-11-03 06:01", 1, None),
           (2, 1, 3, 1, "2026-11-10 06:00", None, None),
           (3, 1, 3, 1, "2026-11-17 06:00", None, None),
           (4, 1, 3, 1, "2026-11-24 06:00", None, None),
           (5, 1, 2, 2, "2026-11-24 06:00", None, None),
           (6, 1, 4, 1, "2026-12-03 00:00", None, None),
           (7, 1, 6, 1, "2026-12-05 06:00", None, None)],
  pokaz=["PostingEventKey", "JobPostingKey", "PostingEventTypeKey", "EventSourceKey", "OccurredAt", "DataDeliveryKey"])
p("PostingVersion", "Przykład na danych – dwie wersje treści (treść i skrót skrócone):",
  "Gdy treść się zmienia, nie nadpisujemy jej: wersja 1 dostaje datę końca i flagę 0, a wersja 2 – flagę 1. Po "
  "skrócie treści (`TextHash`) program od razu widzi, że wersje się różnią. W treści oczyszczonej (`CleanText`) nie ma "
  "już klauzul i stopek.",
  wiersze=[(1, 1, 1, "Magazynier/ka – praca od zaraz", "Szukamy osób do pracy w magazynie w Krakowie…",
            "Szukamy osób do pracy w magazynie w Krakowie…", "a41f2c90…09c2", "2026-11-03 06:01", "2026-11-24 06:00", 0),
           (2, 1, 2, "Magazynier/ka – praca od zaraz",
            "Szukamy osób do pracy w magazynie w Krakowie i Wieliczce… Administratorem Twoich danych jest…",
            "Szukamy osób do pracy w magazynie w Krakowie i Wieliczce…", "c7e25d18…5b10", "2026-11-24 06:00", None, 1)],
  pokaz=["PostingVersionKey", "JobPostingKey", "VersionNumber", "CleanText", "TextHash", "ValidFrom", "ValidTo",
         "IsCurrent"])
p("BoilerplatePattern", "Przykład na danych – trzy powtarzalne fragmenty (treść skrócona):",
  "Klauzula RODO i zgoda na przyszłe rekrutacje są ogólne – pasują do ogłoszeń wielu firm, więc `EmployerKey` jest "
  "pusty. Stopka „O nas” należy tylko do Przykład Logistyka.",
  wiersze=[(1, 2, "Administratorem Twoich danych osobowych jest…", None),
           (2, 1, "Przykład Logistyka to firma magazynowa z Krakowa…", 1),
           (3, 3, "Wyrażam zgodę na przetwarzanie moich danych w przyszłych rekrutacjach…", None)])
p("VersionBoilerplate", "Przykład na danych – fragmenty znalezione w wersji 2:",
  "W wersji 2 ogłoszenia program znalazł trzy fragmenty, więc są trzy wiersze. Ten sam fragment w tej samej wersji "
  "może być zapisany tylko raz.",
  wiersze=[(1, 2, 1), (2, 2, 2), (3, 2, 3)])
p("BoilerplateType", "Przykład na danych – lista rodzajów fragmentów:",
  "W przykładzie (`BoilerplatePattern`) są fragmenty rodzajów 1, 2 i 3.")

# ───────────── 12. Podobne ogłoszenia i rodziny ─────────────
p("SimilarityType", "Przykład na danych – lista rodzajów podobieństwa:",
  "Ogłoszenia z pracuj.pl i z OLX są parą rodzaju 4 – To samo ogłoszenie na innej platformie, a ogłoszenia z "
  "października i listopada – parą rodzaju 2 (`SimilarityPair`).")
p("SimilarityMethod", "Przykład na danych – lista metod:",
  "Każda metoda ma swoje wersje (`SimilarityMethodVersion`), bo program porównujący ogłoszenia będzie poprawiany.")
p("SimilarityMethodVersion", "Przykład na danych – wersje metod:",
  "Każda metoda ma teraz jedną wersję 1.0 z flagą „aktualna”. Gdy poprawimy porównanie tekstu, powstanie wiersz „1.1” "
  "z flagą 1, a wiersz 1 dostanie datę końca i flagę 0 – stare wyniki zostaną przy wersji, którą je policzono.")
p("SimilarityPair", "Przykład na danych – dwie pary podobnych ogłoszeń:",
  "Para to dwa klucze do tej samej tabeli ogłoszeń. Mniejszy numer zawsze stoi pierwszy (baza tego pilnuje), dzięki "
  "czemu para 1–2 nie zapisze się drugi raz jako 2–1. Podobieństwo jest liczbą od 0 do 1.",
  wiersze=[(1, 1, 2, 4, 2, 0.94, "2026-11-03 10:00"),
           (2, 1, 3, 2, 1, 0.88, "2026-11-03 10:00")],
  pokaz=["SimilarityPairKey", "FirstJobPostingKey", "SecondJobPostingKey", "SimilarityTypeKey",
         "SimilarityMethodVersionKey", "SimilarityScore"])
p("FamilyMember", "Przykład na danych – ogłoszenia w rodzinie „Magazynier/ka, Kraków”:",
  "Trzy ogłoszenia magazyniera należą do rodziny. Ogłoszenie 4 program dopisał przez pomyłkę, a następnego dnia je "
  "wypisaliśmy: wiersz został, z datą usunięcia i flagą 0. Ogłoszenie może być aktualnie tylko w jednej rodzinie.",
  wiersze=[(1, 1, 1, "2026-11-03 10:05", None, 1),
           (2, 1, 2, "2026-11-03 10:05", None, 1),
           (3, 1, 3, "2026-11-03 10:05", None, 1),
           (4, 1, 4, "2026-11-10 10:00", "2026-11-11 09:00", 0)])
p("PostingFamily", "Przykład na danych – rodzina ogłoszeń:",
  "Rodzina to jedno stanowisko jednej firmy w czasie: od pierwszej publikacji w marcu do ostatniej 5 grudnia. Baza nie "
  "przyjmie ostatniej publikacji wcześniejszej niż pierwsza.",
  wiersze=[(1, 1, "Magazynier/ka, Kraków", "2026-03-02", "2026-12-05")])
p("FamilyLifecycle", "Przykład na danych – historia rodziny policzona dwa razy:",
  "Co miesiąc liczymy rodzinę od nowa i dopisujemy wiersz – stary zostaje, więc widać zmianę: od 1 listopada przybyła "
  "jedna publikacja i druga platforma (OLX). Jedna rodzina ma najwyżej jedno obliczenie na dzień. Te liczby trafiają "
  "potem do sygnałów (organizm 8).",
  wiersze=[(1, 1, "2026-11-01", 6, 132, 5, 27, 1, 1),
           (2, 1, "2026-12-01", 7, 160, 6, 31, 2, 1)])

# ───────────── 13. Użytkownik nakładki: konto, logowanie i zgody ─────────────
# Fala fałszywych zgłoszeń z 8 grudnia (organizmy 6 i 7): 12 kont z jednego urządzenia, co 14 minut od 20:00.
FALA = [(datetime(2026, 12, 8, 20, 0) + timedelta(minutes=14 * i)).strftime("%Y-%m-%d %H:%M") for i in range(12)]
FALA_KONTO = [(datetime(2026, 12, 8, 19, 54) + timedelta(minutes=14 * i)).strftime("%Y-%m-%d %H:%M") for i in range(12)]
FALA_APLIKACJA = [(datetime(2026, 12, 8, 19, 57) + timedelta(minutes=14 * i)).strftime("%Y-%m-%d %H:%M")
                  for i in range(12)]
FALA_IMIONA = ["Adam", "Beata", "Cezary", "Dorota", "Emil", "Filip", "Grażyna", "Hubert", "Iga", "Jacek", "Karol",
               "Lena"]
p("AppUser", "Przykład na danych – konta: personel, przedstawicielka firmy i użytkownicy nakładki (skrót hasła "
  "skrócony):",
  "Jedna tabela kont dla wszystkich, którzy się logują. Konta 1–5 to pracownicy Ghost-Job Scanner i przedstawicielka "
  "firmy Przykład Logistyka, 6 i 7 to osoby szukające pracy, które korzystają z nakładki, a 8–19 to 12 kont założonych "
  "8 grudnia wieczorem z jednego urządzenia – fala fałszywych zgłoszeń (organizm 7); moderator je wyłączył. Kto jest "
  "kim, mówią role (`UserRole`, organizm 9). Zamiast hasła zapisujemy tylko skrót; kto loguje się kontem Google, nie "
  "ma skrótu. Ten sam e-mail może być tylko raz.",
  wiersze=[(1, "Anna", "Nowak", "anna.nowak@ghostjob.example", None, "$2b$12$Qx…", "2026-10-25 09:00", 1, None),
           (2, "Ewa", "Kowalska", "ewa.kowalska@przyklad-logistyka.example", "+48 600 100 200", "$2b$12$Ek…",
            "2026-12-10 11:00", 1, None),
           (3, "Piotr", "Zieliński", "piotr.zielinski@ghostjob.example", None, "$2b$12$Lm…", "2026-10-01 09:00", 0,
            "2026-10-31 17:00"),
           (4, "Marta", "Wiśniewska", "marta.wisniewska@ghostjob.example", None, "$2b$12$Vn…", "2026-10-20 09:00", 1,
            None),
           (5, "Tomasz", "Lewandowski", "tomasz.lewandowski@ghostjob.example", None, "$2b$12$Tq…",
            "2026-10-01 08:00", 1, None),
           (6, "Katarzyna", "Wójcik", "k.wojcik@poczta.example", "+48 501 234 567", "$2b$12$Kw…",
            "2026-11-04 18:12", 1, None),
           (7, "Michał", "Kamiński", "michal.kaminski@poczta.example", None, None, "2026-11-05 08:02", 1, None)]
  + [(8 + i, imie, "Testowy", f"konto{i + 1:02d}@tymczasowa-poczta.example", None, "$2b$12$Zz…", czas, 0,
      "2026-12-09 09:35") for i, (imie, czas) in enumerate(zip(FALA_IMIONA, FALA_KONTO))], ile=9)
p("UserSession", "Przykład na danych – logowania (skrót skrócony):",
  "Sesja 2 to nieudana próba logowania przedstawicielki firmy (flaga 0) – minutę później się udało. Sesje 5 i 6 to "
  "Katarzyna Wójcik: założyła konto i zalogowała się do nakładki 4 listopada, a 5 grudnia weszła, żeby odpowiedzieć na "
  "przypomnienie. Zamiast adresu IP zapisujemy skrót: widać, że próby były z tego samego miejsca, ale samego adresu "
  "nie znamy.",
  wiersze=[(1, 1, "2026-12-09 08:55", "2026-12-09 12:00", 1, "3e7a5c10…91bc"),
           (2, 2, "2026-12-10 15:58", "2026-12-10 15:58", 0, "a44d0e9f…2c71"),
           (3, 2, "2026-12-10 15:59", "2026-12-10 16:20", 1, "a44d0e9f…2c71"),
           (4, 4, "2026-12-15 08:50", "2026-12-15 09:30", 1, "77f1b2c3…e0d4"),
           (5, 6, "2026-11-04 18:12", "2026-11-04 18:40", 1, "9a1c0e77…5d32"),
           (6, 6, "2026-12-05 09:55", "2026-12-05 10:05", 1, "9a1c0e77…5d32")])
p("Consent", "Przykład na danych – zgody Katarzyny Wójcik:",
  "Przy zakładaniu konta Katarzyna zaakceptowała regulamin (wersja 4) i zgodziła się na przypomnienia e-mailem (wersja "
  "1.2), a 5 grudnia – na zapisanie skrótu cech urządzenia. Gdyby wycofała zgodę, powstałby nowy wiersz z `IsGranted` "
  "= 0, a stary zostałby bez zmian – tak widać, jaka zgoda obowiązywała w danym dniu.",
  wiersze=[(1, 6, 4, 1, "2026-11-04 18:14"),
           (2, 6, 2, 1, "2026-11-04 18:25"),
           (3, 6, 3, 1, "2026-12-05 09:58")])
p("ConsentTextVersion", "Przykład na danych – wersje treści zgód (treść skrócona):",
  "Gdy zmieniamy treść zgody na przypomnienia, nie poprawiamy starej: wersja 1.1 dostała datę końca i flagę 0, a "
  "pokazujemy wersję 1.2. Dzięki temu przy każdej zgodzie wiadomo, jaki dokładnie tekst ktoś zaakceptował. Każdy "
  "rodzaj zgody ma jedną aktualną wersję.",
  wiersze=[(1, 1, "1.1", "Zgadzam się na przypomnienie e-mailem o wyniku rekrutacji…", "2026-10-01", "2026-10-31", 0),
           (2, 1, "1.2", "Zgadzam się na przypomnienie e-mailem 30 dni po aplikacji…", "2026-11-01", None, 1),
           (3, 2, "1.0", "Zgadzam się na zapisanie skrótu cech mojego urządzenia na 90 dni…", "2026-11-01", None, 1),
           (4, 3, "1.0", "Akceptuję regulamin nakładki Ghost-Job Scanner…", "2026-10-01", None, 1)],
  pokaz=["ConsentTextVersionKey", "ConsentTypeKey", "VersionLabel", "ConsentText", "ValidFrom", "ValidTo", "IsCurrent"])
p("ConsentType", "Przykład na danych – trzy rodzaje zgody:",
  "Katarzyna Wójcik (`Consent`) dała wszystkie trzy: na przypomnienia e-mailem (1), na skrót cech urządzenia (2) i na "
  "regulamin (3).")

# ───────────── 14. Aplikacje, przypomnienia i odpowiedzi firm ─────────────
p("ApplicationSource", "Przykład na danych – skąd wiemy o aplikacji:",
  "Wszystkie aplikacje z przykładu (`Application`) zaznaczyli użytkownicy w nakładce (1). Aplikacje 1 i 2 potwierdziła "
  "potem platforma – dostała je w swoim logu – a aplikacji fałszywych kont nie potwierdziła.")
p("Application", "Przykład na danych – aplikacje na ogłoszenie „Magazynier/ka – praca od zaraz”:",
  "Katarzyna Wójcik (6) i Michał Kamiński (7) wysłali CV i zaznaczyli to w nakładce; wieczorem pracuj.pl potwierdził "
  "obie aplikacje w dostawie danych 3 i 4. Aplikacje od 3 wzwyż to 12 fałszywych kont z 8 grudnia: zaznaczyły aplikację "
  "w nakładce, ale platforma nigdy jej nie potwierdziła – to dowód dla weryfikacji (organizm 7). Ta sama osoba może "
  "zaaplikować na to samo ogłoszenie tylko raz.",
  wiersze=[(1, 6, 1, 1, "2026-11-04 18:20", "2026-11-04 19:00", 3),
           (2, 7, 1, 1, "2026-11-05 08:10", "2026-11-05 19:00", 4)]
  + [(3 + i, 8 + i, 1, 1, czas, None, None) for i, czas in enumerate(FALA_APLIKACJA)], ile=4)
p("ApplicationStatusChange", "Przykład na danych – stany dwóch aplikacji w systemie firmy:",
  "Te stany zna tylko platforma, która prowadzi rekrutację firmy. Aplikacja 1 była najpierw „Wysłana”, a 6 listopada "
  "firma ją wyświetliła – i na tym się skończyło. Stan aktualny ma flagę 1 i może być tylko jeden.",
  wiersze=[(1, 1, 1, "2026-11-04 18:20", 0),
           (2, 1, 2, "2026-11-06 09:00", 1),
           (3, 2, 1, "2026-11-05 08:10", 1)])
p("ApplicationStatus", "Przykład na danych – lista stanów aplikacji:",
  "Aplikacja 1 z przykładu (`ApplicationStatusChange`) przeszła ze stanu 1 do 2. „Zatrudnienie” (6) też zbieramy, bo "
  "liczy się odsetek sukcesów, a nie pojedyncza odmowa.")
p("Reminder", "Przykład na danych – przypomnienia e-mailem o dwóch aplikacjach:",
  "Przy zaznaczeniu aplikacji planujemy przypomnienie: dzień aplikacji + 30 dni (ustawienie z organizmu 10), godzina "
  "10:00. Wtedy wysyłamy e-mail: „Czy firma odpowiedziała?”. Katarzyna odpowiedziała następnego dnia, Michał – nie. "
  "Przypomnienie należy do aplikacji, a jego numer nie może się w niej powtórzyć.",
  wiersze=[(1, 1, 1, 1, 4, "2026-12-04 10:00", "2026-12-04 10:00", "2026-12-05 10:00"),
           (2, 2, 1, 1, 5, "2026-12-05 10:00", "2026-12-05 10:00", None)])
p("ReminderChannel", "Przykład na danych – kanały przypomnienia:",
  "Oba przypomnienia z przykładu (`Reminder`) poszły e-mailem (1). Kto ma otwartą nakładkę, dostaje też powiadomienie "
  "w nakładce (2).")
p("ReminderStatus", "Przykład na danych – lista stanów przypomnienia:",
  "Przypomnienie Katarzyny ma stan 4 – Użytkownik odpowiedział, a Michała – 5 – Bez odpowiedzi (`Reminder`).")
p("RecruitmentReport", "Przykład na danych – zgłoszenia wyniku o ogłoszeniu „Magazynier/ka”:",
  "Zgłoszenie 1 to odpowiedź Katarzyny na przypomnienie 1: brak odpowiedzi firmy po 31 dniach. Zgłoszenia od 2 wzwyż "
  "przyszły 8 grudnia wieczorem przez formularz w nakładce od 12 świeżo założonych kont – każde zaraz po zaznaczeniu "
  "aplikacji (0 dni). To fala, którą wykrywa organizm 7. Zgłoszeń się nie poprawia: każda ocena jest osobno, w "
  "organizmie 7.",
  wiersze=[(1, 1, 1, 1, 2, 1, "2026-12-05 10:00", 31)]
  + [(2 + i, 3 + i, 1, 1, 1, None, czas, 0) for i, czas in enumerate(FALA)], ile=3)
p("ReportOutcome", "Przykład na danych – lista wyników:",
  "Wszystkie zgłoszenia z przykładu (`RecruitmentReport`) mają wynik 1 – Brak odpowiedzi (cisza). Flaga "
  "`IsEmployerResponse` mówi, czy wynik oznacza, że firma odpowiedziała – z niej liczymy odsetek odpowiedzi na karcie "
  "firmy.")
p("RecruitmentStage", "Przykład na danych – lista etapów:",
  "Zgłoszenie z 5 grudnia skończyło się na etapie 1 – Po wysłaniu CV. Kolejność (`StageRank`) pozwala policzyć, jak "
  "daleko kandydaci dochodzą w rekrutacjach firmy.")
p("ReportChannel", "Przykład na danych – oba kanały zgłoszenia:",
  "Zgłoszenie 1 przyszło jako odpowiedź na przypomnienie (2), a zgłoszenia z fali 8 grudnia – przez formularz w "
  "nakładce (1).")

# ───────────── 15. Weryfikacja zgłoszenia ─────────────
p("CheckType", "Przykład na danych – lista sprawdzeń:",
  "Zgłoszenie 1 przeszło wszystkie cztery sprawdzenia (`ReportCheck`), a zgłoszenie 2 z fali – dwa.")
p("VerdictDecision", "Przykład na danych – lista decyzji:",
  "Zgłoszenie 1 ma ocenę 1 – Przyjęte. Zgłoszenia z fali 8 grudnia dostały najpierw 2 – Do moderacji, a po decyzji "
  "moderatora 3 – Odrzucone (`ReportVerdict`).")
p("ReportCheck", "Przykład na danych – sprawdzenia dwóch zgłoszeń:",
  "Zgłoszenie 1 ma cztery sprawdzenia, wszystkie pozytywne. Zgłoszenie 2 z fali nie ma dowodu aplikacji, a z jego "
  "urządzenia przyszło też 11 innych zgłoszeń. Nowe sprawdzenie to nowy wiersz – bez zmiany schematu.",
  wiersze=[(1, 1, 1, 1, "2026-12-05 10:00", "Token Turnstile poprawny"),
           (2, 1, 2, 1, "2026-12-05 10:01", "Platforma potwierdziła aplikację z 4 listopada"),
           (3, 1, 3, 1, "2026-12-05 10:01", "Z tego urządzenia nie było innych zgłoszeń"),
           (4, 1, 4, 1, "2026-12-05 10:02", "Brak fali zgłoszeń o tej firmie"),
           (5, 2, 2, 2, "2026-12-08 20:01", "Platforma nie potwierdziła aplikacji tego konta"),
           (6, 2, 3, 2, "2026-12-08 23:05", "To samo urządzenie co 11 innych zgłoszeń")])
p("ReportVerdict", "Przykład na danych – oceny zgłoszeń:",
  "Zgłoszenie 1 program przyjął z wagą 0,9 – ocenił program, więc `AppUserKey` jest pusty. Zgłoszenie 2 program "
  "skierował do moderacji, a moderator (użytkownik 1) je odrzucił: pierwsza ocena została z flagą 0, druga ma flagę 1. "
  "Tak samo jest z pozostałymi 11 zgłoszeniami fali. Do Trust Score bierzemy tylko oceny aktualne.",
  wiersze=[(1, 1, 1, 1, 0.9, "2026-12-05 10:02", 1, None)]
  + [w for i in range(12) for w in ((2 + 2 * i, 2 + i, 2, 1, 0.5, "2026-12-08 23:05", 0, None),
                                     (3 + 2 * i, 2 + i, 3, 1, 0.0, "2026-12-09 09:30", 1, 1))], ile=3)
p("VerdictRuleSet", "Przykład na danych – wersja reguł oceny:",
  "Wszystkie oceny z przykładu policzono według wersji 1.0 – jedynej z flagą 1. Gdy zmienimy reguły, powstanie wiersz "
  "1.1 z flagą 1, a 1.0 dostanie datę końca – dwóch aktualnych wersji naraz baza nie przyjmie.")
p("CheckResult", "Przykład na danych – lista wyników sprawdzenia:",
  "Zgłoszenie 1 ma cztery wyniki 1 – Pozytywny, a zgłoszenie 2 – dwa wyniki 2 – Negatywny (`ReportCheck`).")
p("ReportDevice", "Przykład na danych – urządzenia, z których przyszły zgłoszenia:",
  "Zgłoszenie 1 przyszło z urządzenia 1. Wszystkie 12 zgłoszeń z fali przyszło z tego samego urządzenia 2 – tak "
  "organizm 7 rozpoznaje jedno urządzenie z wieloma kontami. Jedno zgłoszenie ma najwyżej jedno urządzenie.",
  wiersze=[(1, 1, 1)] + [(2 + i, 2 + i, 2) for i in range(12)], ile=3)
p("DeviceFingerprint", "Przykład na danych – dwa urządzenia (skrót skrócony):",
  "Zapisujemy tylko skrót cech urządzenia, a nie same cechy, i datę usunięcia – 90 dni po pierwszym zgłoszeniu. Ten "
  "sam skrót może być w bazie tylko raz.",
  wiersze=[(1, "e5a1c3d9…77d0", "2026-12-05 09:59", "2027-03-05"),
           (2, "0c9d4e2b…aa31", "2026-12-08 20:00", "2027-03-08")])

# ───────────── 16. Wykrywanie nadużyć ─────────────
p("AlertType", "Przykład na danych – lista rodzajów alertu:",
  "Alert z 8 grudnia (`AbuseAlert`) ma rodzaj 3 – Jedno urządzenie, wiele kont.")
p("AlertStatus", "Przykład na danych – lista stanów alertu:",
  "Alert z przykładu przeszedł przez stany 1, 2 i 3 (`AlertStatusChange`). „Fałszywy alarm” (4) zamknąłby alert bez "
  "skutków dla zgłoszeń.")
p("AbuseAlert", "Przykład na danych – alert o fali zgłoszeń:",
  "Alert mówi, kogo dotyczy (Przykład Logistyka), jaki wzorzec wykryto, w jakim okresie i ile było zgłoszeń. Stanu "
  "alertu tu nie ma – stan się zmienia, więc jest w osobnej tabeli z historią.",
  wiersze=[(1, 1, 3, "2026-12-08 20:00", "2026-12-08 23:00", "2026-12-08 23:05", 12)])
p("AlertStatusChange", "Przykład na danych – historia stanów alertu:",
  "Stan „Nowy” nadał program, więc autor jest pusty. Kolejne stany zapisał moderator (użytkownik 1), z komentarzem. "
  "Aktualny stan ma flagę 1 i może być tylko jeden.",
  wiersze=[(1, 1, 1, "2026-12-08 23:05", None, None, 0),
           (2, 1, 2, "2026-12-09 09:00", "Sprawdzam zgłoszenia", 1, 0),
           (3, 1, 3, "2026-12-09 09:30", "Te same cechy urządzenia przy 12 kontach", 1, 1)])
p("AlertReport", "Przykład na danych – zgłoszenia przypisane do alertu:",
  "Alert ma 12 zgłoszeń, więc 12 wierszy – jedno zgłoszenie mogłoby też trafić do kilku alertów. Ta sama para „alert – "
  "zgłoszenie” może być tylko raz.",
  wiersze=[(1 + i, 1, 2 + i) for i in range(12)], ile=3)

# ───────────── 17. Sygnały o firmie ─────────────
p("SignalGroup", "Przykład na danych – lista grup sygnałów:",
  "Każdy sygnał (`SignalType`) należy do jednej z czterech grup, np. powtórki ogłoszeń (1) albo odpowiedzi firmy na "
  "aplikacje (2).")
p("SignalSnapshot", "Przykład na danych – stany sygnałów dwóch firm:",
  "Przykład Logistyka ma dwa stany: na 1 listopada i na 1 grudnia – z ich porównania widać trend. Firma może mieć "
  "tylko jeden stan na dzień. Same wartości sygnałów są w `SignalValue`.",
  wiersze=[(1, 1, "2026-11-01"), (2, 1, "2026-12-01"), (3, 2, "2026-12-01")])
SYGNALY_PRZYKLAD = [(1, 2, 1, 38, 21), (2, 2, 2, 4.2, 5), (3, 2, 3, 0.5, 410), (4, 2, 4, 34, 410), (5, 2, 5, 86, 21),
                    (6, 2, 6, 2821, None), (7, 1, 1, 33, 18),
                    (8, 3, 1, 11.1, 9), (9, 3, 2, 1.5, 6), (10, 3, 3, 2, 100), (11, 3, 4, 12, 100), (12, 3, 5, 100, 9)]
p("SignalValue", "Przykład na danych – wartości sygnałów i ich punkty:",
  "Wiersze 1–6 to stan Przykład Logistyka na 1 grudnia: m.in. 38% powtórek (policzone z 21 ogłoszeń) i 34 zgłoszenia "
  "ciszy na 100 aplikacji (z 410 aplikacji). Kolumna `PointsValue` to punkty od 0 do 100 według wzoru z `SignalType`: "
  "38% powtórek daje 100 − 2 × 38 = 24 punkty. Wiersz 7 to sygnał powtórek miesiąc wcześniej – 33%; wiersze 8–12 to "
  "agencja Kadry Przykład, która nie ma jeszcze wieku w rejestrze w tym stanie. Każdy sygnał ma w jednym stanie jedną "
  "wartość. Nowy sygnał to nowy wiersz w `SignalType`, a nie nowa kolumna.",
  wiersze=[(k, st, t, v, n, ts.punkty(t, v)) for k, st, t, v, n in SYGNALY_PRZYKLAD])
p("SignalType", "Przykład na danych – lista sygnałów i wzory punktów:",
  "Przy każdym sygnale jest grupa, jednostka, kierunek (dla powtórek więcej znaczy gorzej – `HigherIsBetter` = 0) i "
  "wzór, którym wartość zamieniamy na punkty od 0 do 100 (`PointsFormula`). Wynik ucinamy do przedziału 0–100, np. "
  "4 zatrudnienia na 100 aplikacji to już pełne 100 punktów. Tak każdy może sprawdzić w bazie, skąd wziął się wynik.",
  pokaz=["SignalTypeKey", "SignalTypeName", "MeasureUnitKey", "HigherIsBetter", "PointsFormula"])
p("MeasureUnit", "Przykład na danych – lista jednostek:",
  "Odsetek powtórek jest w procentach (1), wiek firmy w dniach (2), a zgłoszenia ciszy – na 100 aplikacji (4). "
  "Z tej samej listy korzystają ustawienia systemu (organizm 10) – dla nich jest też godzina (5). Jednostkę wybieramy "
  "z listy, więc nie będzie „%” obok „procent” i „proc.”.")

# ───────────── 18. Trust Score i publikacja ─────────────
p("ScoringMethodType", "Przykład na danych – oba rodzaje metody:",
  "Metoda z przykładu (`ScoringMethod`) to rodzaj 1 – wagi ustalone przez zespół. Gdy wytrenujemy model, dopiszemy "
  "metodę rodzaju 2.")
p("ScoringMethod", "Przykład na danych – metoda liczenia wyniku:",
  "Wersja 1.0 jest jedyną używaną teraz (flaga 1) – drugiej używanej metody naraz baza nie przyjmie. Każdy wynik "
  "(`TrustScore`) zapisuje, którą metodą go policzono, więc po zmianie metody stare wyniki dalej da się wyjaśnić.")
p("ScoringWeight", "Przykład na danych – wagi sygnałów w metodzie 1.0:",
  "Każdy z sześciu sygnałów ma w metodzie swoją wagę; razem dają 1. Nowa wersja metody będzie miała własne wiersze "
  "wag, a ta sama para „metoda – sygnał” może być tylko raz.",
  wiersze=[(1, 1, 1, 0.25), (2, 1, 2, 0.15), (3, 1, 3, 0.2), (4, 1, 4, 0.2), (5, 1, 5, 0.1), (6, 1, 6, 0.1)])
WYNIK_E1 = ts.wynik({t: v for _, st, t, v, _ in SYGNALY_PRZYKLAD if st == 2})[0]
WYNIK_E2 = ts.wynik({t: v for _, st, t, v, _ in SYGNALY_PRZYKLAD if st == 3})[0]
PEWNOSC_E1, PEWNOSC_E2 = ts.pewnosc(410, 21, 6), ts.pewnosc(100, 9, 5)
p("TrustScore", "Przykład na danych – wyniki dwóch firm z 1 grudnia:",
  f"Przykład Logistyka ma wynik {WYNIK_E1} na 100: to suma punktów sygnałów razy ich wagi (24 × 0,25 + 20 × 0,15 + "
  f"12,5 × 0,20 + 66 × 0,20 + 86 × 0,10 + 77,29 × 0,10). Pewność {str(PEWNOSC_E1).replace('.', ',')} wynika z 410 "
  f"aplikacji, 21 ogłoszeń i 6 sygnałów – to kolumny `ApplicationCountUsed`, `PostingCountUsed` i `SignalCountUsed`. Kadry Przykład ma wynik {WYNIK_E2}, ale "
  f"pewność tylko {str(PEWNOSC_E2).replace('.', ',')} – poniżej progu 0,6, więc pokażemy „za mało danych” (zobacz "
  "`PublishedScore`). Każde przeliczenie to nowy wiersz.",
  wiersze=[(1, 2, 1, WYNIK_E1, PEWNOSC_E1, 410, 21, 6, "2026-12-01 03:00"),
           (2, 3, 1, WYNIK_E2, PEWNOSC_E2, 100, 9, 5, "2026-12-01 03:00")])
p("ScoreReason", "Przykład na danych – trzy powody wyniku 41:",
  "Powody mają kolejność ważności (`ReasonRank`), która nie może się powtórzyć w jednym wyniku. Każdy powód wskazuje "
  "sygnał, z którego wynika – dlatego firma wie, co poprawić.",
  wiersze=[(1, 1, 2, 1, "To samo ogłoszenie 7 razy w 9 miesięcy"),
           (2, 1, 1, 2, "38% ogłoszeń to powtórki"),
           (3, 1, 4, 3, "34 na 100 aplikacji kończy się ciszą")])
p("PublishedScore", "Przykład na danych – publikacja wyników:",
  "Wynik Przykład Logistyka jest pokazywany od 1 grudnia (stan 1 – Opublikowany). Wynik Kadry Przykład ma stan 2 – Za "
  "mało danych, więc nie jest pokazywany. Gdyby firma się odwołała i miała rację, wiersz 1 dostałby datę końca i "
  "flagę 0, a nowy wiersz – stan „Wycofany po odwołaniu”. Firma ma jedną aktualną publikację.",
  wiersze=[(1, 1, 1, 1, "2026-12-01 03:05", None, 1), (2, 2, 2, 2, "2026-12-01 03:05", None, 1)])
p("PublicationStatus", "Przykład na danych – lista stanów publikacji:",
  "W przykładzie (`PublishedScore`) są stany 1 i 2. Nowy stan, np. „Wstrzymany na czas aktualizacji”, to jeden nowy "
  "wiersz.")

# ───────────── 19. Użytkownicy systemu i role ─────────────
p("Role", "Przykład na danych – cała lista ról:",
  "Rolę wybieramy z listy, więc literówka nie zrobi z jednej roli dwóch. Moderatorka Anna Nowak (`UserRole`) ma role "
  "2 i 3, przedstawicielka Przykład Logistyka – rolę 5, a osoby szukające pracy – rolę 6, użytkownik nakładki. Nowa "
  "rola, np. „audytor”, to jeden nowy wiersz.")
p("UserRole", "Przykład na danych – role siedmiu osób:",
  "Anna Nowak ma dwie role naraz, więc rola nie może być jedną kolumną w tabeli kont. Katarzyna Wójcik i Michał "
  "Kamiński dostali rolę „Użytkownik nakładki” przy zakładaniu konta. Stażysta miał rolę analityka "
  "tylko w październiku: wiersz ma datę końca i flagę 0, a nie został usunięty. Tej samej roli nie da się dać jednej "
  "osobie drugi raz jako aktualnej.",
  wiersze=[(1, 1, 2, "2026-11-01", None, 1),
           (2, 1, 3, "2026-12-01", None, 1),
           (3, 2, 5, "2026-12-10", None, 1),
           (4, 3, 3, "2026-10-01", "2026-10-31", 0),
           (5, 4, 4, "2026-10-20", None, 1),
           (6, 5, 1, "2026-10-01", None, 1),
           (7, 6, 6, "2026-11-04", None, 1),
           (8, 7, 6, "2026-11-05", None, 1)])
p("EmployerRepresentative", "Przykład na danych – przedstawiciel firmy:",
  "Osoba z działu HR reprezentuje Przykład Logistyka od 10 grudnia; potwierdziliśmy to tego samego dnia o 15:00. Gdy "
  "przestanie tam pracować, wiersz dostanie datę końca i flagę 0 – zostanie w historii, bo jej odwołanie od oceny musi "
  "mieć autora.",
  wiersze=[(1, 2, 1, "2026-12-10", None, 1, "2026-12-10 15:00")])

# ───────────── 20. Moderacja i odwołania firm ─────────────
p("AppealReason", "Przykład na danych – lista powodów odwołania:",
  "Odwołanie Przykład Logistyka (`Appeal`) ma powód 1 – Błąd w danych. Powód firma wybiera z listy, a szczegóły "
  "opisuje w treści odwołania.")
p("Appeal", "Przykład na danych – odwołanie Przykład Logistyka:",
  "Odwołanie wskazuje publikację wyniku, od której firma się odwołuje (organizm 8), i przedstawiciela firmy, który je "
  "złożył (organizm 9) – nie anonimową osobę. Odwołania się nie poprawia: dowody firma dołącza jako pliki.",
  wiersze=[(1, 1, 1, 1, "Publikacje z marca i października dotyczyły innego magazynu niż ogłoszenia z listopada.",
            "2026-12-10 16:00")])
p("AppealAttachment", "Przykład na danych – plik dołączony do odwołania (skrót skrócony):",
  "Sam plik leży poza bazą – w bazie jest jego nazwa, rozmiar, miejsce i skrót. Po skrócie (`FileHash`) moderator "
  "widzi, że plik nie zmienił się od złożenia odwołania. Baza nie przyjmie pliku o rozmiarze 0.",
  wiersze=[(1, 1, "lista_magazynow.pdf", 240, "b7c1e2d4…3f9a", "zalaczniki/2026/12/b7c13f9a.pdf", "2026-12-10 16:01")])
p("ModerationCase", "Przykład na danych – dwie sprawy w kolejce moderatora:",
  "Sprawa 1 dotyczy odwołania, a sprawa 2 – alertu z 8 grudnia (organizm 7). W każdym wierszu wypełniony jest "
  "dokładnie jeden z czterech kluczy: baza nie przyjmie sprawy bez obiektu ani sprawy o dwóch rzeczach naraz (to tzw. "
  "łuk). Jeden obiekt ma najwyżej jedną sprawę. Termin to 14 dni od wpłynięcia – ustawienie z organizmu 10.",
  wiersze=[(1, 1, None, None, None, "2026-12-10 16:01", "2026-12-24"),
           (2, None, 1, None, None, "2026-12-08 23:05", "2026-12-22")])
p("CaseFile", "Przykład na danych – teczki obu spraw:",
  "Teczkę przygotowuje program Kompletowacz teczek spraw (z pomocą modelu AI, organizm 10). Gdy przybędzie faktów, "
  "powstanie nowa teczka z flagą 1, a stara dostanie flagę 0 – zawsze wiadomo, na podstawie czego moderator "
  "zdecydował.",
  wiersze=[(1, 2, "2026-12-08 23:10", "12 zgłoszeń w 3 godziny z jednego urządzenia, 12 kont założonych tego wieczoru; "
            "platforma nie potwierdziła żadnej aplikacji.", 1),
           (2, 1, "2026-12-10 16:05", "7 publikacji „Magazynier/ka” od marca na 2 platformach; firma twierdzi, że 2 "
            "dotyczyły innego magazynu (załącznik lista_magazynow.pdf).", 1)])
p("CaseAssignment", "Przykład na danych – kto prowadzi sprawy:",
  "Obie sprawy prowadzi moderator (użytkownik 1). Gdyby sprawa przeszła do innej osoby, ten wiersz dostałby datę końca "
  "i flagę 0, a nowy – flagę 1. Sprawę prowadzi zawsze jedna osoba.",
  wiersze=[(1, 2, 1, "2026-12-09 09:00", None, 1), (2, 1, 1, "2026-12-11 08:30", None, 1)])
p("ModeratorDecision", "Przykład na danych – decyzje w obu sprawach:",
  "Alert uznano za zasadny, a odwołanie – częściowo. Uzasadnienie widzi firma, więc jest konkretne. Kolejka moderatora "
  "to sprawy bez aktualnej decyzji – nie potrzeba do niej osobnej tabeli, wystarczy zapytanie.",
  wiersze=[(1, 2, 1, 1, "Te same cechy urządzenia przy 12 kontach; zgłoszenia odrzucone, konta wyłączone.", "2026-12-09 09:30", 1),
           (2, 1, 2, 1, "Dwie z siedmiu publikacji dotyczyły innego magazynu – liczba powtórek do przeliczenia.",
            "2026-12-14 10:00", 1)],
  pokaz=["ModeratorDecisionKey", "ModerationCaseKey", "DecisionTypeKey", "AppUserKey", "Justification", "DecidedAt",
         "IsCurrent"])
p("DecisionType", "Przykład na danych – lista rodzajów decyzji:",
  "Ta sama lista pasuje do każdej sprawy: alert z 8 grudnia uznano za zasadny (1), a odwołanie Przykład Logistyka – "
  "częściowo (2).")

# ───────────── 21. Wnioski RODO ─────────────
p("PrivacyRequestType", "Przykład na danych – lista rodzajów wniosku:",
  "Pierwszy wniosek z przykładu (`PrivacyRequest`) to dostęp do danych (1), a drugi – usunięcie (3). Numer artykułu "
  "RODO w nazwie pomaga inspektorowi ochrony danych.")
p("PrivacyRequest", "Przykład na danych – dwa wnioski:",
  "Wniosek składa użytkownik nakładki (organizm 6): Katarzyna Wójcik prosi o kopię swoich danych, a Michał Kamiński – o "
  "ich usunięcie. Termin to miesiąc od wpływu; gdyby "
  "trzeba go było przedłużyć, wypełnimy `ExtendedDueDate` – baza nie przyjmie przedłużenia krótszego niż pierwszy "
  "termin.",
  wiersze=[(1, 1, 6, "2026-12-11 12:00", "2027-01-11", None), (2, 3, 7, "2026-12-12 09:00", "2027-01-12", None)])
p("PrivacyRequestStatusChange", "Przykład na danych – stany obu wniosków:",
  "Wniosek 1 jest zrealizowany, a wniosek 2 – w realizacji. Stan „Przyjęty” nadał program (autor pusty), kolejne – "
  "inspektor ochrony danych (użytkownik 4). Data zmiany na „Zrealizowany” to dowód, że zmieściliśmy się w terminie.",
  wiersze=[(1, 1, 1, None, "2026-12-11 12:00", 0), (2, 1, 3, 4, "2026-12-15 10:00", 1),
           (3, 2, 1, None, "2026-12-12 09:00", 0), (4, 2, 2, 4, "2026-12-12 11:00", 1)])
p("PrivacyRequestStatus", "Przykład na danych – lista stanów wniosku:",
  "Wniosek 1 z przykładu przeszedł ze stanu 1 do 3, a wniosek 2 jest w stanie 2 (`PrivacyRequestStatusChange`).")
p("DataCategory", "Przykład na danych – lista kategorii danych:",
  "Katarzyna Wójcik prosi o kopię aplikacji i zgód, a Michał Kamiński o usunięcie danych konta, aplikacji i "
  "przypomnień. Na liście nie ma CV, bo plików CV nie przechowujemy – zostają u użytkownika.")
p("PrivacyRequestScope", "Przykład na danych – zakres obu wniosków:",
  "Wniosek 1 obejmuje dwie kategorie, a wniosek 2 – trzy. Ta sama kategoria może być we wniosku tylko raz.",
  wiersze=[(1, 1, 2), (2, 1, 3), (3, 2, 1), (4, 2, 2), (5, 2, 4)])
p("PrivacyAction", "Przykład na danych – działania przy wniosku 1:",
  "Kopię danych złożyły programy, które są właścicielami tych danych – każdy dostał zlecenie w kolejce (organizm 10). "
  "Wniosek 2 nie ma jeszcze działań: zlecenia usunięcia czekają w kolejce. Samych danych z kopii tu nie trzymamy – "
  "tylko liczbę wierszy.",
  wiersze=[(1, 1, 1, 3, 1, "2026-12-15 09:00"), (2, 2, 1, 4, 2, "2026-12-15 09:00")])
p("PrivacyActionType", "Przykład na danych – lista działań:",
  "Przy wniosku 1 oba działania to wydanie kopii danych (1). Przy usuwaniu konta zapiszemy raczej anonimizację (3): "
  "wiersze aplikacji zostają, bo liczą się do statystyk firm, ale z konta znikają imię, nazwisko, e-mail i telefon.")

# ───────────── 22. Karta firmy, odznaka przy ofercie i raporty publiczne ─────────────
p("EmployerScoreCard", "Przykład na danych – karty dwóch firm (to widzi użytkownik nakładki):",
  "Jeden wiersz to wszystko, co nakładka pokazuje o firmie – bez przechodzenia przez kilkanaście tabel. Przykład "
  f"Logistyka: Trust Score {WYNIK_E1} (odznaka 2 – Średnie zaufanie), firma w likwidacji (status 3 z rejestru), 38% "
  "ogłoszeń to powtórki, a z 410 aplikacji użytkowników tylko połowa dostała odpowiedź – 139 osób zgłosiło ciszę. "
  "Kadry Przykład ma za mało danych, więc wynik jest pusty, a odznaka to 4 – Za mało danych. Kartę przelicza co noc "
  "program z tabel szczegółowych: sygnałów, wyników, ogłoszeń i zgłoszeń.",
  wiersze=[(1, 1, "Przykład Logistyka sp. z o.o.", "1234563218", 3, 1, WYNIK_E1, PEWNOSC_E1, 2, 1, 3, 21, 38, 86,
            410, 205, 50, 9, 139, 180, 2, "2026-12-05 10:00", "2026-12-10 02:00"),
           (2, 2, "Kadry Przykład sp. z o.o.", "9876543210", 1, 2, None, PEWNOSC_E2, 4, 2, 2, 9, 11.1, 100,
            100, 85, 85, 3, 12, 70, 2, "2026-12-08 16:20", "2026-12-10 02:00")],
  pokaz=["EmployerKey", "RegistryStatusKey", "TrustScoreValue", "BadgeLevelKey", "RepostPercent",
         "TrackedApplicationCount", "ResponseRatePercent", "SilenceCount", "HireCount"])
p("PostingCard", "Przykład na danych – karty czterech ogłoszeń:",
  "Przy ogłoszeniu „Magazynier/ka – praca od zaraz” nakładka pokazuje: to stanowisko publikowano 7 razy od 2 marca, "
  "było widoczne łącznie 160 dni, a z dwóch osób, które aplikowały przez nakładkę, żadna nie dostała odpowiedzi – jedna "
  "zgłosiła ciszę. Ogłoszenie 2 opublikowała agencja na OLX, dlatego ma firmę 2 i jej odznakę „za mało danych”. Karta "
  "ogłoszenia jest – jak karta firmy – przeliczana co noc.",
  wiersze=[(1, 1, 1, 1, 1, 7, "2026-03-02", 160, 1, 2, 0, 1, 2, "2026-12-10 02:00"),
           (2, 2, 2, 2, 1, 7, "2026-03-02", 160, 0, 1, 0, 0, 4, "2026-12-10 02:00"),
           (3, 3, 1, 1, 1, 7, "2026-03-02", 160, 1, 0, 0, 0, 2, "2026-12-10 02:00"),
           (4, 4, 1, 1, None, 1, "2026-11-10", 30, 1, 3, 2, 0, 2, "2026-12-10 02:00")],
  pokaz=["JobPostingKey", "EmployerKey", "SourcePlatformKey", "PublicationCount", "FirstPublishedDate",
         "TrackedApplicationCount", "ResponseCount", "SilenceCount", "BadgeLevelKey"])
p("BadgeLevel", "Przykład na danych – lista poziomów odznaki:",
  "Wynik Przykład Logistyka (41) mieści się w przedziale 40–69, więc przy jej ofertach jest odznaka „Średnie "
  "zaufanie”. Kadry Przykład ma za mało danych – to poziom bez przedziału. Baza pilnuje, żeby oba końce przedziału "
  "były wypełnione albo oba puste.")
p("BadgeViewDaily", "Przykład na danych – wyświetlenia odznaki:",
  "Zapisujemy tylko liczby na dzień – nie wiemy, kto oglądał. Kliknięć nie może być więcej niż wyświetleń. Ogłoszenie "
  "agencji na OLX ma odznakę „Za mało danych”, bo jego konto jest połączone z agencją, a nie z Przykład Logistyka.",
  wiersze=[(1, 1, 2, "2026-12-01", 412, 37), (2, 1, 2, "2026-12-02", 388, 41), (3, 2, 4, "2026-12-01", 95, 3)])
p("PublicReportType", "Przykład na danych – lista rodzajów raportu:",
  "Raport listopadowy (`PublicReport`) jest rodzaju 1, a raport o Małopolsce – rodzaju 3.")
p("PublicReport", "Przykład na danych – dwa raporty:",
  "Raport regionalny wskazuje województwo (słownik z organizmu 4), a miesięczny – nie, więc ta kolumna jest pusta. Baza "
  "nie sprawdza jeszcze, że raport regionalny musi mieć województwo, a branżowy – branżę.",
  wiersze=[(1, 1, "Ogłoszenia-widma w listopadzie 2026", "2026-11-01", "2026-11-30", None, None),
           (2, 3, "Małopolska: powtarzane ogłoszenia, jesień 2026", "2026-09-01", "2026-11-30", None, 6)])
p("PublicReportVersion", "Przykład na danych – wersje raportów:",
  "W raporcie listopadowym poprawiliśmy jedną liczbę, więc ma wersję 2 (aktualną). Wersja 1 zostaje, bo ktoś mógł ją "
  "już zacytować. Publikację zatwierdza człowiek – tu użytkownik 1, który ma rolę analityka danych.",
  wiersze=[(1, 1, 1, "2026-12-03 10:00", "https://ghostjob.example/raporty/2026-11-v1.pdf", 1, 0),
           (2, 1, 2, "2026-12-05 10:00", "https://ghostjob.example/raporty/2026-11-v2.pdf", 1, 1),
           (3, 2, 1, "2026-12-06 10:00", "https://ghostjob.example/raporty/malopolska-jesien-2026.pdf", 1, 1)],
  pokaz=["PublicReportVersionKey", "PublicReportKey", "VersionNumber", "PublishedAt", "AppUserKey", "IsCurrent"])
p("ReportFigure", "Przykład na danych – liczby w raportach:",
  "Każda liczba jest średnią z wielu firm – 1840 w całym kraju, 212 w Małopolsce. Baza nie przyjmie liczby z mniej niż "
  "5 firm, bo wtedy dałoby się rozpoznać jedną firmę.",
  wiersze=[(1, 2, 1, 21.5, 1840), (2, 2, 4, 27, 1840), (3, 3, 1, 24.1, 212)])

# ───────────── 23. Programy, parametry i kolejka zleceń ─────────────
p("SystemProgram", "Przykład na danych – początek listy programów (wszystkie 37 są z mapy warstw):",
  "Każdy program ma własne konto w bazie (`DatabaseAccount`) – zgodnie z zasadą „program = osoba = konto”. Uprawnienia "
  "dajemy temu kontu, więc np. Importer kont firm może dopisywać konta, ale nie zmieni wyniku firmy.",
  ile=6)
p("SystemParameter", "Przykład na danych – lista ustawień:",
  "Ustawienie ma jednostkę ze słownika z organizmu 8 (dni, godziny, liczba) i program, który go używa. Wartości tu nie "
  "ma, bo się zmienia – jest w `ParameterValue`.",
  pokaz=["SystemParameterKey", "SystemParameterName", "MeasureUnitKey", "SystemProgramKey"])
p("ParameterValue", "Przykład na danych – wartości startowe ustawień:",
  "To wartości wpisane przed uruchomieniem systemu, więc autor jest pusty. Gdy administrator zmieni próg pewności z "
  "0,6 na 0,65, wiersz 2 dostanie datę końca i flagę 0, a nowy wiersz – flagę 1 i autora. Aktualna wartość jest jedna.")
p("JobSchedule", "Przykład na danych – harmonogramy czterech programów:",
  "Zapis cron ma pięć pól: minuta, godzina, dzień miesiąca, miesiąc i dzień tygodnia; gwiazdka znaczy „każdy”. "
  "Program może mieć kilka harmonogramów, a wyłączony harmonogram dostaje flagę 0 – nie znika.",
  wiersze=[(1, program("importer-ogloszen"), "0 * * * *", "Co godzinę pobiera nowe ogłoszenia z platform", 1),
           (2, program("weryfikator-firm"), "0 10 * * *", "Codziennie o 10:00 sprawdza nowe firmy w rejestrach", 1),
           (3, program("wyliczacz-sygnalow"), "0 2 1 * *", "Pierwszego dnia miesiąca o 2:00 liczy sygnały firm", 1),
           (4, program("wysylacz-przypomnien"), "0 10 * * *", "Codziennie o 10:00 wysyła zaplanowane przypomnienia",
            1)])
p("JobRunStatus", "Przykład na danych – lista wyników uruchomienia:",
  "Poranne pobranie ogłoszeń z 3 listopada skończyło się wynikiem 3 – z błędami, a to godzinę później – wynikiem 4 – "
  "przerwane (`JobRun`).")
p("JobRun", "Przykład na danych – pięć uruchomień programów:",
  "Uruchomienie 1 to poranne pobranie ogłoszeń: 120 rekordów i 2 błędy (ta sama dostawa jest w organizmie 2). "
  "Uruchomienie 2 przerwano, bo platforma odpowiadała „za dużo zapytań”. Uruchomienie 5 ktoś włączył ręcznie (bez "
  "harmonogramu) i jeszcze trwa, więc koniec jest pusty.",
  wiersze=[(1, program("importer-ogloszen"), 1, 3, "2026-11-03 06:00", "2026-11-03 06:02", 120, 2),
           (2, program("importer-ogloszen"), 1, 4, "2026-11-03 07:00", "2026-11-03 07:00", 0, 1),
           (3, program("weryfikator-firm"), 2, 2, "2026-11-05 10:00", "2026-11-05 10:01", 1, 0),
           (4, program("wyliczacz-sygnalow"), 3, 2, "2026-12-01 02:00", "2026-12-01 02:40", 2, 0),
           (5, program("wysylacz-przypomnien"), None, 1, "2026-12-12 11:05", None, None, None)])
p("TaskType", "Przykład na danych – lista rodzajów zlecenia:",
  "W kolejce z przykładu (`TaskQueueItem`) są zlecenia rodzajów 1, 5, 6 i 7 – od sprawdzenia firmy po zlecenia RODO.")
p("TaskStatus", "Przykład na danych – lista stanów zlecenia:",
  "Cztery zlecenia z przykładu są wykonane (3), jedno czeka (1), a jedno jest w toku (2).")
p("TaskQueueItem", "Przykład na danych – zlecenia między programami:",
  "Zlecenie ma nadawcę i wykonawcę – dwa klucze do tej samej tabeli programów. `ReferenceKey` to numer wiersza, którego "
  "dotyczy zlecenie: przy „Sprawdź firmę w rejestrach” to numer firmy, przy zleceniach RODO – numer wniosku. Zlecenie "
  "5 czeka, bo Importer logu aplikacji jeszcze go nie wziął; gdy program nie działa, zlecenie nie ginie.",
  wiersze=[(1, 1, program("importer-kont"), program("weryfikator-firm"), 3, 1, "2026-11-05 09:59", "2026-11-05 10:00",
            "2026-11-05 10:01", 1, 3),
           (2, 7, program("przyjmowacz-odwolan"), program("kompletowacz-teczek"), 3, 1, "2026-12-10 16:01",
            "2026-12-10 16:02", "2026-12-10 16:05", 1, None),
           (3, 5, program("realizator-rodo"), program("importer-logu-aplikacji"), 3, 1, "2026-12-11 12:05",
            "2026-12-11 12:06", "2026-12-11 12:07", 1, None),
           (4, 5, program("realizator-rodo"), program("rejestrator-zgod"), 3, 1, "2026-12-11 12:05",
            "2026-12-11 12:06", "2026-12-11 12:08", 1, None),
           (5, 6, program("realizator-rodo"), program("importer-logu-aplikacji"), 1, 2, "2026-12-12 11:00", None, None,
            0, None),
           (6, 6, program("realizator-rodo"), program("wysylacz-przypomnien"), 2, 2, "2026-12-12 11:00",
            "2026-12-12 11:05", None, 1, 5)],
  pokaz=["TaskQueueItemKey", "TaskTypeKey", "CreatedByProgramKey", "AssignedProgramKey", "TaskStatusKey",
         "ReferenceKey", "FinishedAt"])
p("SystemAlertType", "Przykład na danych – lista rodzajów alarmu:",
  "Alarm z 3 listopada (`SystemAlert`) jest rodzaju 2 – za dużo błędów w uruchomieniu, a alarm z 20 grudnia – rodzaju "
  "4 – budżet na AI prawie wyczerpany.")
p("SystemAlert", "Przykład na danych – dwa alarmy:",
  "Alarm 1 zamknął administrator (użytkownik 5) z opisem, co zrobił. Alarm 2 jest otwarty, więc nie ma daty "
  "zamknięcia ani autora. Baza nie przyjmie zamknięcia alarmu bez osoby, która go zamyka.",
  wiersze=[(1, 2, program("importer-ogloszen"), 2, "2026-11-03 07:01", "2026-11-03 08:15", 5,
            "Platforma odpowiadała 429 – zmniejszono liczbę zapytań"),
           (2, 4, program("posrednik-ai"), None, "2026-12-20 12:00", None, None, "Wykorzystano 92% budżetu na grudzień")],
  pokaz=["SystemAlertKey", "SystemAlertTypeKey", "SystemProgramKey", "RaisedAt", "ResolvedAt", "AppUserKey",
         "AlertNote"])

# ───────────── 24. Zapytania do AI: pamięć i koszty ─────────────
p("AIProvider", "Przykład na danych – lista dostawców (nazwy umowne):",
  "Model może działać w usłudze w chmurze albo na naszym serwerze – wtedy nie płacimy za tokeny, tylko za serwer.")
p("AIModel", "Przykład na danych – trzy modele:",
  "Model 3 służył do testów i jest wyłączony (flaga 0) – nie usuwamy go, bo wskazują na niego stare zapytania. Ta "
  "sama nazwa może się powtórzyć u innego dostawcy, ale nie u tego samego.",
  wiersze=[(1, 1, "model-tekstowy-a", 1), (2, 1, "model-wektorowy-a", 1), (3, 3, "model-wektorowy-lokalny", 0)])
p("AIModelPrice", "Przykład na danych – ceny modeli (umowne, w dolarach):",
  "Od 1 grudnia model tekstowy jest tańszy: stara cena została z datą końca i flagą 0. Walutę wybieramy ze słownika z "
  "organizmu 4. Za wektory płaci się tylko za tokeny wysłane.",
  wiersze=[(1, 1, 3.0, 15.0, 3, "2026-10-01", "2026-11-30", 0), (2, 1, 2.5, 12.5, 3, "2026-12-01", None, 1),
           (3, 2, 0.02, 0, 3, "2026-10-01", None, 1)])
p("PromptVersion", "Przykład na danych – wersje poleceń (treść skrócona):",
  "Ekstraktor wymagań ma dwie wersje polecenia: od 15 listopada używa 1.1. Odpowiedzi zapisane dla wersji 1.0 nie "
  "pasują już do pamięci, bo polecenie jest inne. Aktualna jest jedna wersja na program i nazwę polecenia.",
  wiersze=[(1, program("ekstraktor-wymagan"), "Wymagania z treści ogłoszenia", "1.0",
            "Wypisz wymagania z ogłoszenia jako listę…", "2026-10-01", "2026-11-14", 0),
           (2, program("ekstraktor-wymagan"), "Wymagania z treści ogłoszenia", "1.1",
            "Wypisz wymagania z ogłoszenia; przy każdym podaj, czy jest wymagane…", "2026-11-15", None, 1),
           (3, program("kompletowacz-teczek"), "Teczka sprawy", "1.0",
            "Ułóż oś czasu publikacji i zgłoszeń o firmie…", "2026-12-01", None, 1),
           (4, program("zamieniacz-na-wektory"), "Wektor treści ogłoszenia", "1.0",
            "(sama treść ogłoszenia bez stopek)", "2026-10-01", None, 1)],
  pokaz=["PromptVersionKey", "SystemProgramKey", "PromptName", "VersionLabel", "PromptText", "ValidFrom", "IsCurrent"])
p("AIResponseCache", "Przykład na danych – odpowiedzi w pamięci (skrót i treść skrócone):",
  "Odpowiedź 1 (wymagania z ogłoszenia „Magazynier/ka”) wzięliśmy z pamięci raz – gdy ta sama treść przyszła ponownie. "
  "Klucz pamięci to model, wersja polecenia i skrót treści; ta trójka nie może się powtórzyć.",
  wiersze=[(1, 1, 2, "e19c4f02…7a42", '{"wymagania": ["prawo jazdy kat. B", "uprawnienia UDT", …]}', "2026-11-24 06:01",
            1),
           (2, 1, 3, "5ad08e31…c118", "Oś czasu: 7 publikacji od marca…", "2026-12-10 16:04", 0)],
  pokaz=["AIResponseCacheKey", "AIModelKey", "PromptVersionKey", "InputHash", "ResponseText", "HitCount"])
p("AIUsageLog", "Przykład na danych – trzy zapytania do AI:",
  "Zapytanie 2 dostało tę samą treść co zapytanie 1, więc odpowiedź przyszła z pamięci: zero tokenów i zero kosztu – "
  "baza nie przyjmie trafienia w pamięć z kosztem. Koszt liczymy z ceny z dnia zapytania: 1850 tokenów po 3 $ i 240 "
  "po 15 $ za milion to 0,00915 $.",
  wiersze=[(1, 1, 2, 1, "2026-11-24 06:01", 1850, 240, 0, 0.00915, 3),
           (2, 1, 2, 1, "2026-11-24 06:05", 0, 0, 1, 0, 3),
           (3, 1, 3, 2, "2026-12-10 16:04", 5200, 610, 0, 0.020625, 3)],
  pokaz=["AIUsageLogKey", "PromptVersionKey", "AIResponseCacheKey", "CalledAt", "InputTokens", "OutputTokens",
         "WasCacheHit", "CostAmount"])
p("AIBudget", "Przykład na danych – budżety na grudzień:",
  "Na grudzień cały system ma 50 $, a Kompletowacz teczek spraw – osobno 10 $. Miesiąc zapisujemy jako jego pierwszy "
  "dzień (baza tego pilnuje), a jeden program ma jeden budżet na miesiąc. Gdy wydatki zbliżą się do budżetu, "
  "Obserwator stanu systemu podnosi alarm (organizm 10).",
  wiersze=[(1, "2026-12-01", None, 50, 3), (2, "2026-12-01", program("kompletowacz-teczek"), 10, 3)])

# ───────────── 25. Dziennik audytu ─────────────
p("AuditActionType", "Przykład na danych – lista rodzajów działania:",
  "W dzienniku z przykładu (`AuditEntry`) są logowanie (1), odczyt danych osobowych (2) i zmiany danych (3).")
p("AuditedObjectType", "Przykład na danych – lista rodzajów obiektu:",
  "Przy każdym rodzaju jest tabela, w której leży obiekt. Z niej i z numeru wiersza w dzienniku wiadomo, o który "
  "wiersz chodzi.")
p("AuditEntry", "Przykład na danych – pięć wpisów w dzienniku:",
  "W każdym wpisie działa albo człowiek (przez sesję logowania), albo program – nigdy oba i nigdy żaden (łuk). Obiekt "
  "to rodzaj i numer wiersza, bez klucza obcego: wpis musi zostać, nawet gdy obiekt zostanie usunięty, np. po wniosku "
  "RODO. Wpisów nikt nie poprawia ani nie usuwa.",
  wiersze=[(1, "2026-12-01 03:05", 3, None, program("publikator-trust-score"), 1, 1,
            "Opublikowano wynik 41 dla Przykład Logistyka"),
           (2, "2026-12-09 09:30", 3, 1, None, 3, 1, "Alert 1: decyzja „Uznano za zasadne”"),
           (3, "2026-12-09 09:30", 3, 1, None, 2, 3, "Zgłoszenie 2: ocena „Odrzucone”"),
           (4, "2026-12-10 15:58", 1, 2, None, None, None, "Nieudane logowanie: złe hasło"),
           (5, "2026-12-15 09:00", 2, 4, None, 4, 1, "Kopia danych dla wniosku 1")],
  pokaz=["AuditEntryKey", "OccurredAt", "AuditActionTypeKey", "UserSessionKey", "SystemProgramKey",
         "AuditedObjectTypeKey", "ObjectKey", "ChangeDescription"])
