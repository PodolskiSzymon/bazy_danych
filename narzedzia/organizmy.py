"""Organizmy tabel – grupy powiązanych tabel, od źródła danych do Trust Score.

Konwencja jak na schemacie prowadzącego (Oracle SQL Developer Data Modeler):
- nazwa tabeli po angielsku, PascalCase, w liczbie pojedynczej, np. SourcePlatform,
- klucz główny <Tabela>Key typu NUMBER(n) – dopisuje go generator; n wynika z szacunku, ile wierszy może mieć tabela
  (do 20 → NUMBER(2), do 5 000 → NUMBER(4)) – klucz ma być tak duży, jak trzeba, i nie większy,
- klucz nie ma znaczenia: kod urzędowy (kod kraju, formy prawnej, TERYT) to osobna kolumna tekstowa,
- klucz obcy nazywa się tak samo jak klucz, do którego prowadzi (SourcePlatformKey),
- w słownikach nazwa wartości to <Tabela>Name (APITypeName, DataFormatName),
- flaga to NUMBER(1): 1 = tak, 0 = nie,
- przypisanie, które zmienia się w czasie, ma datę od, datę do i flagę „aktualne”; wierszy nie usuwamy,
  a indeks unikalny warunkowy pilnuje, żeby aktualny był tylko jeden.

Każdy organizm odpowiada na dwa pytania: co to jest w szerszym kontekście i jakie mogą być warianty.
Każdy organizm ma klucze obce między wszystkimi swoimi tabelami. Tabela z innego organizmu jest
na diagramie szarą ramką, a klucze obce do niej są w pliku 99.

Pola:
  wiersze      – szacunek, ile wierszy może mieć tabela; z niego wynika liczba cyfr klucza,
  poz          – miejsce na diagramie: (kolumna, wiersz) siatki, liczone od 0,
  zewnetrzne   – tabele z innych organizmów pokazane na diagramie i ich miejsca,
  wartosci     – przykładowe wiersze; w słownikach to lista wariantów (trafia też do SQL jako INSERT),
  rodzaj       – podpis tabeli: słownik, łącząca, przypisanie, historia, zdarzenia, migawka,
  unikalne_gdy – unikalność tylko w części wierszy, np. ("IsCurrent = 1", ("SourcePlatformKey",)) = jedna aktualna
                 umowa na platformę (w SQL: unikalny indeks funkcyjny).

Po zmianie uruchom: python narzedzia/build_web.py (strona web/organizmy.html i pliki sql/organizmy/).
"""

# W bazie nazwa tabeli dostaje przedrostek numeru organizmu (ORG01_SourcePlatform), żeby tabele jednego organizmu
# stały na liście obok siebie. Kolumny i klucze zostają bez przedrostka (SourcePlatformKey). False = bez przedrostków.
PRZEDROSTEK_TABEL = True


def kol(nazwa, typ, opis, pusta=False, unikalna=False):
    return {"name": nazwa, "type": typ, "desc": opis, "null": pusta, "unique": unikalna}


def flaga(nazwa, opis, pusta=False):
    return {"name": nazwa, "type": "NUMBER(1)", "desc": opis, "null": pusta, "flag": True}


def fk(tabela, opis, nazwa=None, pusta=False, unikalna=False):
    return {"ref": tabela, "name": nazwa or tabela + "Key", "desc": opis, "null": pusta, "unique": unikalna}


def tabela(nazwa, wiersze, opis, kolumny, poz, rodzaj=None, unikalne=(), warunki=(), wartosci=None, unikalne_gdy=()):
    return {"name": nazwa, "rows_est": wiersze, "desc": opis, "cols": list(kolumny), "pos": poz, "kind": rodzaj,
            "unique": [list(u) for u in unikalne], "checks": list(warunki), "rows": wartosci,
            "unique_when": [(w, list(k)) for w, k in unikalne_gdy]}


def slownik(nazwa, wiersze, opis, wartosci, poz, dlugosc=40, kolumny=(), opis_nazwy="Nazwa wariantu", warunki=(),
            unikalne=()):
    cols = [kol(nazwa + "Name", f"VARCHAR2({dlugosc})", opis_nazwy, unikalna=True)] + list(kolumny)
    rows = [w if isinstance(w, tuple) else (w,) for w in wartosci]
    return tabela(nazwa, wiersze, opis, cols, poz, rodzaj="słownik", wartosci=rows, warunki=warunki, unikalne=unikalne)


def po_kolei(od, do, ostro=False):
    """Warunek: koniec nie wcześniej niż początek (ostro: koniec później niż początek)."""
    return f"{do} IS NULL OR {do} {'>' if ostro else '>='} {od}"


def zamkniety(flaga_kol, do):
    """Warunek: wiersz, który nie jest aktualny (flaga = 0), musi mieć datę końca."""
    return f"{flaga_kol} = 1 OR {do} IS NOT NULL"


def kod(nazwa, typ, opis, wzorzec, pusta=False, unikalna=True):
    """Kod urzędowy jako tekst (może zaczynać się od zera) z warunkiem na format – osobno od klucza."""
    return kol(nazwa, typ, opis, pusta=pusta, unikalna=unikalna), f"REGEXP_LIKE({nazwa}, '{wzorzec}')"


def organizm(nr, etap, tytul, krotko, kontekst, warianty, pytanie, mapa, tabele, zewnetrzne=None, polaczone=()):
    return {"id": nr, "stage": etap, "title": tytul, "short": krotko, "context": kontekst,
            "variants": [{"text": t, "tables": list(tb)} for t, tb in warianty],
            "questions": [pytanie] if isinstance(pytanie, str) else list(pytanie),
            "map": [{"layer": w, "what": co} for w, co in mapa], "tables": tabele, "stubs": zewnetrzne or {},
            "merged": list(polaczone)}


# ───────────── 10 organizmów: dawne organizmy (wyżej) są częściami nowych (narzedzia/grupy.py) ─────────────

ETAPY = {
    "A": "Źródło danych",
    "B": "Firma",
    "C": "Ogłoszenie",
    "D": "Kandydat i zgłoszenia",
    "E": "Ocena firmy",
    "F": "Obsługa i zaplecze systemu",
}

# Schemat pokazany przez prowadzącego – punkt wyjścia organizmu 1.
SCHEMAT_PROWADZACEGO = [
    ("SourcePlatform", "zostaje, organizm 1; rodzaj platformy przeszedł do tabeli łączącej (platforma bywa kilku rodzajów)"),
    ("PlatformAPI", "zostaje, organizm 1; doszły sposób zabezpieczenia, kierunek i wersje"),
    ("APIType", "zostaje, organizm 1"),
    ("DataFormat", "zostaje, organizm 1; format konkretnej odpowiedzi jest też przy endpoincie"),
    ("PlatformAPIData", "rozbita na APIEndpoint → EndpointResponse → EndpointData, organizm 1 – brakowało endpointów"),
]

# Fragmenty mapy, które czekają na rozpisanie (puste = wszystkie części mapy są rozpisane).
DO_ROZPISANIA = []

_kraj, _kraj_ck = kod("CountryCode", "CHAR(2)", "Kod kraju ISO 3166, np. PL", "^[A-Z]{2}$")
_http, _http_ck = kod("HTTPStatusCode", "CHAR(3)", "Kod odpowiedzi HTTP, np. 200, 404, 429 – tekst, bo to kod, a nie liczba",
                      "^[1-5][0-9]{2}$", unikalna=False)
_forma, _forma_ck = kod("LegalFormCode", "CHAR(3)", "Kod szczególnej formy prawnej z rejestru REGON, np. 117 – tekst, "
                        "bo kody zaczynają się od zera (019, 048, 099)", "^[0-9]{3}$", pusta=True)
_pkd, _pkd_ck = kod("PKDSymbol", "VARCHAR2(7)", "Symbol, np. 52.10.B", "^[0-9]{2}\\.[0-9]{2}\\.[A-Z]$", unikalna=False)
_woj, _woj_ck = kod("RegionCode", "CHAR(2)", "Kod województwa z rejestru TERYT, np. 12 (puste za granicą)", "^[0-9]{2}$",
                    pusta=True, unikalna=False)
_simc, _simc_ck = kod("SIMCCode", "CHAR(7)", "Identyfikator miejscowości z rejestru TERYT (SIMC), np. 0950463 – "
                      "Kraków (puste za granicą)", "^[0-9]{7}$", pusta=True)
_waluta, _waluta_ck = kod("CurrencyCode", "CHAR(3)", "Kod waluty ISO 4217, np. PLN", "^[A-Z]{3}$")

# Programy z mapy warstw (narzedzia/data.py) – wiersze startowe tabeli SystemProgram (organizm 10).
from data import LAYERS as _WARSTWY  # noqa: E402

_PROGRAMY = [(p["name"], p["sub"].split(" ")[0], p["key"].upper().replace("-", "_"), w["id"], 1)
             for w in _WARSTWY for p in w["programs"]]
_KLUCZ_PROGRAMU = {p["key"]: i for i, p in enumerate((p for w in _WARSTWY for p in w["programs"]), 1)}


def program(klucz):
    """Numer programu (SystemProgramKey) po kluczu z mapy, np. program("wysylacz-przypomnien")."""
    return _KLUCZ_PROGRAMU[klucz]


# Ustawienia systemu: (nazwa, opis, jednostka z MeasureUnit, program, wartość startowa).
_USTAWIENIA = [
    ("Dni od aplikacji do przypomnienia", "Po ilu dniach od aplikacji wysyłamy użytkownikowi przypomnienie", 2,
     "wysylacz-przypomnien", 30),
    ("Próg pewności do publikacji wyniku", "Poniżej tej pewności pokazujemy „za mało danych”", 3,
     "publikator-trust-score", 0.6),
    ("Okno czasowe fali zgłoszeń", "W ilu godzinach liczymy zgłoszenia o jednej firmie", 5, "wykrywacz-kampanii", 3),
    ("Liczba zgłoszeń tworząca falę", "Od ilu zgłoszeń w oknie czasowym podnosimy alert", 3, "wykrywacz-kampanii", 10),
    ("Dni przechowywania skrótu urządzenia", "Po ilu dniach usuwamy skrót cech urządzenia", 2, "usuwacz-danych", 90),
    ("Najmniejsza liczba firm w liczbie publicznej", "Z ilu firm co najmniej musi pochodzić liczba w raporcie", 3,
     "generator-raportow", 5),
    ("Dni na rozpatrzenie sprawy", "Termin dla moderatora od wpłynięcia sprawy", 2, "zapisywacz-decyzji", 14),
]
_PARAMETRY = [(n, o, j, program(p)) for n, o, j, p, _ in _USTAWIENIA]
_WARTOSCI_PARAMETROW = [(i, w, "2026-11-01 00:00", None, 1, None) for i, (*_, w) in enumerate(_USTAWIENIA, 1)]

ORGANIZMY = [
    # ───────────── A. ŹRÓDŁO DANYCH ─────────────
    organizm(
        1, "A", "Źródło danych: platforma, API i endpointy",
        "Skąd i jak przychodzą dane: platforma, jej kanały API, wersje i endpointy – aż do pojedynczego pola w odpowiedzi.",
        "Źródło danych to w szerszym kontekście cały łańcuch: serwis z ofertami pracy (platforma), kanał, którym "
        "przekazuje dane (API), wersja tego kanału, konkretne zapytanie (endpoint) i pole, które ono zwraca. To jeden "
        "organizm z kluczami obcymi między wszystkimi tabelami – rozwinięty schemat z zajęć.",
        [
            ("Źródłem może być portal z ofertami pracy, serwis ogłoszeń drobnych, agregator ofert, serwis społecznościowy, "
             "urząd pracy albo strona kariery firmy – a jedna platforma bywa kilku rodzajów naraz (OLX to serwis ogłoszeń "
             "drobnych i portal z ofertami pracy), tak jak lekarz bywa chirurgiem i onkologiem.",
             ["PlatformType", "PlatformClassification"]),
            ("Platforma działa pod kilkoma adresami i w kilku krajach, a adresy i kraje zmieniają się w czasie – zapisujemy "
             "datę od, datę do i flagę „aktualne”, zamiast usuwać.", ["PlatformDomain", "PlatformMarket", "Country"]),
            ("Umowa z platformą przechodzi przez etapy (negocjacje → pilotaż → aktywna → rozwiązana) – każdy etap to nowy "
             "wiersz, a aktualny jest jeden.", ["PartnerAgreement", "AgreementStatus"]),
            ("Kanał wymiany danych bywa różnego rodzaju (REST, GraphQL, webhook, plik…), w różnym formacie, z różnym "
             "zabezpieczeniem i kierunkiem.", ["PlatformAPI", "APIType", "DataFormat", "AuthMethod", "APIDirection"]),
            ("API ma wersje, a każda wersja – środowisko testowe i produkcyjne; z jednej wersji korzystamy teraz (flaga).",
             ["APIVersion", "APIEnvironment", "EnvironmentType"]),
            ("Wersja ma wiele endpointów, endpoint – wiele możliwych odpowiedzi (kod HTTP i format), a odpowiedź – wiele "
             "pól, także zagnieżdżonych.",
             ["APIEndpoint", "HTTPMethod", "DataSubject", "EndpointResponse", "EndpointData", "FieldDataType"]),
            ("Każda platforma nazywa te same dane inaczej (salary_from, wynagrodzenie_min) – przypisujemy je do naszych "
             "nazw.", ["CanonicalField", "FieldMapping"]),
        ],
        [
            "Czy strony kariery firm (systemy ATS) zostawić jako jeden z rodzajów platformy – tak jest teraz – czy "
            "wydzielić je osobno?",
            "PlatformAPI ma format domyślny, a format konkretnej odpowiedzi jest przy endpoincie – czy tak może zostać?",
            "Czy rozbicie PlatformAPIData na APIEndpoint → EndpointResponse → EndpointData ma dobry poziom szczegółu?",
        ],
        [(1, "źródło „Platformy” i dane kont firm od platform"), (2, "ogłoszenia i zdarzenia od platform"),
         (3, "log aplikacji od platform"), (6, "zbiór partners")],
        [
            slownik("PlatformType", 20, "Rodzaj platformy – czym w szerszym kontekście jest źródło ofert.",
                    ["Portal z ofertami pracy", "Serwis ogłoszeń drobnych", "Agregator ofert", "Serwis społecznościowy",
                     "Publiczny urząd pracy", "Strona kariery firmy (ATS)"], (0, 0), opis_nazwy="Nazwa rodzaju platformy"),
            tabela("PlatformClassification", 10000, "Rodzaj platformy – jedna platforma bywa kilku rodzajów naraz; tabela "
                   "łącząca platformy z rodzajami.", [
                       fk("SourcePlatform", "Platforma"),
                       fk("PlatformType", "Rodzaj"),
                       flaga("IsMainType", "1 = rodzaj główny, 0 = dodatkowy"),
                   ], (1, 0), rodzaj="łącząca", unikalne=[("SourcePlatformKey", "PlatformTypeKey")],
                   unikalne_gdy=[("IsMainType = 1", ("SourcePlatformKey",))],
                   wartosci=[(1, 1, 1), (2, 2, 1), (2, 1, 0)]),
            tabela("SourcePlatform", 5000, "Platforma, z której pochodzą dane, np. pracuj.pl albo OLX – ta sama tabela co "
                   "na schemacie z zajęć.", [
                       kol("SourcePlatformName", "VARCHAR2(50)", "Nazwa platformy, np. pracuj.pl", unikalna=True),
                       kol("MainHomePage", "VARCHAR2(100)", "Adres strony głównej"),
                       kol("AddedDate", "DATE", "Kiedy dodaliśmy platformę jako źródło"),
                   ], (2, 1), wartosci=[("pracuj.pl", "https://www.pracuj.pl", "2026-10-01"),
                                       ("OLX", "https://www.olx.pl", "2026-10-01")]),
            tabela("PlatformDomain", 20000, "Adres, pod którym działa platforma – z historią: adres może przestać działać "
                   "albo przejść do innej platformy.", [
                       fk("SourcePlatform", "Platforma"),
                       kol("DomainName", "VARCHAR2(100)", "Domena, np. it.pracuj.pl"),
                       flaga("IsMainDomain", "1 = główny adres platformy"),
                       kol("ValidFrom", "DATE", "Od kiedy adres należy do platformy"),
                       kol("ValidTo", "DATE", "Do kiedy (puste = nadal)", pusta=True),
                       flaga("IsCurrent", "1 = adres aktualny, 0 = już nie"),
                   ], (2, 0), rodzaj="historia",
                   warunki=[po_kolei("ValidFrom", "ValidTo"), zamkniety("IsCurrent", "ValidTo")],
                   unikalne_gdy=[("IsCurrent = 1", ("DomainName",)),
                                 ("IsCurrent = 1 AND IsMainDomain = 1", ("SourcePlatformKey",))]),
            tabela("PlatformMarket", 20000, "Kraj, w którym platforma publikuje oferty – przypisanie w czasie: platforma "
                   "wchodzi do kraju i z niego wychodzi.", [
                       fk("SourcePlatform", "Platforma"),
                       fk("Country", "Kraj"),
                       kol("ValidFrom", "DATE", "Od kiedy platforma działa w tym kraju (puste = nie wiemy)", pusta=True),
                       kol("ValidTo", "DATE", "Do kiedy (puste = nadal)", pusta=True),
                       flaga("IsCurrent", "1 = platforma działa tu teraz"),
                   ], (1, 2), rodzaj="przypisanie",
                   warunki=[po_kolei("ValidFrom", "ValidTo"), zamkniety("IsCurrent", "ValidTo")],
                   unikalne_gdy=[("IsCurrent = 1", ("SourcePlatformKey", "CountryKey"))]),
            tabela("PartnerAgreement", 2000, "Etap umowy o współpracy z platformą. Każdy etap to nowy wiersz, aktualny jest "
                   "jeden.", [
                       fk("SourcePlatform", "Platforma"),
                       fk("AgreementStatus", "Etap umowy"),
                       kol("SignedDate", "DATE", "Data podpisania", pusta=True),
                       kol("ValidFrom", "DATE", "Od kiedy obowiązuje"),
                       kol("ValidTo", "DATE", "Do kiedy obowiązuje (puste = bez końca)", pusta=True),
                       flaga("IsCurrent", "1 = etap aktualny"),
                       flaga("HasDataProcessingAgreement", "1 = podpisano umowę powierzenia danych osobowych (RODO)"),
                   ], (1, 1), rodzaj="historia",
                   warunki=[po_kolei("ValidFrom", "ValidTo"), zamkniety("IsCurrent", "ValidTo")],
                   unikalne_gdy=[("IsCurrent = 1", ("SourcePlatformKey",))]),
            slownik("AgreementStatus", 20, "Etap umowy z platformą.",
                    ["Negocjacje", "Pilotaż", "Aktywna", "Zawieszona", "Rozwiązana"], (0, 1), dlugosc=30,
                    opis_nazwy="Nazwa etapu umowy"),
            tabela("Country", 300, "Kraj – słownik używany też w organizmach 3 i 4.", [
                _kraj,
                kol("CountryName", "VARCHAR2(60)", "Nazwa kraju"),
            ], (0, 2), rodzaj="słownik", warunki=[_kraj_ck],
                wartosci=[("PL", "Polska"), ("DE", "Niemcy"), ("CZ", "Czechy"), ("RO", "Rumunia"), ("PT", "Portugalia"),
                          ("UA", "Ukraina")]),
            slownik("APIType", 20, "Rodzaj API – jak na schemacie z zajęć.",
                    ["REST", "GraphQL", "SOAP", "Webhook", "Eksport pliku", "Kanał RSS"], (3, 0), dlugosc=20,
                    opis_nazwy="Nazwa rodzaju API"),
            slownik("DataFormat", 20, "Format danych – jak na schemacie z zajęć, z typem MIME.",
                    [("JSON", "application/json"), ("XML", "application/xml"), ("CSV", "text/csv"), ("HTML", "text/html")],
                    (2, 3), dlugosc=15, opis_nazwy="Nazwa formatu",
                    kolumny=[kol("MimeType", "VARCHAR2(60)", "Typ MIME, np. application/json", unikalna=True)]),
            slownik("AuthMethod", 20, "Sposób uwierzytelnienia przy połączeniu z API.",
                    ["Klucz API", "OAuth 2.0", "Certyfikat klienta (mTLS)", "Podpis HMAC", "Brak zabezpieczenia"], (4, 1),
                    opis_nazwy="Nazwa sposobu uwierzytelnienia"),
            tabela("PlatformAPI", 10000, "Kanał wymiany danych z jedną platformą – tabela ze schematu z zajęć, rozszerzona.", [
                fk("SourcePlatform", "Platforma, do której należy API"),
                fk("APIType", "Rodzaj API"),
                fk("DataFormat", "Format domyślny"),
                fk("AuthMethod", "Jak się uwierzytelniamy"),
                fk("APIDirection", "Kto zaczyna przesyłanie danych"),
                kol("PlatformAPIName", "VARCHAR2(60)", "Nazwa API, np. „Partner API”"),
                kol("DocumentationURL", "VARCHAR2(200)", "Adres dokumentacji API", pusta=True),
            ], (3, 1)),
            slownik("APIDirection", 9, "Kierunek przesyłania danych.",
                    ["My pobieramy dane (pull)", "Platforma wysyła dane (push)"], (4, 0), opis_nazwy="Nazwa kierunku"),
            tabela("APIVersion", 30000, "Wersja API. Endpointy różnią się między wersjami, a stare wersje platforma wyłącza.", [
                fk("PlatformAPI", "API, którego to wersja"),
                kol("VersionLabel", "VARCHAR2(10)", "Oznaczenie wersji, np. v2"),
                kol("ReleaseDate", "DATE", "Kiedy wersja weszła"),
                kol("RetirementDate", "DATE", "Kiedy platforma wyłączy tę wersję", pusta=True),
                flaga("IsInUse", "1 = z tej wersji korzysta teraz nasz program"),
            ], (3, 2), rodzaj="historia", unikalne=[("PlatformAPIKey", "VersionLabel")],
                warunki=[po_kolei("ReleaseDate", "RetirementDate")],
                unikalne_gdy=[("IsInUse = 1", ("PlatformAPIKey",))]),
            slownik("EnvironmentType", 9, "Rodzaj środowiska API.", ["Testowe (sandbox)", "Produkcyjne"], (5, 2),
                    dlugosc=30, opis_nazwy="Nazwa środowiska"),
            tabela("APIEnvironment", 60000, "Środowisko danej wersji API z własnym adresem i limitem zapytań.", [
                fk("APIVersion", "Wersja API"),
                fk("EnvironmentType", "Rodzaj środowiska"),
                kol("BaseURL", "VARCHAR2(200)", "Adres bazowy bez wersji, np. https://api.platforma.example – wersja jest w "
                    "ścieżce endpointu"),
                kol("RequestLimitPerMinute", "NUMBER(6)", "Ile zapytań na minutę pozwala platforma", pusta=True),
            ], (4, 2), unikalne=[("APIVersionKey", "EnvironmentTypeKey")]),
            slownik("HTTPMethod", 20, "Metoda HTTP endpointu.", ["GET", "POST", "PUT", "PATCH", "DELETE"], (4, 3),
                    dlugosc=10, opis_nazwy="Nazwa metody"),
            slownik("DataSubject", 20, "Czego dotyczą dane z endpointu – łączy endpointy z dalszymi organizmami.",
                    ["Konto firmy", "Ogłoszenie", "Zdarzenie ogłoszenia", "Aplikacja kandydata", "Status aplikacji"],
                    (4, 4), opis_nazwy="Nazwa rodzaju danych"),
            tabela("APIEndpoint", 300000, "Jedno zapytanie w danej wersji API.", [
                fk("APIVersion", "Wersja API"),
                fk("HTTPMethod", "Metoda HTTP"),
                fk("DataSubject", "Czego dotyczą zwracane dane"),
                kol("EndpointPath", "VARCHAR2(200)", "Ścieżka, np. /v2/jobs"),
                flaga("IsPaginated", "1 = wyniki są dzielone na strony"),
                kol("EndpointDescription", "VARCHAR2(300)", "Co robi endpoint", pusta=True),
            ], (3, 3), unikalne=[("APIVersionKey", "HTTPMethodKey", "EndpointPath")]),
            tabela("EndpointResponse", 2000000, "Jedna możliwa odpowiedź endpointu: kod HTTP i format.", [
                fk("APIEndpoint", "Endpoint"),
                _http,
                fk("DataFormat", "Format tej odpowiedzi"),
                flaga("IsErrorResponse", "1 = odpowiedź z błędem"),
                kol("ResponseDescription", "VARCHAR2(200)", "Kiedy pojawia się ta odpowiedź", pusta=True),
            ], (3, 4), unikalne=[("APIEndpointKey", "HTTPStatusCode", "DataFormatKey")], warunki=[_http_ck]),
            slownik("FieldDataType", 20, "Typ danych pola w odpowiedzi.",
                    ["Tekst", "Liczba całkowita", "Liczba dziesiętna", "Prawda / fałsz", "Data", "Data i godzina",
                     "Lista", "Obiekt"], (2, 5), dlugosc=30, opis_nazwy="Nazwa typu"),
            tabela("EndpointData", 30000000, "Jedno pole w odpowiedzi endpointu – odpowiednik PlatformAPIData ze schematu "
                   "z zajęć.", [
                       fk("EndpointResponse", "Odpowiedź, w której jest pole"),
                       kol("DataName", "VARCHAR2(50)", "Nazwa pola u platformy, np. salary_from"),
                       kol("DataPath", "VARCHAR2(200)", "Pełna ścieżka pola, np. salary.from – kropka oddziela pole zagnieżdżone"),
                       fk("FieldDataType", "Typ danych pola"),
                       flaga("IsRequired", "1 = platforma zawsze podaje to pole"),
                       kol("ExampleValue", "VARCHAR2(200)", "Przykładowa wartość", pusta=True),
                   ], (3, 5), unikalne=[("EndpointResponseKey", "DataPath")]),
            tabela("CanonicalField", 1000, "Nasza jedna nazwa danej, niezależna od platformy.", [
                kol("CanonicalFieldName", "VARCHAR2(60)", "Nazwa, np. „Wynagrodzenie od”", unikalna=True),
                fk("DataSubject", "Czego dotyczy"),
                kol("CanonicalFieldDescription", "VARCHAR2(300)", "Opis", pusta=True),
            ], (4, 5), rodzaj="słownik", wartosci=[("Wynagrodzenie od", 2, "Dolna granica widełek"),
                                                   ("Rodzaj umowy", 2, None), ("NIP firmy", 1, "NIP wpisany w koncie firmy"),
                                                   ("Data aplikacji", 4, None)]),
            tabela("FieldMapping", 30000000, "Przypisanie pola platformy do naszej nazwy, z regułą przeliczenia.", [
                fk("EndpointData", "Pole platformy"),
                fk("CanonicalField", "Nasza nazwa"),
                kol("TransformationRule", "VARCHAR2(300)", "Jak przeliczyć wartość, np. „grosze na złote: /100”", pusta=True),
            ], (3, 6), unikalne=[("EndpointDataKey", "CanonicalFieldKey")]),
        ],
        polaczone=(1, 2, 3),
    ),
    organizm(
        4, "A", "Odbiór danych z platformy",
        "Każda dostawa danych: kiedy, którym endpointem, z jakim skutkiem – i surowa kopia każdego rekordu.",
        "Przyjęcie danych to w szerszym kontekście zdarzenie w czasie: kto, kiedy, którym kanałem i z jakim skutkiem "
        "dostarczył dane. Zapisujemy je, żeby o każdym rekordzie wiedzieć, skąd pochodzi, i żeby po błędzie móc "
        "przetworzyć dane jeszcze raz.",
        [
            ("Dane przychodzą różnie: pobieramy je sami o ustalonej porze, platforma wysyła je sama (webhook), dostajemy "
             "plik albo ręcznie doładowujemy historię.", ["DeliveryMode"]),
            ("Dostawa kończy się w całości, częściowo albo wcale.", ["DeliveryStatus"]),
            ("Błąd dotyczy całej dostawy (np. odrzucony klucz API) albo jednego rekordu (brak pola) i bywa różnego "
             "rodzaju.", ["DeliveryError", "ErrorType"]),
            ("Ta sama wersja API ma środowisko testowe i produkcyjne – przy dostawie zapisujemy, którego użyliśmy, żeby "
             "dane testowe nie wymieszały się z prawdziwymi.", ["DataDelivery", "APIEnvironment"]),
            ("Surową kopię rekordu trzymamy bez zmian, żeby po poprawce programu przetworzyć ją jeszcze raz; po skrócie "
             "treści rozpoznajemy duplikaty.", ["RawRecord"]),
        ],
        "Czy surowe dane (RawRecord) trzymać w bazie, czy wystarczy plik na dysku i odnośnik do niego?",
        [(2, "zbiór raw_postings"), (6, "zbiory api_access_log i job_runs")],
        [
            slownik("DeliveryMode", 20, "Sposób, w jaki dane do nas trafiły.",
                    ["Pobranie według harmonogramu", "Powiadomienie od platformy (webhook)", "Plik z eksportem",
                     "Ręczne doładowanie historii"], (0, 0), opis_nazwy="Nazwa sposobu dostawy"),
            slownik("DeliveryStatus", 20, "Wynik dostawy.", ["W toku", "Zakończona", "Zakończona częściowo", "Nieudana"],
                    (2, 0), dlugosc=30, opis_nazwy="Nazwa wyniku"),
            tabela("DataDelivery", 1000000000, "Jedna dostawa danych jednym endpointem.", [
                fk("APIEndpoint", "Którym endpointem przyszły dane"),
                fk("APIEnvironment", "Którym środowiskiem (testowym czy produkcyjnym) pobraliśmy dane"),
                fk("DeliveryMode", "Sposób dostawy"),
                fk("DeliveryStatus", "Wynik dostawy"),
                kol("StartedAt", "TIMESTAMP", "Początek"),
                kol("FinishedAt", "TIMESTAMP", "Koniec", pusta=True),
                kol("RecordsReceived", "NUMBER(7)", "Ile rekordów przyszło", pusta=True),
                kol("RecordsAccepted", "NUMBER(7)", "Ile rekordów przyjęliśmy", pusta=True),
            ], (1, 1), rodzaj="zdarzenia", warunki=["RecordsAccepted <= RecordsReceived",
                                                    po_kolei("StartedAt", "FinishedAt")]),
            tabela("RawRecord", 100000000000, "Rekord dokładnie w takiej postaci, w jakiej przyszedł od platformy.", [
                fk("DataDelivery", "Dostawa"),
                kol("ExternalRecordId", "VARCHAR2(100)", "Numer rekordu u platformy"),
                kol("RecordPayload", "CLOB", "Treść rekordu bez zmian (np. JSON)"),
                kol("PayloadHash", "VARCHAR2(64)", "Skrót SHA-256 treści – do wykrywania duplikatów"),
                kol("ReceivedAt", "TIMESTAMP", "Kiedy rekord przyszedł"),
            ], (0, 2)),
            tabela("DeliveryError", 1000000000, "Błąd dostawy albo pojedynczego rekordu.", [
                fk("DataDelivery", "Dostawa"),
                fk("RawRecord", "Którego rekordu dotyczy (puste = całej dostawy)", pusta=True),
                fk("ErrorType", "Rodzaj błędu"),
                kol("ErrorMessage", "VARCHAR2(400)", "Treść błędu", pusta=True),
                kol("OccurredAt", "TIMESTAMP", "Kiedy wystąpił"),
            ], (1, 2), rodzaj="zdarzenia"),
            slownik("ErrorType", 50, "Rodzaj błędu przy odbiorze danych.",
                    ["Brak wymaganego pola", "Zły format danych", "Odrzucony klucz API", "Przekroczony limit zapytań",
                     "Brak odpowiedzi platformy", "Nieznana wersja API"], (2, 2), opis_nazwy="Nazwa rodzaju błędu"),
        ],
        zewnetrzne={"APIEndpoint": (1, 0), "APIEnvironment": (0, 1)},
    ),
    # ───────────── B. FIRMA ─────────────
    organizm(
        5, "B", "Konto firmy na platformie",
        "Profil, pod którym ktoś publikuje ogłoszenia – zanim wiemy, jaka firma za nim stoi.",
        "Konto to w szerszym kontekście profil, pod którym ktoś publikuje ogłoszenia na jednej platformie. To jeszcze "
        "nie jest firma: za kontem może stać firma, agencja, osoba prywatna albo urząd, a dane konta wpisał sam "
        "właściciel i nikt ich nie sprawdził.",
        [
            ("Konto prowadzi firma, agencja rekrutacyjna, osoba prywatna albo instytucja publiczna.", ["AccountType"]),
            ("Platforma może konto zawiesić albo usunąć, a potem przywrócić – stan konta jest w wersjach, więc historia "
             "zostaje.", ["AccountStatus", "EmployerAccountVersion"]),
            ("Dane konta zmieniają się w czasie – firma może zmienić nazwę, żeby uciec od złych opinii. Każda zmiana to "
             "nowy wiersz z datami, a aktualny jest jeden (flaga).", ["EmployerAccountVersion"]),
            ("Numer konta jest unikalny tylko w obrębie jednej platformy, dlatego klucz unikalny to platforma + numer. "
             "Konto wskazuje wprost firmę, do której należy – tak widać, na jakich platformach firma publikuje.",
             ["EmployerAccount"]),
        ],
        "Czy historię zmian konta trzymać jako wersje całego wiersza – tak jest teraz – czy jako dziennik zmian "
        "pojedynczych pól?",
        [(1, "zbiór employer_accounts")],
        [
            slownik("AccountType", 20, "Kto prowadzi konto.", ["Firma", "Agencja rekrutacyjna", "Osoba prywatna",
                                                             "Instytucja publiczna"], (0, 1),
                    opis_nazwy="Nazwa rodzaju konta"),
            slownik("AccountStatus", 20, "Stan konta na platformie.", ["Aktywne", "Zawieszone przez platformę", "Usunięte"],
                    (0, 2), opis_nazwy="Nazwa stanu"),
            tabela("EmployerAccount", 5000000, "Konto firmy na jednej platformie – łączy firmę z platformą.", [
                fk("SourcePlatform", "Platforma"),
                fk("Employer", "Firma, do której należy konto – aktualne powiązanie (dowody i historia: "
                   "AccountEmployerLink); puste, dopóki nie ustalimy firmy", pusta=True),
                kol("ExternalAccountId", "VARCHAR2(50)", "Numer konta w serwisie"),
                fk("AccountType", "Kto prowadzi konto"),
                kol("FirstSeenAt", "TIMESTAMP", "Kiedy pierwszy raz dostaliśmy to konto"),
            ], (1, 1), unikalne=[("SourcePlatformKey", "ExternalAccountId")]),
            tabela("EmployerAccountVersion", 20000000, "Wersja danych konta – każda zmiana to nowy wiersz, aktualny jest "
                   "jeden.", [
                       fk("EmployerAccount", "Konto"),
                       kol("AccountName", "VARCHAR2(200)", "Nazwa konta"),
                       kol("DeclaredNIP", "VARCHAR2(10)", "NIP wpisany przez właściciela konta (niesprawdzony)", pusta=True),
                       kol("WebsiteURL", "VARCHAR2(200)", "Strona www podana w koncie", pusta=True),
                       fk("AccountStatus", "Stan konta w tej wersji"),
                       flaga("IsVerifiedByPlatform", "1 = platforma sama sprawdziła firmę"),
                       kol("ValidFrom", "TIMESTAMP", "Od kiedy dane są takie"),
                       kol("ValidTo", "TIMESTAMP", "Do kiedy (puste = wersja aktualna)", pusta=True),
                       flaga("IsCurrent", "1 = wersja aktualna"),
                       fk("RawRecord", "Rekord, z którego pochodzi ta wersja", pusta=True),
                   ], (1, 2), rodzaj="historia",
                   warunki=[po_kolei("ValidFrom", "ValidTo", ostro=True), zamkniety("IsCurrent", "ValidTo")],
                   unikalne_gdy=[("IsCurrent = 1", ("EmployerAccountKey",))]),
        ],
        zewnetrzne={"SourcePlatform": (1, 0), "Employer": (2, 1), "RawRecord": (2, 2)},
    ),
    organizm(
        6, "B", "Firma w rejestrach publicznych",
        "Podmiot prawny stojący za ogłoszeniami, sprawdzony w rejestrach państwowych.",
        "Pracodawca to w szerszym kontekście podmiot prawny zapisany w rejestrze państwowym – to on odpowiada za "
        "ogłoszenie, a nie konto na platformie. Sprawdzamy go w rejestrach, żeby wykryć firmy fikcyjne, wykreślone "
        "albo założone tydzień temu.",
        [
            ("Podmiot ma różną formę prawną: spółka z o.o., spółka akcyjna, jednoosobowa działalność, fundacja, urząd, "
             "firma zagraniczna. Forma ma urzędowy kod z rejestru REGON (np. 117, 099) – zapisujemy go obok klucza, jako "
             "tekst.", ["LegalForm"]),
            ("Firma ma kilka numerów naraz (NIP, REGON, KRS), a firma zagraniczna – zupełnie inne. Dlatego numery są w "
             "osobnej tabeli, a nie w kolumnach NIP, REGON i KRS.", ["EmployerIdentifier", "IdentifierType"]),
            ("Sprawdzamy w kilku rejestrach i wielokrotnie w czasie; rejestr może firmy nie znaleźć albo podać inny "
             "status niż poprzednio.", ["PublicRegistry", "RegistryCheck"]),
            ("Firma prowadzi kilka rodzajów działalności (PKD), jeden jest główny, a działalności zmieniają się w czasie – "
             "przypisanie ma daty i flagę. Sama klasyfikacja też się zmienia (PKD 2007, PKD 2025).",
             ["PKDCode", "PKDClassification", "EmployerPKD"]),
            ("Status firmy zmienia się: aktywna, zawieszona, w likwidacji, wykreślona.", ["EmployerStatus"]),
        ],
        "Czy aktualny status firmy trzymać przy firmie (Employer.EmployerStatusKey – tak jest teraz), czy brać go zawsze "
        "z ostatniego sprawdzenia w RegistryCheck?",
        [(1, "zbiory employers, registry_snapshots"), (6, "słownik legal_form_dictionary")],
        [
            slownik("LegalForm", 99, "Forma prawna podmiotu.",
                    [("Spółka z ograniczoną odpowiedzialnością", "sp. z o.o.", "117"), ("Spółka akcyjna", "S.A.", "116"),
                     ("Jednoosobowa działalność gospodarcza", "JDG", "099"), ("Spółka cywilna", "s.c.", "019"),
                     ("Spółka jawna", "sp.j.", "118"), ("Fundacja", None, "048"), ("Stowarzyszenie", None, "155"),
                     ("Jednostka sektora publicznego", None, None), ("Firma zagraniczna", None, None)], (0, 0),
                    dlugosc=60, opis_nazwy="Pełna nazwa formy prawnej",
                    kolumny=[kol("LegalFormShortName", "VARCHAR2(20)", "Skrót, np. sp. z o.o.", pusta=True), _forma],
                    warunki=[_forma_ck]),
            slownik("PKDClassification", 9, "Wersja klasyfikacji PKD – wybierana z listy, a nie wpisywana.",
                    [("PKD 2007", "2008-01-01"), ("PKD 2025", "2025-01-01")], (3, 0), dlugosc=20,
                    opis_nazwy="Nazwa klasyfikacji",
                    kolumny=[kol("ValidFrom", "DATE", "Od kiedy obowiązuje")]),
            tabela("PKDCode", 2000, "Rodzaj działalności z klasyfikacji PKD.", [
                _pkd,
                kol("PKDName", "VARCHAR2(250)", "Nazwa działalności"),
                fk("PKDClassification", "Wersja klasyfikacji"),
            ], (2, 0), rodzaj="słownik", unikalne=[("PKDSymbol", "PKDClassificationKey")], warunki=[_pkd_ck]),
            tabela("EmployerIdentifier", 15000000, "Numer identyfikacyjny firmy – NIP, REGON, KRS albo numer zagraniczny.", [
                fk("Employer", "Firma"),
                fk("IdentifierType", "Rodzaj numeru"),
                kol("IdentifierValue", "VARCHAR2(30)", "Numer – tekst, bo może zaczynać się od zera"),
                flaga("IsChecksumValid", "1 = numer przeszedł kontrolę sumy kontrolnej"),
            ], (0, 1), unikalne=[("IdentifierTypeKey", "IdentifierValue")]),
            tabela("Employer", 5000000, "Podmiot prawny – jeden wiersz to jedna prawdziwa firma. Dla niego liczymy Trust "
                   "Score.", [
                       kol("OfficialName", "VARCHAR2(250)", "Nazwa urzędowa"),
                       fk("LegalForm", "Forma prawna"),
                       fk("Country", "Kraj rejestracji"),
                       fk("EmployerStatus", "Aktualny status"),
                       kol("RegistrationDate", "DATE", "Data wpisu do rejestru", pusta=True),
                   ], (1, 1)),
            tabela("EmployerPKD", 20000000, "Rodzaj działalności firmy – przypisanie w czasie firmy do kodu PKD.", [
                fk("Employer", "Firma"),
                fk("PKDCode", "Kod PKD"),
                flaga("IsMainActivity", "1 = działalność główna"),
                kol("ValidFrom", "DATE", "Od kiedy firma prowadzi tę działalność (puste = nie wiemy)", pusta=True),
                kol("ValidTo", "DATE", "Do kiedy (puste = nadal)", pusta=True),
                flaga("IsCurrent", "1 = działalność prowadzona teraz"),
            ], (2, 1), rodzaj="przypisanie",
                warunki=[po_kolei("ValidFrom", "ValidTo"), zamkniety("IsCurrent", "ValidTo")],
                unikalne_gdy=[("IsCurrent = 1", ("EmployerKey", "PKDCodeKey")),
                              ("IsCurrent = 1 AND IsMainActivity = 1", ("EmployerKey",))]),
            tabela("IdentifierType", 20, "Rodzaj numeru identyfikacyjnego.", [
                kol("IdentifierTypeName", "VARCHAR2(40)", "Nazwa rodzaju numeru", unikalna=True),
                kol("ValueFormat", "VARCHAR2(60)", "Jak wygląda poprawny numer"),
            ], (0, 2), rodzaj="słownik", wartosci=[("NIP", "10 cyfr, ostatnia to suma kontrolna"),
                                                   ("REGON", "9 albo 14 cyfr"), ("KRS", "10 cyfr"),
                                                   ("Numer VAT UE", "kod kraju i numer"),
                                                   ("Zagraniczny numer rejestrowy", "dowolny")]),
            tabela("RegistryCheck", 300000000, "Jedno sprawdzenie firmy w jednym rejestrze. Nowe sprawdzenie to nowy wiersz.", [
                fk("Employer", "Firma"),
                fk("PublicRegistry", "Rejestr"),
                kol("CheckedAt", "TIMESTAMP", "Kiedy sprawdzono"),
                flaga("WasFound", "1 = rejestr znalazł firmę"),
                fk("EmployerStatus", "Status podany przez rejestr", nazwa="ReportedStatusKey", pusta=True),
                kol("ReportedName", "VARCHAR2(250)", "Nazwa podana przez rejestr", pusta=True),
            ], (1, 2), rodzaj="zdarzenia"),
            slownik("EmployerStatus", 20, "Status firmy w rejestrze.",
                    ["Aktywna", "Zawieszona", "W likwidacji", "W upadłości", "Wykreślona", "Nieznaleziona w rejestrze"],
                    (2, 2), opis_nazwy="Nazwa statusu"),
            tabela("PublicRegistry", 20, "Rejestr państwowy, w którym sprawdzamy firmy.", [
                kol("PublicRegistryName", "VARCHAR2(60)", "Nazwa rejestru", unikalna=True),
                fk("IdentifierType", "Po jakim numerze pytamy rejestr"),
                kol("DailyQueryLimit", "NUMBER(7)", "Ile zapytań dziennie pozwala rejestr", pusta=True),
            ], (0, 3), rodzaj="słownik", wartosci=[("Krajowy Rejestr Sądowy (KRS)", 3, None), ("CEIDG", 1, None),
                                                   ("Rejestr REGON (GUS)", 2, None),
                                                   ("Biała lista podatników VAT", 1, None),
                                                   ("VIES – rejestr VAT UE", 4, None)]),
        ],
        zewnetrzne={"Country": (1, 0)},
    ),
    organizm(
        7, "B", "Powiązanie kont z firmą",
        "Które konta z różnych platform należą do tej samej firmy – z dowodami i historią zmian.",
        "Powiązanie to w szerszym kontekście twierdzenie: „to konto na tej platformie należy do tej firmy z rejestru”. "
        "Twierdzenie może być pewne albo tylko prawdopodobne, może się okazać błędne i trzeba umieć je cofnąć. Dzięki "
        "niemu jedna firma ma jeden Trust Score, choć ma konta na kilku platformach.",
        [
            ("Dopasowanie robimy różnymi sposobami: ten sam NIP (pewne), podobna nazwa i ta sama strona www "
             "(prawdopodobne), decyzja moderatora, potwierdzenie przez firmę.", ["MatchMethod", "AccountEmployerLink"]),
            ("Każde dopasowanie ma dowody różnego rodzaju: zgodny NIP, podobna nazwa, ta sama domena.",
             ["LinkEvidence", "EvidenceType"]),
            ("Konto agencji rekrutacyjnej publikuje ogłoszenia dla wielu klientów – wtedy łączymy dwie firmy ze sobą, z "
             "datą od, datą do i flagą „aktywne”.", ["AgencyClient"]),
            ("Błędne połączenie trzeba cofnąć, ale nie usunąć: powiązanie dostaje datę rozłączenia i flagę 0, a zmiana – "
             "wpis w historii z autorem (użytkownik z organizmu 9).", ["LinkChange", "LinkChangeType"]),
        ],
        "Czy relację agencja–klient (AgencyClient) trzymać tutaj, czy przy ogłoszeniu (ogłoszenie agencji wskazuje "
        "klienta)?",
        [(1, "zbiory employer_account_links, employer_merge_log")],
        [
            slownik("MatchMethod", 20, "Sposób, w jaki dopasowaliśmy konto do firmy.",
                    ["Ten sam NIP", "Podobna nazwa i ta sama strona www", "Decyzja moderatora", "Potwierdzenie przez firmę"],
                    (1, 0), opis_nazwy="Nazwa sposobu dopasowania"),
            tabela("LinkEvidence", 30000000, "Dowód, na którym opiera się powiązanie.", [
                fk("AccountEmployerLink", "Powiązanie"),
                fk("EvidenceType", "Rodzaj dowodu"),
                kol("EvidenceValue", "VARCHAR2(250)", "Treść dowodu, np. „ten sam NIP w koncie i w KRS”"),
            ], (0, 1)),
            tabela("AccountEmployerLink", 10000000, "Powiązanie konta na platformie z firmą z rejestru – przypisanie w "
                   "czasie; aktywne jest najwyżej jedno na konto.", [
                       fk("EmployerAccount", "Konto"),
                       fk("Employer", "Firma"),
                       fk("MatchMethod", "Sposób dopasowania"),
                       kol("MatchConfidence", "NUMBER(3,2)", "Pewność od 0 do 1"),
                       kol("LinkedAt", "TIMESTAMP", "Kiedy połączono"),
                       kol("UnlinkedAt", "TIMESTAMP", "Kiedy cofnięto (puste = obowiązuje)", pusta=True),
                       flaga("IsActive", "1 = powiązanie obowiązuje"),
                   ], (1, 1), rodzaj="przypisanie",
                   warunki=["MatchConfidence BETWEEN 0 AND 1", po_kolei("LinkedAt", "UnlinkedAt"),
                            zamkniety("IsActive", "UnlinkedAt")],
                   unikalne_gdy=[("IsActive = 1", ("EmployerAccountKey",))]),
            tabela("AgencyClient", 500000, "Agencja rekrutacyjna i firma, dla której rekrutuje – dwa klucze do tej samej "
                   "tabeli, przypisanie w czasie.", [
                       fk("Employer", "Agencja rekrutacyjna", nazwa="AgencyEmployerKey"),
                       fk("Employer", "Firma, dla której agencja rekrutuje", nazwa="ClientEmployerKey"),
                       kol("ValidFrom", "DATE", "Od kiedy"),
                       kol("ValidTo", "DATE", "Do kiedy (puste = nadal)", pusta=True),
                       flaga("IsActive", "1 = współpraca trwa"),
                   ], (2, 1), rodzaj="przypisanie", unikalne=[("AgencyEmployerKey", "ClientEmployerKey", "ValidFrom")],
                   warunki=["AgencyEmployerKey <> ClientEmployerKey", po_kolei("ValidFrom", "ValidTo"),
                            zamkniety("IsActive", "ValidTo")],
                   unikalne_gdy=[("IsActive = 1", ("AgencyEmployerKey", "ClientEmployerKey"))]),
            slownik("EvidenceType", 20, "Rodzaj dowodu powiązania.",
                    ["Zgodny NIP", "Podobna nazwa", "Ta sama domena strony www", "Ten sam adres",
                     "Dokument przesłany przez firmę"], (0, 2), opis_nazwy="Nazwa rodzaju dowodu"),
            tabela("LinkChange", 30000000, "Zmiana powiązania – historia połączeń i rozłączeń, z autorem.", [
                fk("AccountEmployerLink", "Powiązanie"),
                fk("LinkChangeType", "Co zmieniono"),
                kol("ChangedAt", "TIMESTAMP", "Kiedy"),
                kol("ChangeReason", "VARCHAR2(300)", "Dlaczego", pusta=True),
                fk("AppUser", "Kto zmienił (puste = program)", pusta=True),
            ], (1, 2), rodzaj="zdarzenia"),
            slownik("LinkChangeType", 20, "Rodzaj zmiany powiązania.",
                    ["Połączono", "Rozłączono", "Przeniesiono do innej firmy", "Zmieniono pewność"], (2, 2),
                    opis_nazwy="Nazwa rodzaju zmiany"),
        ],
        zewnetrzne={"EmployerAccount": (0, 0), "Employer": (2, 0), "AppUser": (1, 3)},
    ),
    # ───────────── C. OGŁOSZENIE ─────────────
    organizm(
        8, "C", "Ogłoszenie i miejsce pracy",
        "Samo ogłoszenie: kto je opublikował, kiedy, dla jakich poziomów, w jakich trybach i w których miejscowościach.",
        "Ogłoszenie to w szerszym kontekście oferta pracy opublikowana przez konto na platformie w określonym czasie. "
        "Samo ogłoszenie nie mówi jeszcze, czy praca naprawdę istnieje – dlatego zapisujemy je dokładnie, żeby później "
        "porównywać kolejne publikacje.",
        [
            ("Ogłoszenie bywa aktywne, wygasłe, zamknięte przed terminem, wstrzymane albo usunięte przez platformę.",
             ["PostingStatus"]),
            ("Jedno ogłoszenie dotyczy kilku miejscowości naraz, a w jednej miejscowości są tysiące ogłoszeń – relacja "
             "wiele do wielu.", ["Location", "PostingLocation"]),
            ("Jedno ogłoszenie szuka kilku poziomów naraz (np. Mid/Senior) i daje kilka trybów pracy (hybrydowa albo "
             "zdalna) – to też relacje wiele do wielu, a nie jedna kolumna.",
             ["SeniorityLevel", "PostingSeniority", "WorkMode", "PostingWorkMode"]),
            ("Kolejność poziomów pozwala wykryć ten sam etat ogłaszany raz jako Senior, raz jako Mid.", ["SeniorityLevel"]),
            ("Miejscowość i województwo mają urzędowe kody TERYT (SIMC i 02–32) – wybieramy je z listy, a nie wpisujemy.",
             ["Location", "Region"]),
        ],
        "Treść ogłoszenia jest w organizmie 5 (wersje treści). Czy tytuł też przenieść tam, czy zostawić go tutaj – tak "
        "jak teraz?",
        [(2, "zbiór job_postings")],
        [
            slownik("PostingStatus", 20, "Stan ogłoszenia.",
                    ["Aktywne", "Wygasłe", "Zamknięte przed terminem", "Usunięte przez platformę", "Wstrzymane"],
                    (1, 0), opis_nazwy="Nazwa stanu"),
            slownik("SeniorityLevel", 20, "Poziom stanowiska.",
                    [("Stażysta", 1), ("Junior", 2), ("Mid (samodzielny)", 3), ("Senior", 4), ("Ekspert", 5),
                     ("Kierownik", 6)], (0, 2), opis_nazwy="Nazwa poziomu",
                    kolumny=[kol("SeniorityRank", "NUMBER(2)", "Kolejność poziomów (1 = najniższy)")]),
            tabela("JobPosting", 100000000, "Ogłoszenie o pracę opublikowane przez konto na platformie.", [
                fk("EmployerAccount", "Konto, które opublikowało ogłoszenie"),
                kol("ExternalPostingId", "VARCHAR2(50)", "Numer ogłoszenia w serwisie"),
                kol("PostingTitle", "VARCHAR2(200)", "Tytuł (aktualny)"),
                fk("PostingStatus", "Stan ogłoszenia"),
                kol("VacancyCount", "NUMBER(3)", "Ilu osób szuka", pusta=True),
                kol("PublishedDate", "DATE", "Data pierwszej publikacji"),
                kol("ExpiryDate", "DATE", "Planowana data końca", pusta=True),
                fk("RawRecord", "Rekord, z którego powstało ogłoszenie", pusta=True),
            ], (1, 1), unikalne=[("EmployerAccountKey", "ExternalPostingId")],
                warunki=[po_kolei("PublishedDate", "ExpiryDate"), "VacancyCount > 0"]),
            tabela("PostingSeniority", 150000000, "Poziom stanowiska w ogłoszeniu – tabela łącząca, bo ogłoszenie bywa dla "
                   "kilku poziomów naraz.", [
                       fk("JobPosting", "Ogłoszenie"),
                       fk("SeniorityLevel", "Poziom"),
                   ], (0, 1), rodzaj="łącząca", unikalne=[("JobPostingKey", "SeniorityLevelKey")]),
            slownik("WorkMode", 20, "Tryb pracy.", ["Stacjonarna", "Hybrydowa", "Zdalna", "W terenie"], (2, 2),
                    dlugosc=30, opis_nazwy="Nazwa trybu pracy"),
            tabela("PostingWorkMode", 150000000, "Tryb pracy w ogłoszeniu – tabela łącząca, bo ogłoszenie daje kilka trybów "
                   "do wyboru.", [
                       fk("JobPosting", "Ogłoszenie"),
                       fk("WorkMode", "Tryb pracy"),
                   ], (2, 1), rodzaj="łącząca", unikalne=[("JobPostingKey", "WorkModeKey")]),
            tabela("PostingLocation", 200000000, "Miejsce pracy w ogłoszeniu – tabela łącząca ogłoszenia z miejscowościami.", [
                fk("JobPosting", "Ogłoszenie"),
                fk("Location", "Miejscowość"),
                flaga("IsMainLocation", "1 = główne miejsce pracy"),
            ], (1, 2), rodzaj="łącząca", unikalne=[("JobPostingKey", "LocationKey")],
                unikalne_gdy=[("IsMainLocation = 1", ("JobPostingKey",))]),
            tabela("Location", 200000, "Miejscowość – z urzędowym kodem TERYT, gdy leży w Polsce.", [
                kol("CityName", "VARCHAR2(80)", "Nazwa miejscowości"),
                _simc,
                fk("Region", "Województwo albo region (puste, gdy nie wiemy)", pusta=True),
                fk("Country", "Kraj"),
            ], (1, 3), rodzaj="słownik", warunki=[_simc_ck]),
            tabela("Region", 500, "Województwo albo region – wybierane z listy, a nie wpisywane.", [
                kol("RegionName", "VARCHAR2(80)", "Nazwa, np. małopolskie"),
                _woj,
                fk("Country", "Kraj"),
            ], (2, 3), rodzaj="słownik", unikalne=[("CountryKey", "RegionName"), ("CountryKey", "RegionCode")],
                warunki=[_woj_ck],
                wartosci=[(n, c, 1) for n, c in [
                    ("dolnośląskie", "02"), ("kujawsko-pomorskie", "04"), ("lubelskie", "06"), ("lubuskie", "08"),
                    ("łódzkie", "10"), ("małopolskie", "12"), ("mazowieckie", "14"), ("opolskie", "16"),
                    ("podkarpackie", "18"), ("podlaskie", "20"), ("pomorskie", "22"), ("śląskie", "24"),
                    ("świętokrzyskie", "26"), ("warmińsko-mazurskie", "28"), ("wielkopolskie", "30"),
                    ("zachodniopomorskie", "32")]]),
        ],
        zewnetrzne={"EmployerAccount": (0, 0), "RawRecord": (2, 0), "Country": (1, 4)},
    ),
    organizm(
        9, "C", "Warunki zatrudnienia",
        "Na jakiej umowie, za ile i z jakimi dodatkami – obietnica, którą firma składa w ogłoszeniu.",
        "Warunki to w szerszym kontekście obietnica, którą firma składa w ogłoszeniu: rodzaj umowy, wynagrodzenie i "
        "dodatki. Ich brak albo zmiana – w kolejnych publikacjach albo przy edycji tego samego ogłoszenia – to ważny "
        "sygnał dla Trust Score.",
        [
            ("Jedno ogłoszenie często daje do wyboru kilka umów, każdą z innymi widełkami (np. umowa o pracę 12–15 tys. zł "
             "brutto, B2B 15–19 tys. zł netto).", ["PostingSalary", "ContractType"]),
            ("Kwota bywa godzinowa, miesięczna albo roczna; brutto albo netto; w złotych, euro albo dolarach.",
             ["SalaryPeriod", "Currency"]),
            ("Brak widełek też jest informacją – firma podaje umowę, ale bez kwoty, dlatego kwoty mogą być puste.",
             ["PostingSalary"]),
            ("Firma zmienia widełki przy edycji ogłoszenia – stare zostają w historii (data od, data do, flaga), bo zmiana "
             "jest sygnałem.", ["PostingSalary"]),
            ("Benefity powtarzają się między ogłoszeniami i dają się pogrupować.",
             ["Benefit", "BenefitCategory", "PostingBenefit"]),
        ],
        "Czy przeliczać kwoty do jednej waluty i jednego okresu (np. złote miesięcznie brutto) w osobnej kolumnie, żeby "
        "łatwiej porównywać ogłoszenia?",
        [(2, "zbiór posting_features (widełki, umowa)")],
        [
            tabela("Currency", 300, "Waluta.", [
                _waluta,
                kol("CurrencyName", "VARCHAR2(40)", "Nazwa waluty"),
            ], (0, 0), rodzaj="słownik", warunki=[_waluta_ck],
                wartosci=[("PLN", "złoty"), ("EUR", "euro"), ("USD", "dolar amerykański"), ("GBP", "funt brytyjski")]),
            slownik("ContractType", 20, "Rodzaj umowy.",
                    ["Umowa o pracę", "Kontrakt B2B", "Umowa zlecenie", "Umowa o dzieło", "Staż lub praktyki",
                     "Umowa na zastępstwo"], (1, 0), opis_nazwy="Nazwa rodzaju umowy"),
            slownik("SalaryPeriod", 20, "Okres, za który podano kwotę.", ["Za godzinę", "Miesięcznie", "Rocznie", "Za projekt"],
                    (0, 1), dlugosc=20, opis_nazwy="Nazwa okresu"),
            tabela("PostingSalary", 300000000, "Umowa z widełkami w ogłoszeniu – kilka umów na ogłoszenie, z historią zmian.", [
                fk("JobPosting", "Ogłoszenie"),
                fk("ContractType", "Rodzaj umowy"),
                kol("SalaryFrom", "NUMBER(10,2)", "Widełki od (puste = nie podano)", pusta=True),
                kol("SalaryTo", "NUMBER(10,2)", "Widełki do", pusta=True),
                fk("Currency", "Waluta (puste, gdy brak kwoty)", pusta=True),
                fk("SalaryPeriod", "Za jaki okres (puste, gdy brak kwoty)", pusta=True),
                flaga("IsGross", "1 = kwota brutto, 0 = netto", pusta=True),
                kol("ValidFrom", "TIMESTAMP", "Od kiedy ogłoszenie podawało te warunki"),
                kol("ValidTo", "TIMESTAMP", "Do kiedy (puste = nadal)", pusta=True),
                flaga("IsCurrent", "1 = warunki aktualne"),
            ], (1, 1), rodzaj="historia",
                warunki=["SalaryFrom IS NULL OR SalaryTo IS NULL OR SalaryFrom <= SalaryTo",
                         "SalaryFrom >= 0 AND SalaryTo >= 0",
                         "(SalaryFrom IS NULL AND SalaryTo IS NULL) OR (CurrencyKey IS NOT NULL AND SalaryPeriodKey IS NOT NULL)",
                         po_kolei("ValidFrom", "ValidTo", ostro=True), zamkniety("IsCurrent", "ValidTo")],
                unikalne_gdy=[("IsCurrent = 1", ("JobPostingKey", "ContractTypeKey"))]),
            tabela("PostingBenefit", 500000000, "Benefit w ogłoszeniu – tabela łącząca ogłoszenia z benefitami.", [
                fk("JobPosting", "Ogłoszenie"),
                fk("Benefit", "Benefit"),
            ], (2, 1), rodzaj="łącząca", unikalne=[("JobPostingKey", "BenefitKey")]),
            tabela("Benefit", 1000, "Dodatek do pracy, np. prywatna opieka medyczna.", [
                kol("BenefitName", "VARCHAR2(80)", "Nazwa benefitu", unikalna=True),
                fk("BenefitCategory", "Grupa benefitu"),
            ], (2, 2), rodzaj="słownik", wartosci=[("Prywatna opieka medyczna", 1), ("Karta sportowa", 2),
                                                   ("Budżet szkoleniowy", 3), ("Elastyczne godziny pracy", 4),
                                                   ("Premia roczna", 5)]),
            slownik("BenefitCategory", 20, "Grupa benefitów.", ["Zdrowie", "Sport i rekreacja", "Rozwój", "Elastyczność",
                                                               "Finanse"], (2, 3), dlugosc=30, opis_nazwy="Nazwa grupy"),
        ],
        zewnetrzne={"JobPosting": (2, 0)},
    ),
    organizm(
        10, "C", "Wymagania i obowiązki",
        "Czego firma oczekuje od kandydata i co ma on robić – rozpisane na pola, żeby dało się porównywać.",
        "Wymaganie to w szerszym kontekście umiejętność albo cecha kandydata, której firma oczekuje – z określoną "
        "ważnością i poziomem. Rozpisane na pola pozwalają porównać kolejne publikacje tego samego stanowiska i wykryć "
        "sprzeczności, np. juniora z pięcioletnim doświadczeniem.",
        [
            ("Wymaganie jest konieczne albo tylko mile widziane.", ["RequirementLevel"]),
            ("Umiejętności są różnego rodzaju: technologia, język obcy, wykształcenie, certyfikat, uprawnienie (np. prawo "
             "jazdy) i umiejętności miękkie.", ["Skill", "SkillCategory"]),
            ("Każdy rodzaj ma inną skalę poziomów: języki A1–C2, technologie od podstawowego do zaawansowanego.",
             ["ProficiencyLevel"]),
            ("Firmy piszą to samo różnie: „JS”, „JavaScript”, „Java Script”.", ["SkillSynonym"]),
            ("Informację podała platforma w osobnym polu, znalazła ją reguła tekstowa albo model AI – zapisujemy, skąd "
             "jest.", ["ExtractionMethod"]),
            ("Obowiązki to zwykle zdania, a nie wartości ze słownika.", ["PostingResponsibility"]),
        ],
        "Czy obowiązki (PostingResponsibility) też rozbić na słownik, jak umiejętności, czy zostawić je jako zdania – tak "
        "jak teraz?",
        [(2, "zbiór posting_features"), (6, "słowniki skills_dictionary, seniority_dictionary")],
        [
            slownik("RequirementLevel", 9, "Ważność wymagania.", ["Wymagane", "Mile widziane"], (0, 0), dlugosc=20,
                    opis_nazwy="Nazwa ważności"),
            tabela("PostingResponsibility", 500000000, "Obowiązek opisany w ogłoszeniu.", [
                fk("JobPosting", "Ogłoszenie"),
                kol("ResponsibilityText", "VARCHAR2(400)", "Treść obowiązku"),
                fk("ExtractionMethod", "Skąd wiemy"),
            ], (2, 0)),
            tabela("ProficiencyLevel", 200, "Poziom znajomości – każda grupa umiejętności ma własną skalę.", [
                kol("ProficiencyLevelName", "VARCHAR2(40)", "Nazwa poziomu, np. B2"),
                fk("SkillCategory", "Dla jakiej grupy umiejętności"),
                kol("ProficiencyRank", "NUMBER(2)", "Kolejność w skali (1 = najniższy)"),
            ], (0, 1), rodzaj="słownik", unikalne=[("SkillCategoryKey", "ProficiencyLevelName")],
                wartosci=[("A2", 3, 2), ("B1", 3, 3), ("B2", 3, 4), ("C1", 3, 5), ("Podstawowy", 1, 1),
                          ("Średniozaawansowany", 1, 2), ("Zaawansowany", 1, 3)]),
            tabela("PostingRequirement", 500000000, "Wymaganie w ogłoszeniu.", [
                fk("JobPosting", "Ogłoszenie"),
                fk("Skill", "Umiejętność"),
                fk("RequirementLevel", "Wymagane czy mile widziane"),
                fk("ProficiencyLevel", "Poziom (bywa niepodany)", pusta=True),
                kol("MinYearsExperience", "NUMBER(2)", "Minimalne doświadczenie w latach", pusta=True),
                fk("ExtractionMethod", "Skąd wiemy"),
            ], (1, 1), unikalne=[("JobPostingKey", "SkillKey")], warunki=["MinYearsExperience >= 0"]),
            slownik("ExtractionMethod", 20, "Skąd pochodzi informacja.",
                    ["Pole z API platformy", "Reguła tekstowa", "Model AI", "Wpisane ręcznie"], (2, 1),
                    opis_nazwy="Nazwa źródła informacji"),
            slownik("SkillCategory", 20, "Grupa umiejętności.",
                    ["Technologia lub narzędzie", "Umiejętność miękka", "Język obcy", "Wykształcenie", "Certyfikat",
                     "Uprawnienie"], (0, 2), opis_nazwy="Nazwa grupy"),
            tabela("Skill", 50000, "Umiejętność albo kwalifikacja.", [
                kol("SkillName", "VARCHAR2(80)", "Nazwa", unikalna=True),
                fk("SkillCategory", "Grupa"),
            ], (1, 2), rodzaj="słownik", wartosci=[("SQL", 1), ("Język angielski", 3), ("Komunikatywność", 2),
                                                   ("Wykształcenie wyższe", 4), ("Prawo jazdy kat. B", 6)]),
            tabela("SkillSynonym", 500000, "Inny zapis tej samej umiejętności.", [
                fk("Skill", "Umiejętność"),
                kol("SynonymText", "VARCHAR2(80)", "Zapis spotykany w ogłoszeniach", unikalna=True),
            ], (2, 2), wartosci=[(2, "angielski"), (2, "English"), (1, "język SQL")]),
        ],
        zewnetrzne={"JobPosting": (1, 0)},
    ),
    organizm(
        11, "C", "Historia i treść ogłoszenia",
        "Co działo się z ogłoszeniem w czasie i jak zmieniała się jego treść.",
        "Ogłoszenie w szerszym kontekście nie jest jednym stanem, tylko historią: jest publikowane, edytowane, "
        "odświeżane, wygasa i wraca. Ta historia i zmiany treści są najmocniejszym dowodem na ghost job.",
        [
            ("Zdarzenia są różne: publikacja, edycja, odświeżenie (podbicie), wygaśnięcie, zamknięcie przed terminem, "
             "ponowna publikacja, usunięcie.", ["PostingEvent", "PostingEventType"]),
            ("O zdarzeniu mówi platforma albo wykrywamy je sami (np. ogłoszenie zniknęło bez komunikatu); zdarzenie "
             "wpisane ręcznie ma autora.", ["EventSource"]),
            ("Każda edycja zmienia treść – trzymamy każdą wersję, żeby widzieć, co firma zmieniła; aktualna jest jedna "
             "(flaga).", ["PostingVersion"]),
            ("Powtarzalne fragmenty bywają ogólne (klauzula RODO) albo typowe dla jednej firmy (jej stopka „O nas”). "
             "Zgoda na „przyszłe rekrutacje” to sygnał zbierania CV na zapas.",
             ["BoilerplatePattern", "BoilerplateType", "VersionBoilerplate"]),
        ],
        "Czy pełne teksty wersji trzymać w bazie (CLOB – tak jest teraz), czy tylko skróty i różnice między wersjami?",
        [(2, "zbiory posting_events, posting_texts_clean"), (6, "boilerplate_patterns i employer_boilerplate")],
        [
            slownik("EventSource", 9, "Kto powiedział nam o zdarzeniu.",
                    ["Zgłoszone przez platformę", "Wykryte przez nas", "Wpisane przez moderatora"], (0, 0),
                    opis_nazwy="Nazwa źródła zdarzenia"),
            slownik("PostingEventType", 20, "Rodzaj zdarzenia w życiu ogłoszenia.",
                    ["Opublikowano", "Edytowano treść", "Odświeżono (podbito)", "Wygasło", "Zamknięto przed terminem",
                     "Opublikowano ponownie", "Usunięto"], (0, 1), opis_nazwy="Nazwa zdarzenia"),
            tabela("PostingEvent", 1000000000, "Zdarzenie w życiu ogłoszenia – tylko dopisujemy, nic nie zmieniamy.", [
                fk("JobPosting", "Ogłoszenie"),
                fk("PostingEventType", "Co się stało"),
                fk("EventSource", "Skąd wiemy"),
                kol("OccurredAt", "TIMESTAMP", "Kiedy"),
                fk("DataDelivery", "W której dostawie przyszła informacja", pusta=True),
                fk("AppUser", "Kto wpisał zdarzenie ręcznie (puste = platforma albo program)", pusta=True),
            ], (1, 1), rodzaj="zdarzenia"),
            tabela("PostingVersion", 300000000, "Wersja treści ogłoszenia – każda edycja to nowy wiersz, aktualna jest jedna.", [
                fk("JobPosting", "Ogłoszenie"),
                kol("VersionNumber", "NUMBER(3)", "Numer wersji (1, 2, 3…)"),
                kol("VersionTitle", "VARCHAR2(200)", "Tytuł w tej wersji"),
                kol("OriginalText", "CLOB", "Treść tak, jak przyszła"),
                kol("CleanText", "CLOB", "Treść bez stopek i klauzul", pusta=True),
                kol("TextHash", "VARCHAR2(64)", "Skrót treści – szybkie porównanie wersji"),
                kol("ValidFrom", "TIMESTAMP", "Od kiedy treść była taka"),
                kol("ValidTo", "TIMESTAMP", "Do kiedy (puste = aktualna)", pusta=True),
                flaga("IsCurrent", "1 = wersja aktualna"),
            ], (2, 1), rodzaj="historia", unikalne=[("JobPostingKey", "VersionNumber")],
                warunki=[po_kolei("ValidFrom", "ValidTo", ostro=True), zamkniety("IsCurrent", "ValidTo")],
                unikalne_gdy=[("IsCurrent = 1", ("JobPostingKey",))]),
            tabela("BoilerplatePattern", 100000, "Powtarzalny fragment tekstu do rozpoznania w ogłoszeniach.", [
                fk("BoilerplateType", "Rodzaj fragmentu"),
                kol("PatternText", "VARCHAR2(1000)", "Treść albo wzorzec fragmentu"),
                fk("Employer", "Firma, której to fragment (puste = wzorzec ogólny)", pusta=True),
            ], (3, 1)),
            tabela("VersionBoilerplate", 1000000000, "Fragment znaleziony w wersji ogłoszenia – tabela łącząca.", [
                fk("PostingVersion", "Wersja ogłoszenia"),
                fk("BoilerplatePattern", "Znaleziony fragment"),
            ], (2, 2), rodzaj="łącząca", unikalne=[("PostingVersionKey", "BoilerplatePatternKey")]),
            slownik("BoilerplateType", 20, "Rodzaj powtarzalnego fragmentu.",
                    ["Stopka „O nas”", "Klauzula RODO", "Zgoda na przyszłe rekrutacje", "Formatowanie HTML"], (3, 2),
                    opis_nazwy="Nazwa rodzaju fragmentu"),
        ],
        zewnetrzne={"DataDelivery": (1, 0), "JobPosting": (2, 0), "Employer": (3, 0), "AppUser": (1, 2)},
    ),
    organizm(
        12, "C", "Podobne ogłoszenia i rodziny",
        "Które ogłoszenia są powtórkami i jak długo to samo stanowisko krąży po platformach.",
        "Podobieństwo to w szerszym kontekście relacja między dwoma ogłoszeniami, zmierzona konkretną metodą. Z wielu "
        "takich par powstaje rodzina – wszystkie publikacje tego samego stanowiska jednej firmy w czasie. Historia "
        "rodziny (ile razy wracała, jak długo była widoczna) to główny sygnał ghost joba.",
        [
            ("Powtórka bywa dokładną kopią, tą samą treścią innymi słowami, tym samym etatem z innym poziomem albo tym "
             "samym ogłoszeniem na innej platformie.", ["SimilarityType"]),
            ("Podobieństwo liczymy różnymi metodami (porównanie tekstu, wektory znaczenia z modelu AI, porównanie cech). "
             "Nazwę metody wybieramy z listy, a jej wersje zapisujemy osobno – z jednej wersji każdej metody korzystamy "
             "teraz (flaga).", ["SimilarityMethod", "SimilarityMethodVersion"]),
            ("Para to dwa ogłoszenia z tej samej tabeli, więc tabela ma dwa klucze obce do JobPosting.",
             ["SimilarityPair"]),
            ("Rodzina zbiera wiele ogłoszeń; po przeliczeniu ogłoszenie może przejść do innej rodziny – członkostwo ma daty "
             "i flagę, a historię rodziny liczymy co jakiś czas od nowa (stan na dany dzień).",
             ["PostingFamily", "FamilyMember", "FamilyLifecycle"]),
        ],
        "Czy ogłoszenie może należeć do kilku rodzin naraz? Teraz w danej chwili tylko do jednej (indeks unikalny wśród "
        "aktualnych członkostw w FamilyMember).",
        [(2, "zbiory similar_posting_pairs, posting_families, posting_lifecycles")],
        [
            slownik("SimilarityType", 20, "Rodzaj powtórki.",
                    ["Dokładna kopia", "Ta sama treść innymi słowami", "Ten sam etat z innym poziomem",
                     "To samo ogłoszenie na innej platformie"], (0, 0), opis_nazwy="Nazwa rodzaju powtórki"),
            slownik("SimilarityMethod", 20, "Metoda liczenia podobieństwa – nazwa wybierana z listy.",
                    ["Porównanie tekstu", "Wektory znaczenia (model AI)", "Porównanie cech ogłoszenia"], (2, 0),
                    dlugosc=60, opis_nazwy="Nazwa metody"),
            tabela("SimilarityMethodVersion", 200, "Wersja metody liczenia podobieństwa – z jednej wersji każdej metody "
                   "korzystamy teraz.", [
                       fk("SimilarityMethod", "Metoda"),
                       kol("VersionLabel", "VARCHAR2(20)", "Wersja, np. 1.0"),
                       kol("ValidFrom", "DATE", "Od kiedy używana"),
                       kol("ValidTo", "DATE", "Do kiedy (puste = nadal)", pusta=True),
                       flaga("IsCurrent", "1 = wersja używana teraz"),
                   ], (1, 0), rodzaj="historia", unikalne=[("SimilarityMethodKey", "VersionLabel")],
                   warunki=[po_kolei("ValidFrom", "ValidTo"), zamkniety("IsCurrent", "ValidTo")],
                   unikalne_gdy=[("IsCurrent = 1", ("SimilarityMethodKey",))],
                   wartosci=[(1, "1.0", "2026-11-01", None, 1), (2, "1.0", "2026-11-01", None, 1),
                             (3, "1.0", "2026-11-01", None, 1)]),
            tabela("SimilarityPair", 2000000000, "Para podobnych ogłoszeń – dwa klucze obce do tej samej tabeli.", [
                fk("JobPosting", "Pierwsze ogłoszenie (wcześniejsze)", nazwa="FirstJobPostingKey"),
                fk("JobPosting", "Drugie ogłoszenie", nazwa="SecondJobPostingKey"),
                fk("SimilarityType", "Rodzaj powtórki"),
                fk("SimilarityMethodVersion", "Metoda w konkretnej wersji"),
                kol("SimilarityScore", "NUMBER(4,3)", "Podobieństwo od 0 do 1"),
                kol("DetectedAt", "TIMESTAMP", "Kiedy wykryto"),
            ], (0, 1), unikalne=[("FirstJobPostingKey", "SecondJobPostingKey", "SimilarityMethodVersionKey")],
                warunki=["FirstJobPostingKey < SecondJobPostingKey", "SimilarityScore BETWEEN 0 AND 1"]),
            tabela("FamilyMember", 100000000, "Ogłoszenie w rodzinie – przypisanie w czasie; w danej chwili ogłoszenie jest "
                   "najwyżej w jednej rodzinie.", [
                       fk("PostingFamily", "Rodzina"),
                       fk("JobPosting", "Ogłoszenie"),
                       kol("AddedAt", "TIMESTAMP", "Kiedy dołączono do rodziny"),
                       kol("RemovedAt", "TIMESTAMP", "Kiedy przeniesiono do innej rodziny (puste = nadal)", pusta=True),
                       flaga("IsCurrent", "1 = członkostwo aktualne"),
                   ], (2, 1), rodzaj="przypisanie",
                   warunki=[po_kolei("AddedAt", "RemovedAt"), zamkniety("IsCurrent", "RemovedAt")],
                   unikalne_gdy=[("IsCurrent = 1", ("JobPostingKey",))]),
            tabela("PostingFamily", 30000000, "Rodzina ogłoszeń – to samo stanowisko jednej firmy w czasie.", [
                fk("Employer", "Firma"),
                kol("FamilyLabel", "VARCHAR2(200)", "Opis stanowiska, np. „Księgowa, Kraków”"),
                kol("FirstSeenDate", "DATE", "Pierwsza publikacja"),
                kol("LastSeenDate", "DATE", "Ostatnia publikacja"),
            ], (3, 1), warunki=["LastSeenDate >= FirstSeenDate"]),
            tabela("FamilyLifecycle", 1000000000, "Historia rodziny policzona na dany dzień.", [
                fk("PostingFamily", "Rodzina"),
                kol("CalculatedOn", "DATE", "Dzień obliczenia"),
                kol("PublicationCount", "NUMBER(4)", "Ile razy publikowano"),
                kol("VisibleDays", "NUMBER(5)", "Ile dni łącznie było widoczne"),
                kol("GapCount", "NUMBER(4)", "Ile razy znikało i wracało"),
                kol("RefreshCount", "NUMBER(5)", "Ile razy odświeżano"),
                kol("PlatformCount", "NUMBER(3)", "Na ilu platformach"),
                kol("SeniorityVariantCount", "NUMBER(2)", "Ile różnych poziomów stanowiska"),
            ], (3, 2), rodzaj="migawka", unikalne=[("PostingFamilyKey", "CalculatedOn")],
                warunki=["PublicationCount >= 0 AND VisibleDays >= 0 AND GapCount >= 0 AND RefreshCount >= 0 "
                         "AND PlatformCount >= 0 AND SeniorityVariantCount >= 0"]),
        ],
        zewnetrzne={"JobPosting": (1, 1), "Employer": (3, 0)},
    ),
    # ───────────── D. UŻYTKOWNIK NAKŁADKI I JEGO APLIKACJE ─────────────
    organizm(
        13, "D", "Użytkownik nakładki: konto, logowanie i zgody",
        "Osoba, która korzysta z naszej nakładki na portalach z ofertami pracy: jej konto (imię, nazwisko, e-mail), "
        "logowania i zgody.",
        "Użytkownik nakładki to w szerszym kontekście osoba szukająca pracy. Instaluje naszą nakładkę (dodatek do "
        "przeglądarki), zakłada konto i loguje się. Odtąd przy każdym ogłoszeniu na pracuj.pl, OLX czy justjoin.it "
        "widzi kartę firmy z Trust Score, a gdy wyśle CV, zaznacza to w nakładce – po kilkunastu dniach pytamy ją "
        "e-mailem, czy firma odpowiedziała. W tej samej tabeli kont są też pracownicy Ghost-Job Scanner (moderatorzy, "
        "administratorzy) i przedstawiciele firm – rozróżnia ich rola (organizm 9).",
        [
            ("Konto ma imię, nazwisko i adres e-mail – adres jest loginem i adresem, na który wysyłamy przypomnienia, "
             "więc nie może się powtórzyć. Hasło zapisujemy tylko jako skrót.", ["AppUser"]),
            ("Każde logowanie (także nieudane) to nowy wiersz z czasem początku i końca – widać, kiedy ktoś korzystał "
             "z nakładki albo z panelu.", ["UserSession"]),
            ("Zgoda dotyczy konkretnej rzeczy (przypomnienia e-mailem, cechy urządzenia, regulamin) i konkretnej wersji "
             "tekstu; można ją wycofać – każda decyzja to nowy wiersz.",
             ["ConsentType", "ConsentTextVersion", "Consent"]),
        ],
        "Czy konta użytkowników nakładki i konta personelu mają być w jednej tabeli (tak jest teraz – rozróżnia je "
        "rola), czy w dwóch osobnych?",
        [(3, "zbiory application_log, consents")],
        [
            tabela("AppUser", 20000000, "Konto osoby, która loguje się do nakładki albo do panelu: użytkownik "
                   "szukający pracy, pracownik Ghost-Job Scanner albo przedstawiciel firmy.", [
                       kol("FirstName", "VARCHAR2(60)", "Imię"),
                       kol("LastName", "VARCHAR2(80)", "Nazwisko"),
                       kol("Email", "VARCHAR2(200)", "Adres e-mail – login i adres, na który wysyłamy przypomnienia",
                           unikalna=True),
                       kol("PhoneNumber", "VARCHAR2(20)", "Telefon (podaje, kto chce)", pusta=True),
                       kol("PasswordHash", "VARCHAR2(100)", "Skrót hasła (np. bcrypt) – nigdy samo hasło; puste przy "
                           "logowaniu kontem Google", pusta=True),
                       kol("CreatedAt", "TIMESTAMP", "Kiedy założono konto"),
                       flaga("IsActive", "1 = konto aktywne, 0 = wyłączone"),
                       kol("DeactivatedAt", "TIMESTAMP", "Kiedy wyłączono (puste = aktywne)", pusta=True),
                   ], (1, 0), warunki=[po_kolei("CreatedAt", "DeactivatedAt"), zamkniety("IsActive", "DeactivatedAt"),
                                       "REGEXP_LIKE(Email, '^[^@ ]+@[^@ ]+[.][^@ ]+$')"]),
            tabela("UserSession", 100000000, "Sesja logowania do nakładki albo panelu – także nieudana próba (flaga 0).", [
                fk("AppUser", "Kto się logował"),
                kol("StartedAt", "TIMESTAMP", "Początek"),
                kol("EndedAt", "TIMESTAMP", "Koniec (puste = trwa)", pusta=True),
                flaga("IsSuccessful", "1 = zalogowano, 0 = nieudana próba"),
                kol("ClientHash", "VARCHAR2(64)", "Skrót przeglądarki i adresu IP – samego adresu nie zapisujemy"),
            ], (2, 0), rodzaj="zdarzenia", warunki=[po_kolei("StartedAt", "EndedAt")]),
            tabela("Consent", 300000000, "Decyzja użytkownika o zgodzie – udzielenie albo wycofanie to nowy wiersz.", [
                fk("AppUser", "Użytkownik"),
                fk("ConsentTextVersion", "Treść zgody, którą widział"),
                flaga("IsGranted", "1 = zgoda udzielona, 0 = wycofana"),
                kol("DecidedAt", "TIMESTAMP", "Kiedy"),
            ], (0, 1), rodzaj="historia"),
            tabela("ConsentTextVersion", 200, "Wersja treści zgody, którą użytkownik zobaczył; aktualna jest jedna na "
                   "rodzaj zgody.", [
                       fk("ConsentType", "Na co jest zgoda"),
                       kol("VersionLabel", "VARCHAR2(10)", "Oznaczenie wersji, np. 1.2"),
                       kol("ConsentText", "CLOB", "Pełna treść zgody"),
                       kol("ValidFrom", "DATE", "Od kiedy pokazywana"),
                       kol("ValidTo", "DATE", "Do kiedy (puste = nadal)", pusta=True),
                       flaga("IsCurrent", "1 = wersja pokazywana teraz"),
                   ], (0, 2), rodzaj="historia", unikalne=[("ConsentTypeKey", "VersionLabel")],
                   warunki=[po_kolei("ValidFrom", "ValidTo"), zamkniety("IsCurrent", "ValidTo")],
                   unikalne_gdy=[("IsCurrent = 1", ("ConsentTypeKey",))]),
            slownik("ConsentType", 20, "Na co użytkownik się zgadza.",
                    ["Przypomnienia o wyniku rekrutacji (e-mail)", "Zbieranie cech urządzenia", "Regulamin nakładki"],
                    (0, 3), dlugosc=60, opis_nazwy="Nazwa zgody"),
        ],
    ),
    organizm(
        14, "D", "Aplikacje, przypomnienia i odpowiedzi firm",
        "Aplikacje użytkownika na ogłoszenia, przypomnienie e-mailem po 30 dniach i zgłoszenia, czy firma "
        "odpowiedziała.",
        "Aplikacja to w szerszym kontekście wysłane CV: użytkownik zaznacza w nakładce „wysłałem CV”, a platforma – gdy "
        "jest naszym partnerem – potwierdza to w swoim logu. Po 30 dniach bez wiadomości wysyłamy e-mail: „Czy firma "
        "odpowiedziała?”. Odpowiedź użytkownika (cisza, odmowa, rozmowa, zatrudnienie) to zgłoszenie wyniku – "
        "pojedyncza, niesprawdzona informacja; dowodem staje się dopiero wiele zgłoszeń po weryfikacji (organizm 7), "
        "a z nich liczymy Trust Score firmy (organizm 8).",
        [
            ("Aplikację zaznacza użytkownik w nakładce albo potwierdza ją platforma – skąd wiemy o aplikacji, mówi "
             "słownik; data potwierdzenia przez platformę jest dowodem, że aplikacja naprawdę była.",
             ["Application", "ApplicationSource"]),
            ("Aplikacja przechodzi przez stany: wysłana, wyświetlona, odrzucona automatycznie, zaproszenie na rozmowę, "
             "oferta, zatrudnienie, wycofana – jeśli platforma je zna. Aktualny stan oznacza flaga w historii.",
             ["ApplicationStatus", "ApplicationStatusChange"]),
            ("Przypomnienie planujemy na 30 dni po aplikacji (liczba dni jest w ustawieniach), wysyłamy sami – "
             "e-mailem albo powiadomieniem w nakładce – i zapisujemy, czy użytkownik odpowiedział.",
             ["Reminder", "ReminderChannel", "ReminderStatus"]),
            ("Wynik bywa różny: cisza, automatyczna odmowa, odmowa po rozmowie, wycofana oferta, zatrudnienie, "
             "nieaktualne ogłoszenie; ważny jest też etap, na którym rekrutacja się skończyła, i to, czy zgłoszenie "
             "przyszło samo, czy jako odpowiedź na przypomnienie.",
             ["RecruitmentReport", "ReportOutcome", "RecruitmentStage", "ReportChannel"]),
        ],
        [
            "Czy użytkownik może zmienić swoje zgłoszenie (np. najpierw „cisza”, potem „zatrudnienie”) i czy to ma być "
            "nowy wiersz, czy poprawka starego?",
            "Po ilu dniach wysyłać pierwsze przypomnienie – 30 dni (tak jest teraz), czy krócej?",
        ],
        [(3, "zbiory application_log, reports, reminders_sent")],
        [
            slownik("ApplicationSource", 9, "Skąd wiemy o aplikacji.",
                    ["Zaznaczona przez użytkownika w nakładce", "Potwierdzona przez platformę",
                     "Dopisana ręcznie przez użytkownika"], (0, 0), dlugosc=60, opis_nazwy="Nazwa źródła"),
            tabela("Application", 1000000000, "Aplikacja użytkownika na ogłoszenie – wysłane CV.", [
                fk("AppUser", "Kto aplikował"),
                fk("JobPosting", "Na które ogłoszenie"),
                fk("ApplicationSource", "Skąd wiemy o aplikacji"),
                kol("AppliedAt", "TIMESTAMP", "Kiedy wysłał CV"),
                kol("PlatformConfirmedAt", "TIMESTAMP", "Kiedy platforma potwierdziła aplikację (puste = "
                    "niepotwierdzona)", pusta=True),
                fk("DataDelivery", "Dostawa, w której przyszło potwierdzenie od platformy", pusta=True),
            ], (1, 1), unikalne=[("AppUserKey", "JobPostingKey")],
                warunki=[po_kolei("AppliedAt", "PlatformConfirmedAt")]),
            tabela("ApplicationStatusChange", 5000000000, "Zmiana stanu aplikacji w systemie rekrutacyjnym firmy – "
                   "historia; aktualny stan jest jeden.", [
                       fk("Application", "Aplikacja"),
                       fk("ApplicationStatus", "Nowy stan"),
                       kol("ChangedAt", "TIMESTAMP", "Kiedy"),
                       flaga("IsCurrent", "1 = stan aktualny"),
                   ], (2, 1), rodzaj="historia", unikalne_gdy=[("IsCurrent = 1", ("ApplicationKey",))]),
            slownik("ApplicationStatus", 20, "Stan aplikacji w systemie rekrutacyjnym firmy.",
                    ["Wysłana", "Wyświetlona przez firmę", "Odrzucona automatycznie", "Zaproszenie na rozmowę",
                     "Oferta pracy", "Zatrudnienie", "Wycofana przez kandydata"], (3, 1), opis_nazwy="Nazwa stanu"),
            tabela("Reminder", 1000000000, "Przypomnienie, które wysyłamy użytkownikowi: „Czy firma odpowiedziała?”.", [
                fk("Application", "Aplikacja, o którą pytamy"),
                kol("ReminderNumber", "NUMBER(1)", "Które to przypomnienie (1, 2…)"),
                fk("ReminderChannel", "Jak wysłano"),
                fk("ReminderStatus", "Co się stało z przypomnieniem"),
                kol("PlannedAt", "TIMESTAMP", "Kiedy wysłać: dzień aplikacji + liczba dni z ustawień (teraz 30), "
                    "godzina 10:00"),
                kol("SentAt", "TIMESTAMP", "Kiedy wysłano (puste = jeszcze czeka)", pusta=True),
                kol("AnsweredAt", "TIMESTAMP", "Kiedy użytkownik odpowiedział (puste = jeszcze nie)", pusta=True),
            ], (1, 2), unikalne=[("ApplicationKey", "ReminderNumber")],
                warunki=["ReminderNumber >= 1", po_kolei("PlannedAt", "SentAt"), po_kolei("SentAt", "AnsweredAt"),
                         "AnsweredAt IS NULL OR SentAt IS NOT NULL"]),
            slownik("ReminderChannel", 9, "Jak wysyłamy przypomnienie.", ["E-mail", "Powiadomienie w nakładce"], (0, 2),
                    opis_nazwy="Nazwa kanału"),
            slownik("ReminderStatus", 20, "Los przypomnienia.",
                    ["Zaplanowane", "Wysłane", "Otwarte", "Użytkownik odpowiedział", "Bez odpowiedzi"], (2, 2),
                    opis_nazwy="Nazwa stanu przypomnienia"),
            tabela("RecruitmentReport", 500000000, "Zgłoszenie wyniku rekrutacji: co stało się po aplikacji – tylko "
                   "dopisujemy, nie poprawiamy.", [
                       fk("Application", "Której aplikacji dotyczy (kto i na jakie ogłoszenie)"),
                       fk("ReportOutcome", "Wynik"),
                       fk("RecruitmentStage", "Na którym etapie się skończyło"),
                       fk("ReportChannel", "Jak zgłoszono"),
                       fk("Reminder", "Przypomnienie, po którym przyszło zgłoszenie", pusta=True),
                       kol("ReportedAt", "TIMESTAMP", "Kiedy zgłoszono"),
                       kol("DaysSinceApplication", "NUMBER(4)", "Ile dni minęło od aplikacji – liczone przy zapisie"),
                   ], (1, 3), rodzaj="zdarzenia", warunki=["DaysSinceApplication >= 0"]),
            slownik("ReportOutcome", 20, "Wynik rekrutacji według użytkownika.",
                    [("Brak odpowiedzi (cisza)", 0), ("Automatyczna odmowa", 1), ("Odmowa po rozmowie", 1),
                     ("Oferta wycofana", 1), ("Zatrudnienie", 1), ("Ogłoszenie było nieaktualne", 0)], (0, 3),
                    opis_nazwy="Nazwa wyniku",
                    kolumny=[flaga("IsEmployerResponse", "1 = firma odpowiedziała (liczy się do odsetka odpowiedzi)")]),
            slownik("RecruitmentStage", 20, "Etap rekrutacji.",
                    [("Po wysłaniu CV", 1), ("Po zadaniu lub teście", 2), ("Po pierwszej rozmowie", 3),
                     ("Po kolejnej rozmowie", 4), ("Po otrzymaniu oferty", 5)], (2, 3), opis_nazwy="Nazwa etapu",
                    kolumny=[kol("StageRank", "NUMBER(2)", "Kolejność etapów")]),
            slownik("ReportChannel", 9, "Jak przyszło zgłoszenie.", ["Formularz w nakładce",
                                                                     "Odpowiedź na przypomnienie"],
                    (3, 3), opis_nazwy="Nazwa kanału"),
        ],
        zewnetrzne={"JobPosting": (1, 0), "DataDelivery": (2, 0)},
    ),
    organizm(
        15, "D", "Weryfikacja zgłoszenia",
        "Niezależne sprawdzenia każdego zgłoszenia i ocena, czy liczy się do Trust Score.",
        "Weryfikacja to w szerszym kontekście zestaw niezależnych sprawdzeń, z których każde daje swój wynik, a na "
        "końcu jedna ocena: czy zgłoszenie liczy się do Trust Score. Dzięki temu konkurencja nie obniży oceny firmy "
        "fałszywymi skargami.",
        [
            ("Sprawdzenia są różnego rodzaju: człowiek czy bot (Cloudflare), dowód aplikacji, odcisk urządzenia, udział "
             "w fali zgłoszeń. Nowy rodzaj sprawdzenia to nowy wiersz, a nie nowa tabela.", ["CheckType", "ReportCheck"]),
            ("Sprawdzenie wychodzi pozytywnie albo negatywnie, może się nie udać (usługa nie działa) albo być "
             "przedwczesne.", ["CheckResult"]),
            ("Z jednego urządzenia przychodzą zgłoszenia z wielu kont; samo urządzenie zapisujemy tylko jako skrót "
             "i krótko.", ["DeviceFingerprint", "ReportDevice"]),
            ("Ocena kończy się różnie: przyjęte, do moderacji, odrzucone; zgłoszenie można ocenić ponownie – każda ocena "
             "to nowy wiersz, aktualna jest jedna, a ocenę wydaje program albo moderator.",
             ["ReportVerdict", "VerdictDecision"]),
            ("Reguły oceny mają wersje wybierane z listy – z jednej wersji korzystamy teraz.", ["VerdictRuleSet"]),
        ],
        "Czy wyniki wszystkich sprawdzeń trzymać w jednej tabeli ReportCheck – tak jest teraz – czy każde sprawdzenie w "
        "osobnej tabeli z własnymi kolumnami?",
        [(3, "zbiory bot_checks, device_fingerprints, report_verdicts, widok validated_reports")],
        [
            slownik("CheckType", 20, "Rodzaj sprawdzenia.",
                    ["Człowiek czy bot (Cloudflare)", "Dowód aplikacji", "Odcisk urządzenia", "Fala zgłoszeń"], (0, 0),
                    opis_nazwy="Nazwa sprawdzenia"),
            slownik("VerdictDecision", 9, "Decyzja o zgłoszeniu.", ["Przyjęte", "Do moderacji", "Odrzucone"], (2, 0),
                    dlugosc=20, opis_nazwy="Nazwa decyzji"),
            tabela("ReportCheck", 3000000000, "Wynik jednego sprawdzenia jednego zgłoszenia.", [
                fk("RecruitmentReport", "Zgłoszenie"),
                fk("CheckType", "Rodzaj sprawdzenia"),
                fk("CheckResult", "Wynik"),
                kol("CheckedAt", "TIMESTAMP", "Kiedy sprawdzono"),
                kol("CheckDetails", "VARCHAR2(400)", "Szczegóły, np. „aplikacja 34 dni temu”", pusta=True),
            ], (0, 1), rodzaj="zdarzenia"),
            tabela("ReportVerdict", 1000000000, "Ocena zgłoszenia – każda ponowna ocena to nowy wiersz, aktualna jest jedna.", [
                fk("RecruitmentReport", "Zgłoszenie"),
                fk("VerdictDecision", "Decyzja"),
                fk("VerdictRuleSet", "Według której wersji reguł"),
                kol("ReportWeight", "NUMBER(3,2)", "Waga od 0 do 1"),
                kol("DecidedAt", "TIMESTAMP", "Kiedy oceniono"),
                flaga("IsCurrent", "1 = ocena aktualna"),
                fk("AppUser", "Kto ocenił (puste = program)", pusta=True),
            ], (2, 1), rodzaj="historia", warunki=["ReportWeight BETWEEN 0 AND 1"],
                unikalne_gdy=[("IsCurrent = 1", ("RecruitmentReportKey",))]),
            tabela("VerdictRuleSet", 200, "Wersja reguł oceny zgłoszeń – wybierana z listy; aktualna jest jedna.", [
                kol("VersionLabel", "VARCHAR2(20)", "Wersja, np. 1.0", unikalna=True),
                kol("RuleDescription", "VARCHAR2(300)", "Co mówią reguły"),
                kol("ValidFrom", "DATE", "Od kiedy obowiązują"),
                kol("ValidTo", "DATE", "Do kiedy (puste = nadal)", pusta=True),
                flaga("IsCurrent", "1 = reguły używane teraz"),
            ], (3, 1), rodzaj="historia", warunki=[po_kolei("ValidFrom", "ValidTo"), zamkniety("IsCurrent", "ValidTo")],
                unikalne_gdy=[("IsCurrent = 1", ())],
                wartosci=[("1.0", "Cztery sprawdzenia; przyjęte, gdy wszystkie są pozytywne", "2026-11-01", None, 1)]),
            slownik("CheckResult", 9, "Wynik sprawdzenia.", ["Pozytywny", "Negatywny", "Nie dało się sprawdzić",
                                                            "Za wcześnie"], (0, 2), dlugosc=30, opis_nazwy="Nazwa wyniku"),
            tabela("ReportDevice", 500000000, "Urządzenie, z którego wysłano zgłoszenie – tabela łącząca.", [
                fk("RecruitmentReport", "Zgłoszenie", unikalna=True),
                fk("DeviceFingerprint", "Urządzenie"),
            ], (1, 2), rodzaj="łącząca"),
            tabela("DeviceFingerprint", 100000000, "Urządzenie zapisane tylko jako skrót cech.", [
                kol("FingerprintHash", "VARCHAR2(64)", "Skrót cech urządzenia (bez samych cech)", unikalna=True),
                kol("FirstSeenAt", "TIMESTAMP", "Kiedy pierwszy raz"),
                kol("ExpiresAt", "DATE", "Kiedy usunąć – dane osobowe trzymamy krótko"),
            ], (1, 3)),
        ],
        zewnetrzne={"RecruitmentReport": (1, 1), "AppUser": (2, 2)},
    ),
    organizm(
        16, "D", "Wykrywanie nadużyć",
        "Wzorce wielu podejrzanych zgłoszeń naraz – podejrzenie, które potwierdza albo odrzuca człowiek.",
        "Nadużycie to w szerszym kontekście nie jedno zgłoszenie, tylko wzorzec wielu zgłoszeń: atak konkurencji, firma "
        "chwaląca samą siebie, jedna osoba z wieloma kontami. Alert to podejrzenie, które musi potwierdzić albo "
        "odrzucić człowiek.",
        [
            ("Wzorce są różne: fala negatywnych zgłoszeń na jedną firmę, fala pozytywnych zgłoszeń od samej firmy, jedno "
             "urządzenie z wieloma kontami, zgłoszenia od kont, których aplikacji platforma nie potwierdziła.",
             ["AlertType"]),
            ("Alert przechodzi przez stany: nowy, w moderacji, potwierdzone nadużycie, fałszywy alarm. Każda zmiana stanu "
             "to wpis w historii z autorem – aktualny stan jest jeden.", ["AlertStatus", "AlertStatusChange"]),
            ("Jeden alert obejmuje wiele zgłoszeń, a jedno zgłoszenie może trafić do kilku alertów – relacja wiele do "
             "wielu.", ["AlertReport"]),
        ],
        "Czy alert dotyczy zawsze jednej firmy (EmployerKey – tak jest teraz), czy może dotyczyć np. całej platformy?",
        [(3, "zbiór abuse_alerts")],
        [
            slownik("AlertType", 20, "Rodzaj podejrzanego wzorca.",
                    ["Fala negatywnych zgłoszeń", "Fala pozytywnych zgłoszeń od samej firmy",
                     "Jedno urządzenie, wiele kont", "Zgłoszenia bez potwierdzonej aplikacji"], (0, 0), dlugosc=50,
                    opis_nazwy="Nazwa wzorca"),
            slownik("AlertStatus", 20, "Stan alertu.", ["Nowy", "W moderacji", "Potwierdzone nadużycie", "Fałszywy alarm"],
                    (3, 1), dlugosc=30, opis_nazwy="Nazwa stanu"),
            tabela("AbuseAlert", 1000000, "Alert o podejrzanej fali zgłoszeń dotyczącej jednej firmy.", [
                fk("Employer", "Firma"),
                fk("AlertType", "Rodzaj wzorca"),
                kol("WindowStart", "TIMESTAMP", "Początek okresu fali"),
                kol("WindowEnd", "TIMESTAMP", "Koniec okresu fali"),
                kol("DetectedAt", "TIMESTAMP", "Kiedy wykryto"),
                kol("ReportCount", "NUMBER(6)", "Ile zgłoszeń w fali"),
            ], (1, 1), warunki=["WindowEnd >= WindowStart"]),
            tabela("AlertStatusChange", 5000000, "Zmiana stanu alertu – historia z autorem; aktualny stan jest jeden.", [
                fk("AbuseAlert", "Alert"),
                fk("AlertStatus", "Nowy stan"),
                kol("ChangedAt", "TIMESTAMP", "Kiedy"),
                kol("ChangeComment", "VARCHAR2(300)", "Uzasadnienie", pusta=True),
                fk("AppUser", "Kto zmienił (puste = program)", pusta=True),
                flaga("IsCurrent", "1 = stan aktualny"),
            ], (2, 1), rodzaj="historia", unikalne_gdy=[("IsCurrent = 1", ("AbuseAlertKey",))]),
            tabela("AlertReport", 50000000, "Zgłoszenie objęte alertem – tabela łącząca.", [
                fk("AbuseAlert", "Alert"),
                fk("RecruitmentReport", "Zgłoszenie"),
            ], (1, 2), rodzaj="łącząca", unikalne=[("AbuseAlertKey", "RecruitmentReportKey")]),
        ],
        zewnetrzne={"Employer": (1, 0), "RecruitmentReport": (0, 2), "AppUser": (2, 2)},
    ),
    # ───────────── E. OCENA FIRMY ─────────────
    organizm(
        17, "E", "Sygnały o firmie",
        "Liczby opisujące zachowanie firmy, policzone na dany dzień – wejście do Trust Score.",
        "Sygnał to w szerszym kontekście jedna zmierzona liczba o firmie, np. „38% ogłoszeń to powtórki” albo „2 "
        "zatrudnienia na 100 aplikacji”. Sygnały liczymy z wielu organizmów naraz i zapisujemy jako stan na dany dzień – "
        "tak widać, jak firma zmienia się w czasie.",
        [
            ("Sygnałów jest wiele rodzajów, mają różne jednostki (%, dni, liczba), a dla jednych więcej znaczy lepiej, "
             "dla innych gorzej. Jednostkę wybieramy z listy, a nie wpisujemy.", ["SignalType", "MeasureUnit"]),
            ("Nowy rodzaj sygnału nie może wymagać zmiany tabel – dlatego wartości są w wierszach, a nie w osobnych "
             "kolumnach.", ["SignalValue"]),
            ("Sygnał z 2 zgłoszeń jest mniej wiarygodny niż z 200 – zapisujemy, na ilu danych się opiera. Przy każdej "
             "wartości są też punkty od 0 do 100, policzone wzorem z rodzaju sygnału – z nich składa się Trust Score.",
             ["SignalValue"]),
            ("Sygnały liczymy wiele razy; każdy stan to nowy wiersz z datą.", ["SignalSnapshot"]),
            ("Sygnały dzielą się na grupy: powtórki ogłoszeń, odpowiedzi firmy, przejrzystość ogłoszeń, dane z rejestrów.",
             ["SignalGroup"]),
        ],
        "Czy zapis sygnałów w wierszach (SignalType + SignalValue) jest dobry, czy lepsza będzie osobna kolumna dla "
        "każdego sygnału?",
        [(4, "zbiór employer_signals")],
        [
            slownik("SignalGroup", 20, "Grupa sygnałów.",
                    ["Powtórki ogłoszeń", "Odpowiedzi firmy na aplikacje", "Przejrzystość ogłoszeń", "Dane z rejestrów"],
                    (2, 0), opis_nazwy="Nazwa grupy"),
            tabela("SignalSnapshot", 1000000000, "Stan sygnałów jednej firmy na dany dzień.", [
                fk("Employer", "Firma"),
                kol("SnapshotDate", "DATE", "Na jaki dzień"),
            ], (0, 1), rodzaj="migawka", unikalne=[("EmployerKey", "SnapshotDate")]),
            tabela("SignalValue", 10000000000, "Wartość jednego sygnału w jednym stanie.", [
                fk("SignalSnapshot", "Stan na dany dzień"),
                fk("SignalType", "Rodzaj sygnału"),
                kol("SignalNumericValue", "NUMBER(12,4)", "Wartość"),
                kol("BasedOnCount", "NUMBER(7)", "Na ilu danych opiera się wartość", pusta=True),
                kol("PointsValue", "NUMBER(5,2)", "Punkty od 0 do 100 – wartość przeliczona wzorem z SignalType"),
            ], (1, 1), unikalne=[("SignalSnapshotKey", "SignalTypeKey")], warunki=["PointsValue BETWEEN 0 AND 100"]),
            tabela("SignalType", 200, "Rodzaj sygnału z jednostką i kierunkiem.", [
                kol("SignalTypeName", "VARCHAR2(80)", "Nazwa sygnału", unikalna=True),
                fk("SignalGroup", "Grupa"),
                fk("MeasureUnit", "Jednostka"),
                flaga("HigherIsBetter", "1 = im więcej, tym lepiej dla firmy"),
                kol("SignalDescription", "VARCHAR2(300)", "Jak liczymy wartość", pusta=True),
                kol("PointsFormula", "VARCHAR2(120)", "Jak zamieniamy wartość na punkty od 0 do 100"),
            ], (2, 1), rodzaj="słownik",
                wartosci=[("Odsetek ogłoszeń będących powtórkami", 1, 1, 0,
                           "Ogłoszenia z ostatnich 12 miesięcy, które wróciły po przerwie (to samo stanowisko wystawione "
                           "znowu po wygaśnięciu poprzedniego ogłoszenia), przez wszystkie ogłoszenia firmy z tego "
                           "okresu, razy 100", "100 − 2 × wartość"),
                          ("Średnia liczba publikacji jednego stanowiska", 1, 3, 0,
                           "Ogłoszenia firmy z ostatnich 12 miesięcy (ze wszystkich platform) przez liczbę różnych "
                           "stanowisk, czyli rodzin ogłoszeń; ogłoszenie bez rodziny to osobne stanowisko",
                           "100 − 25 × (wartość − 1)"),
                          ("Zatrudnienia na 100 aplikacji", 2, 4, 1,
                           "Suma wag przyjętych zgłoszeń „zatrudnienie” (waga z oceny zgłoszenia, od 0 do 1) przez "
                           "liczbę aplikacji użytkowników nakładki, razy 100",
                           "25 × wartość"),
                          ("Zgłoszenia ciszy na 100 aplikacji", 2, 4, 0,
                           "Suma wag przyjętych zgłoszeń „brak odpowiedzi” (waga z oceny zgłoszenia, od 0 do 1) przez "
                           "liczbę aplikacji użytkowników nakładki, razy 100",
                           "100 − wartość"),
                          ("Odsetek ogłoszeń z widełkami", 3, 1, 1,
                           "Ogłoszenia z kwotą od–do przez wszystkie ogłoszenia firmy z ostatnich 12 miesięcy, razy 100",
                           "wartość"),
                          ("Wiek firmy w rejestrze", 4, 2, 1, "Dni od wpisu do rejestru do dnia liczenia",
                           "wartość / 3650 × 100")]),
            slownik("MeasureUnit", 20, "Jednostka sygnału – wybierana z listy, a nie wpisywana.",
                    [("procent", "%"), ("dzień", "dni"), ("liczba", None), ("liczba na 100 aplikacji", "/100"),
                     ("godzina", "h")], (2, 2),
                    opis_nazwy="Nazwa jednostki",
                    kolumny=[kol("MeasureUnitSymbol", "VARCHAR2(10)", "Skrót pokazywany przy wartości, np. %",
                                 pusta=True)]),
        ],
        zewnetrzne={"Employer": (0, 0)},
    ),
    organizm(
        18, "E", "Trust Score i publikacja",
        "Wynik firmy policzony konkretną metodą, z pewnością i powodami – oraz to, co wolno pokazać kandydatowi.",
        "Trust Score to w szerszym kontekście ocena wystawiona według konkretnej metody, w konkretnym dniu i na "
        "konkretnych danych – a nie stała cecha firmy. Dlatego każdy wynik ma metodę, pewność i powody, a to, co widzi "
        "kandydat, jest zapisane osobno od wyniku roboczego.",
        [
            ("Wynik liczymy różnymi metodami: na start wagami ustalonymi przez zespół, później wytrenowanym modelem; "
             "metody mają wersje, a używana teraz jest jedna.", ["ScoringMethod", "ScoringMethodType"]),
            ("Każda metoda daje inną wagę każdemu sygnałowi – relacja wiele do wielu z wartością.", ["ScoringWeight"]),
            ("Wynik ma pewność i 2–3 główne powody, które widzi kandydat i firma.", ["TrustScore", "ScoreReason"]),
            ("Nie każdy wynik wolno pokazać: przy małej pewności pokazujemy „za mało danych”, ostrzeżenie czeka na decyzję "
             "moderatora, a po odwołaniu wynik można wycofać. Dla firmy widoczna jest jedna aktualna publikacja.",
             ["PublishedScore", "PublicationStatus"]),
        ],
        "Czy wynik publiczny (PublishedScore) może się różnić od ostatniego wyniku roboczego (np. gdy jest wstrzymany), "
        "czy zawsze ma pokazywać ostatni?",
        [(4, "zbiory trust_score_history, published_trust_scores, model_registry")],
        [
            slownik("ScoringMethodType", 9, "Rodzaj metody liczenia wyniku.",
                    ["Wagi ustalone przez zespół", "Wytrenowany model"], (0, 0), opis_nazwy="Nazwa rodzaju metody"),
            tabela("ScoringMethod", 200, "Metoda liczenia wyniku w konkretnej wersji; używana teraz jest jedna.", [
                fk("ScoringMethodType", "Rodzaj metody"),
                kol("MethodVersion", "VARCHAR2(20)", "Wersja"),
                kol("ValidFrom", "DATE", "Od kiedy używana"),
                kol("ValidTo", "DATE", "Do kiedy (puste = obecna)", pusta=True),
                flaga("IsCurrent", "1 = metoda używana teraz"),
            ], (1, 0), rodzaj="historia", unikalne=[("ScoringMethodTypeKey", "MethodVersion")],
                warunki=[po_kolei("ValidFrom", "ValidTo"), zamkniety("IsCurrent", "ValidTo")],
                unikalne_gdy=[("IsCurrent = 1", ())],
                wartosci=[(1, "1.0", "2026-11-01", None, 1)]),
            tabela("ScoringWeight", 50000, "Waga sygnału w danej metodzie – tabela łącząca z wartością.", [
                fk("ScoringMethod", "Metoda"),
                fk("SignalType", "Sygnał"),
                kol("WeightValue", "NUMBER(5,3)", "Waga"),
            ], (2, 0), rodzaj="łącząca", unikalne=[("ScoringMethodKey", "SignalTypeKey")]),
            tabela("TrustScore", 2000000000, "Wynik roboczy – każde przeliczenie to nowy wiersz.", [
                fk("SignalSnapshot", "Na jakich danych liczono"),
                fk("ScoringMethod", "Jaką metodą"),
                kol("ScoreValue", "NUMBER(3)", "Wynik od 0 do 100 – suma: punkty sygnału × waga"),
                kol("ScoreConfidence", "NUMBER(3,2)", "Pewność od 0 do 1 – z liczby aplikacji, ogłoszeń i sygnałów"),
                kol("ApplicationCountUsed", "NUMBER(8)", "Z ilu aplikacji użytkowników liczono"),
                kol("PostingCountUsed", "NUMBER(7)", "Z ilu ogłoszeń liczono"),
                kol("SignalCountUsed", "NUMBER(2)", "Ile sygnałów miało wartość"),
                kol("CalculatedAt", "TIMESTAMP", "Kiedy policzono"),
            ], (1, 1), rodzaj="historia", warunki=["ScoreValue BETWEEN 0 AND 100", "ScoreConfidence BETWEEN 0 AND 1",
                                                    "ApplicationCountUsed >= 0 AND PostingCountUsed >= 0",
                                                    "SignalCountUsed BETWEEN 0 AND 99"]),
            tabela("ScoreReason", 6000000000, "Powód wyniku pokazywany kandydatowi i firmie.", [
                fk("TrustScore", "Wynik"),
                fk("SignalType", "Którego sygnału dotyczy"),
                kol("ReasonRank", "NUMBER(1)", "Kolejność ważności"),
                kol("ReasonText", "VARCHAR2(300)", "Tekst, np. „to samo ogłoszenie 7 razy w 9 miesięcy”"),
            ], (2, 1), unikalne=[("TrustScoreKey", "ReasonRank")]),
            tabela("PublishedScore", 100000000, "Wynik pokazany publicznie – osobno od wyniku roboczego; dla firmy aktualna "
                   "jest jedna publikacja.", [
                       fk("Employer", "Której firmy dotyczy"),
                       fk("TrustScore", "Który wynik pokazujemy"),
                       fk("PublicationStatus", "Stan publikacji"),
                       kol("PublishedFrom", "TIMESTAMP", "Od kiedy"),
                       kol("PublishedTo", "TIMESTAMP", "Do kiedy (puste = widoczny teraz)", pusta=True),
                       flaga("IsCurrent", "1 = publikacja aktualna"),
                   ], (1, 2), rodzaj="historia",
                   warunki=[po_kolei("PublishedFrom", "PublishedTo"), zamkniety("IsCurrent", "PublishedTo")],
                   unikalne_gdy=[("IsCurrent = 1", ("EmployerKey",))]),
            slownik("PublicationStatus", 20, "Stan publikacji wyniku.",
                    ["Opublikowany", "Za mało danych", "Wstrzymany do decyzji moderatora", "Wycofany po odwołaniu"],
                    (2, 2), opis_nazwy="Nazwa stanu publikacji"),
        ],
        zewnetrzne={"SignalSnapshot": (0, 1), "SignalType": (3, 0), "Employer": (0, 2)},
    ),
    # ───────────── F. ZAPLECZE SYSTEMU ─────────────
    organizm(
        19, "F", "Role i przedstawiciele firm",
        "Co wolno każdemu kontu: role w czasie (użytkownik nakładki, moderator, administrator…) i firmy, które "
        "reprezentują przedstawiciele.",
        "Rola to w szerszym kontekście uprawnienie: to samo konto (organizm 6) może należeć do osoby szukającej pracy, "
        "do moderatora albo do przedstawiciela firmy – o tym, co wolno mu zrobić, decydują role. Przy decyzjach "
        "(powiązania kont, alerty, oceny zgłoszeń) zapisujemy, kto je podjął, a przy firmie – kto może ją reprezentować, "
        "np. przy odwołaniu od oceny.",
        [
            ("Rola jest wybierana z listy, a nie wpisywana – nowa rola (np. „audytor”) to nowy wiersz, a literówka nie "
             "stworzy drugiej roli.", ["Role"]),
            ("Jedna osoba ma kilka ról naraz, a role zmieniają się w czasie – przypisanie ma datę od, datę do i flagę "
             "„aktualne”.", ["UserRole"]),
            ("Przedstawiciel może reprezentować kilka firm, a firma ma kilku przedstawicieli; gdy współpraca się kończy, "
             "nic nie usuwamy – zamykamy przypisanie datą i flagą.", ["EmployerRepresentative"]),
        ],
        "Czy rola „użytkownik nakładki” ma być nadawana automatycznie przy zakładaniu konta (tak jest teraz), czy "
        "dopiero po potwierdzeniu adresu e-mail?",
        [(5, "panel firmy, moderacja i wnioski"), (6, "zbiór staff_accounts")],
        [
            slownik("Role", 20, "Rola użytkownika – decyduje, co wolno mu robić w systemie.",
                    [("Administrator", "Zarządza kontami i ustawieniami systemu"),
                     ("Moderator", "Rozstrzyga zgłoszenia, alerty i powiązania kont"),
                     ("Analityk danych", "Przegląda dane i wyniki, bez prawa zmian"),
                     ("Inspektor ochrony danych", "Obsługuje wnioski RODO"),
                     ("Przedstawiciel firmy", "Osoba z firmy, która może się odwołać od oceny"),
                     ("Użytkownik nakładki", "Ogląda karty firm, zaznacza aplikacje i odpowiada na przypomnienia")],
                    (0, 0), opis_nazwy="Nazwa roli",
                    kolumny=[kol("RoleDescription", "VARCHAR2(200)", "Co wolno tej roli")]),
            tabela("UserRole", 20000000, "Rola użytkownika – przypisanie w czasie; jedna osoba ma kilka ról.", [
                fk("AppUser", "Użytkownik"),
                fk("Role", "Rola"),
                kol("ValidFrom", "DATE", "Od kiedy"),
                kol("ValidTo", "DATE", "Do kiedy (puste = nadal)", pusta=True),
                flaga("IsCurrent", "1 = rola aktualna"),
            ], (0, 1), rodzaj="przypisanie",
                warunki=[po_kolei("ValidFrom", "ValidTo"), zamkniety("IsCurrent", "ValidTo")],
                unikalne_gdy=[("IsCurrent = 1", ("AppUserKey", "RoleKey"))]),
            tabela("EmployerRepresentative", 2000000, "Przedstawiciel firmy – przypisanie w czasie użytkownika do firmy.", [
                fk("AppUser", "Użytkownik"),
                fk("Employer", "Firma, którą reprezentuje"),
                kol("ValidFrom", "DATE", "Od kiedy"),
                kol("ValidTo", "DATE", "Do kiedy (puste = nadal)", pusta=True),
                flaga("IsCurrent", "1 = reprezentuje teraz"),
                kol("VerifiedAt", "TIMESTAMP", "Kiedy potwierdziliśmy, że ta osoba reprezentuje firmę", pusta=True),
            ], (2, 1), rodzaj="przypisanie",
                warunki=[po_kolei("ValidFrom", "ValidTo"), zamkniety("IsCurrent", "ValidTo")],
                unikalne_gdy=[("IsCurrent = 1", ("AppUserKey", "EmployerKey"))]),
        ],
        zewnetrzne={"AppUser": (1, 0), "Employer": (2, 0)},
    ),
    # ───────────── F. OBSŁUGA I ZAPLECZE SYSTEMU (cd.) ─────────────
    organizm(
        20, "F", "Moderacja i odwołania firm",
        "Sprawy, które rozstrzyga człowiek: odwołania firm od wyniku, alerty o nadużyciach i wstrzymane publikacje.",
        "Sprawa moderacji to w szerszym kontekście wszystko, czego program nie może rozstrzygnąć sam: firma odwołuje się "
        "od wyniku, program wykrył podejrzaną falę zgłoszeń, zgłoszenie dostało ocenę „Do moderacji” albo spadek wyniku "
        "czeka na decyzję człowieka. Każda taka sprawa ma teczkę z faktami, moderatora i decyzję z uzasadnieniem.",
        [
            ("Firma odwołuje się z różnych powodów (błąd w danych, stanowisko już obsadzone, „to nie nasze ogłoszenie”) – "
             "powód wybiera z listy, a dowody dołącza jako pliki.", ["AppealReason", "Appeal", "AppealAttachment"]),
            ("Sprawa dotyczy dokładnie jednej rzeczy: odwołania, alertu, zgłoszenia albo wstrzymanej publikacji – każda "
             "ma swój klucz obcy, a wypełniony jest zawsze tylko jeden (łuk).", ["ModerationCase"]),
            ("Teczka sprawy powstaje od nowa, gdy przybywa faktów; aktualna jest jedna.", ["CaseFile"]),
            ("Sprawę prowadzi moderator, a sprawa może przejść do innego – przypisanie w czasie.", ["CaseAssignment"]),
            ("Decyzja ma rodzaj z listy, uzasadnienie i autora; po ponownym rozpatrzeniu nowa decyzja zastępuje starą.",
             ["ModeratorDecision", "DecisionType"]),
        ],
        [
            "Czy sprawa ma mieć łuk czterech kluczy obcych (tak jest teraz – baza pilnuje, że obiekt istnieje), czy "
            "jedną kolumnę „rodzaj sprawy” i numer obiektu bez klucza obcego?",
            "Czy kolejkę moderatora (sprawy bez decyzji) zapisać jako widok (VIEW), czy wystarczy zapytanie w programie?",
        ],
        [(5, "zbiory appeals, moderator_decisions, case_files i widok moderation_queue")],
        [
            slownik("AppealReason", 20, "Powód odwołania wybierany przez firmę.",
                    ["Błąd w danych", "Stanowisko już obsadzone", "To nie nasze ogłoszenie", "Inny powód"], (0, 0),
                    opis_nazwy="Nazwa powodu"),
            tabela("Appeal", 100000, "Odwołanie firmy od opublikowanego wyniku.", [
                fk("PublishedScore", "Publikacja wyniku, od której firma się odwołuje"),
                fk("EmployerRepresentative", "Kto się odwołuje – przedstawiciel firmy"),
                fk("AppealReason", "Powód odwołania"),
                kol("AppealText", "VARCHAR2(2000)", "Treść odwołania"),
                kol("SubmittedAt", "TIMESTAMP", "Kiedy złożono"),
            ], (1, 1)),
            tabela("AppealAttachment", 300000, "Plik dołączony do odwołania – w bazie tylko opis i skrót, plik leży "
                   "poza bazą.", [
                       fk("Appeal", "Odwołanie"),
                       kol("FileName", "VARCHAR2(200)", "Nazwa pliku, np. lista_magazynow.pdf"),
                       kol("FileSizeKB", "NUMBER(6)", "Rozmiar w KB"),
                       kol("FileHash", "VARCHAR2(64)", "Skrót SHA-256 pliku – dowód, że plik się nie zmienił"),
                       kol("StoragePath", "VARCHAR2(300)", "Gdzie leży plik"),
                       kol("UploadedAt", "TIMESTAMP", "Kiedy dołączono"),
                   ], (0, 1), warunki=["FileSizeKB > 0"]),
            tabela("ModerationCase", 1000000, "Sprawa w kolejce moderatora. Dotyczy dokładnie jednej rzeczy – "
                   "wypełniony jest jeden z czterech kluczy obcych (łuk).", [
                       fk("Appeal", "Odwołanie firmy", pusta=True, unikalna=True),
                       fk("AbuseAlert", "Alert o fali zgłoszeń", pusta=True, unikalna=True),
                       fk("RecruitmentReport", "Zgłoszenie z oceną „Do moderacji”", pusta=True, unikalna=True),
                       fk("PublishedScore", "Publikacja wstrzymana do decyzji moderatora", pusta=True, unikalna=True),
                       kol("OpenedAt", "TIMESTAMP", "Kiedy sprawa trafiła do kolejki"),
                       kol("DueDate", "DATE", "Termin rozpatrzenia"),
                   ], (2, 2),
                   warunki=["NVL2(AppealKey, 1, 0) + NVL2(AbuseAlertKey, 1, 0) + NVL2(RecruitmentReportKey, 1, 0) "
                            "+ NVL2(PublishedScoreKey, 1, 0) = 1",
                            "DueDate >= TRUNC(OpenedAt)"]),
            tabela("CaseFile", 2000000, "Teczka sprawy: oś czasu i liczby, które moderator ma przed oczami. Nowa "
                   "teczka zastępuje starszą.", [
                       fk("ModerationCase", "Sprawa"),
                       kol("PreparedAt", "TIMESTAMP", "Kiedy przygotowano"),
                       kol("CaseSummary", "VARCHAR2(4000)", "Fakty: publikacje, podobne ogłoszenia, zgłoszenia"),
                       flaga("IsCurrent", "1 = teczka aktualna"),
                   ], (1, 3), rodzaj="historia", unikalne_gdy=[("IsCurrent = 1", ("ModerationCaseKey",))]),
            tabela("CaseAssignment", 2000000, "Który moderator prowadzi sprawę – przypisanie w czasie.", [
                fk("ModerationCase", "Sprawa"),
                fk("AppUser", "Moderator"),
                kol("AssignedAt", "TIMESTAMP", "Od kiedy prowadzi"),
                kol("UnassignedAt", "TIMESTAMP", "Do kiedy (puste = nadal)", pusta=True),
                flaga("IsCurrent", "1 = prowadzi teraz"),
            ], (2, 3), rodzaj="przypisanie",
                warunki=[po_kolei("AssignedAt", "UnassignedAt"), zamkniety("IsCurrent", "UnassignedAt")],
                unikalne_gdy=[("IsCurrent = 1", ("ModerationCaseKey",))]),
            tabela("ModeratorDecision", 2000000, "Decyzja moderatora z uzasadnieniem. Po ponownym rozpatrzeniu nowa "
                   "decyzja zastępuje starą.", [
                       fk("ModerationCase", "Sprawa"),
                       fk("DecisionType", "Rodzaj decyzji"),
                       fk("AppUser", "Moderator, który zdecydował"),
                       kol("Justification", "VARCHAR2(2000)", "Uzasadnienie – widzi je też firma"),
                       kol("DecidedAt", "TIMESTAMP", "Kiedy zdecydowano"),
                       flaga("IsCurrent", "1 = decyzja obowiązująca"),
                   ], (3, 3), rodzaj="historia", unikalne_gdy=[("IsCurrent = 1", ("ModerationCaseKey",))]),
            slownik("DecisionType", 20, "Rodzaj decyzji moderatora – ten sam dla każdej sprawy.",
                    ["Uznano za zasadne", "Uznano częściowo", "Uznano za bezzasadne"], (4, 3),
                    opis_nazwy="Nazwa rodzaju decyzji"),
        ],
        zewnetrzne={"EmployerRepresentative": (1, 0), "PublishedScore": (2, 0), "AbuseAlert": (3, 1),
                    "RecruitmentReport": (3, 2), "AppUser": (2, 4)},
    ),
    organizm(
        21, "F", "Wnioski RODO",
        "Wnioski użytkowników o dostęp do danych albo ich usunięcie: zakres, terminy, stan i to, co zrobiliśmy.",
        "Wniosek RODO to w szerszym kontekście prawo osoby do kontroli nad swoimi danymi: może zapytać, co o niej wiemy, "
        "poprawić je, kazać je usunąć albo sprzeciwić się ich użyciu. Mamy na odpowiedź miesiąc (z możliwością "
        "przedłużenia) i musimy umieć pokazać, że wniosek wykonaliśmy – bez przechowywania samych usuniętych danych.",
        [
            ("Wnioski są różnych rodzajów – każdy odpowiada innemu artykułowi RODO.", ["PrivacyRequestType"]),
            ("Wniosek obejmuje jedną albo kilka kategorii danych (aplikacje, zgody, przypomnienia…) – zakres to tabela "
             "łącząca wniosek z kategoriami.", ["PrivacyRequestScope", "DataCategory"]),
            ("Wniosek przechodzi przez stany, a terminy liczymy od dnia wpływu.",
             ["PrivacyRequest", "PrivacyRequestStatusChange", "PrivacyRequestStatus"]),
            ("Każde działanie (kopia danych, usunięcie, anonimizacja) zapisujemy osobno – ze zleceniem dla programu, "
             "który jest właścicielem danych.", ["PrivacyAction", "PrivacyActionType"]),
        ],
        [
            "Czy usunięcie konta robimy przez anonimizację (wiersz zostaje, znikają imię, nazwisko i e-mail), żeby "
            "nie psuć statystyk firm?",
        ],
        [(5, "zbiór privacy_requests i program Realizator wniosków RODO")],
        [
            slownik("PrivacyRequestType", 20, "Rodzaj wniosku – jedno prawo z RODO.",
                    ["Dostęp do danych (art. 15)", "Sprostowanie danych (art. 16)", "Usunięcie danych (art. 17)",
                     "Ograniczenie przetwarzania (art. 18)", "Przeniesienie danych (art. 20)", "Sprzeciw (art. 21)"],
                    (0, 0), dlugosc=50, opis_nazwy="Nazwa rodzaju wniosku"),
            tabela("PrivacyRequest", 1000000, "Wniosek RODO jednej osoby – złożony w nakładce albo e-mailem.", [
                fk("PrivacyRequestType", "Rodzaj wniosku"),
                fk("AppUser", "Kto składa wniosek"),
                kol("ReceivedAt", "TIMESTAMP", "Kiedy wniosek wpłynął"),
                kol("DueDate", "DATE", "Termin odpowiedzi – miesiąc od wpływu"),
                kol("ExtendedDueDate", "DATE", "Termin przedłużony (najwyżej o dwa miesiące)", pusta=True),
            ], (1, 1), warunki=["DueDate >= TRUNC(ReceivedAt)",
                                "ExtendedDueDate IS NULL OR ExtendedDueDate > DueDate"]),
            tabela("PrivacyRequestStatusChange", 5000000, "Stan wniosku – każda zmiana to nowy wiersz, aktualny jest "
                   "jeden.", [
                       fk("PrivacyRequest", "Wniosek"),
                       fk("PrivacyRequestStatus", "Stan"),
                       fk("AppUser", "Kto zmienił stan (puste = program)", pusta=True),
                       kol("ChangedAt", "TIMESTAMP", "Kiedy"),
                       flaga("IsCurrent", "1 = stan aktualny"),
                   ], (2, 1), rodzaj="historia", unikalne_gdy=[("IsCurrent = 1", ("PrivacyRequestKey",))]),
            slownik("PrivacyRequestStatus", 20, "Stan wniosku.", ["Przyjęty", "W realizacji", "Zrealizowany",
                                                                   "Odrzucony"], (3, 1), dlugosc=30,
                    opis_nazwy="Nazwa stanu"),
            slownik("DataCategory", 50, "Kategoria danych o użytkowniku – na liście są tylko te, które naprawdę mamy.",
                    ["Dane konta (imię, nazwisko, e-mail, telefon)", "Aplikacje", "Zgody", "Przypomnienia",
                     "Zgłoszenia wyniku rekrutacji", "Skrót cech urządzenia", "Historia logowań"], (0, 2), dlugosc=60,
                    opis_nazwy="Nazwa kategorii"),
            tabela("PrivacyRequestScope", 5000000, "Zakres wniosku – których kategorii danych dotyczy; tabela łącząca.", [
                fk("PrivacyRequest", "Wniosek"),
                fk("DataCategory", "Kategoria danych"),
            ], (1, 2), rodzaj="łącząca", unikalne=[("PrivacyRequestKey", "DataCategoryKey")]),
            tabela("PrivacyAction", 20000000, "Co zrobiliśmy w ramach wniosku – jeden wiersz na działanie.", [
                fk("PrivacyRequestScope", "Której kategorii z zakresu wniosku dotyczy"),
                fk("PrivacyActionType", "Co zrobiono"),
                fk("TaskQueueItem", "Zlecenie dla programu, który jest właścicielem danych", pusta=True),
                kol("AffectedRowCount", "NUMBER(9)", "Ilu wierszy dotyczyło"),
                kol("DoneAt", "TIMESTAMP", "Kiedy zrobiono"),
            ], (1, 3), rodzaj="zdarzenia", warunki=["AffectedRowCount >= 0"]),
            slownik("PrivacyActionType", 20, "Rodzaj działania przy wniosku RODO.",
                    ["Wydano kopię danych", "Usunięto dane", "Zanonimizowano dane", "Poprawiono dane",
                     "Wstrzymano przetwarzanie"], (0, 3), opis_nazwy="Nazwa działania"),
        ],
        zewnetrzne={"AppUser": (1, 0), "TaskQueueItem": (2, 3)},
    ),
    organizm(
        22, "E", "Karta firmy, odznaka przy ofercie i raporty publiczne",
        "Co widzi użytkownik nakładki: karta firmy i karta ogłoszenia (tabele zbiorcze), odznaka zaufania z liczbą "
        "wyświetleń i raporty z liczbami zbiorczymi.",
        "Publikacja to w szerszym kontekście wszystko, co z naszych danych wychodzi na zewnątrz: odznaka przy ofercie "
        "pracy, którą widzi kandydat, i raporty dla mediów, inspekcji pracy i badaczy. Odznaka pokazuje poziom zaufania "
        "do firmy, a raport – wyłącznie liczby zbiorcze, z których nie da się rozpoznać jednej osoby ani jednej firmy.",
        [
            ("Nakładka nie przechodzi po kilkunastu tabelach: czyta jeden wiersz karty firmy i jeden wiersz karty "
             "ogłoszenia. Karty to tabele zbiorcze – program przelicza je co noc z tabel szczegółowych.",
             ["EmployerScoreCard", "PostingCard"]),
            ("Odznaka ma kilka poziomów, a każdy odpowiada przedziałowi wyniku; osobny poziom to „za mało danych”.",
             ["BadgeLevel"]),
            ("Wyświetlenia liczymy na dzień i ofertę – bez danych osób, które oglądały.", ["BadgeViewDaily"]),
            ("Raport bywa miesięczny, branżowy albo regionalny – branża i województwo są wtedy kluczami obcymi.",
             ["PublicReportType", "PublicReport"]),
            ("Opublikowany raport można poprawić – poprawka to nowa wersja, a stara zostaje.", ["PublicReportVersion"]),
            ("Liczby w raporcie są przypisane do sygnałów z tego organizmu i zawsze pochodzą z co najmniej 5 firm.",
             ["ReportFigure"]),
        ],
        [
            "Czy pakiety dowodowe dla instytucji (np. o jednej firmie dla inspekcji pracy) to osobny rodzaj raportu, "
            "skoro zasada „co najmniej 5 firm” ich nie dotyczy?",
        ],
        [(5, "zbiory badge_view_stats i public_reports")],
        [
            tabela("EmployerScoreCard", 5000000, "Karta firmy – jeden wiersz na firmę ze wszystkim, co nakładka pokazuje "
                   "użytkownikowi. Tabela zbiorcza: program przelicza ją co noc z tabel szczegółowych.", [
                       fk("Employer", "Firma", unikalna=True),
                       kol("DisplayName", "VARCHAR2(250)", "Nazwa pokazywana w nakładce (z rejestru)"),
                       kol("NIP", "VARCHAR2(10)", "NIP firmy (z EmployerIdentifier)", pusta=True),
                       fk("EmployerStatus", "Status firmy w rejestrze, np. w likwidacji", nazwa="RegistryStatusKey"),
                       fk("PublishedScore", "Aktualna publikacja wyniku (puste = jeszcze nie liczono)", pusta=True),
                       kol("TrustScoreValue", "NUMBER(3)", "Trust Score pokazywany użytkownikom (puste = za mało danych)",
                           pusta=True),
                       kol("ScoreConfidence", "NUMBER(3,2)", "Pewność wyniku od 0 do 1", pusta=True),
                       fk("BadgeLevel", "Odznaka pokazywana przy ofertach firmy"),
                       kol("PlatformCount", "NUMBER(3)", "Na ilu platformach firma ma konta"),
                       kol("ActivePostingCount", "NUMBER(6)", "Aktywne ogłoszenia teraz"),
                       kol("PostingCount12M", "NUMBER(7)", "Ogłoszenia z ostatnich 12 miesięcy"),
                       kol("RepostPercent", "NUMBER(5,2)", "Odsetek ogłoszeń będących powtórkami"),
                       kol("SalaryRangePercent", "NUMBER(5,2)", "Odsetek ogłoszeń z widełkami"),
                       kol("TrackedApplicationCount", "NUMBER(8)", "Aplikacje użytkowników nakładki do tej firmy"),
                       kol("ResponseCount", "NUMBER(8)", "Ile z nich dostało odpowiedź firmy"),
                       kol("ResponseRatePercent", "NUMBER(5,2)", "Odsetek aplikacji z odpowiedzią (puste = brak "
                           "aplikacji)", pusta=True),
                       kol("MedianDaysToResponse", "NUMBER(4)", "Mediana dni od aplikacji do odpowiedzi", pusta=True),
                       kol("SilenceCount", "NUMBER(8)", "Zgłoszenia „brak odpowiedzi (cisza)”"),
                       kol("RejectionCount", "NUMBER(8)", "Zgłoszenia odmowy (automatycznej i po rozmowie)"),
                       kol("HireCount", "NUMBER(8)", "Zgłoszenia „zatrudnienie”"),
                       kol("LastReportAt", "TIMESTAMP", "Ostatnie przyjęte zgłoszenie", pusta=True),
                       kol("CardUpdatedAt", "TIMESTAMP", "Kiedy przeliczono kartę"),
                   ], (4, 0), rodzaj="zbiorcza",
                   warunki=["TrustScoreValue BETWEEN 0 AND 100", "ScoreConfidence BETWEEN 0 AND 1",
                            "RepostPercent BETWEEN 0 AND 100 AND SalaryRangePercent BETWEEN 0 AND 100",
                            "ResponseRatePercent BETWEEN 0 AND 100", "ResponseCount <= TrackedApplicationCount",
                            "PlatformCount >= 0 AND ActivePostingCount >= 0 AND PostingCount12M >= 0",
                            "SilenceCount >= 0 AND RejectionCount >= 0 AND HireCount >= 0"]),
            tabela("PostingCard", 100000000, "Karta ogłoszenia – jeden wiersz na ogłoszenie z tym, co nakładka pokazuje "
                   "przy ofercie. Tabela zbiorcza: program przelicza ją co noc.", [
                       fk("JobPosting", "Ogłoszenie", unikalna=True),
                       fk("Employer", "Firma, do której należy ogłoszenie (przez konto)", pusta=True),
                       fk("SourcePlatform", "Platforma, na której jest ogłoszenie"),
                       fk("PostingFamily", "Rodzina ogłoszeń – to samo stanowisko", pusta=True),
                       kol("PublicationCount", "NUMBER(4)", "Ile razy publikowano to stanowisko"),
                       kol("FirstPublishedDate", "DATE", "Pierwsza publikacja stanowiska"),
                       kol("DaysVisible", "NUMBER(5)", "Ile dni łącznie stanowisko było widoczne"),
                       flaga("HasSalaryRange", "1 = ogłoszenie podaje widełki"),
                       kol("TrackedApplicationCount", "NUMBER(7)", "Aplikacje użytkowników nakładki na to ogłoszenie"),
                       kol("ResponseCount", "NUMBER(7)", "Ile z nich dostało odpowiedź firmy"),
                       kol("SilenceCount", "NUMBER(7)", "Ile zgłosiło brak odpowiedzi"),
                       fk("BadgeLevel", "Odznaka pokazywana przy ogłoszeniu"),
                       kol("CardUpdatedAt", "TIMESTAMP", "Kiedy przeliczono kartę"),
                   ], (4, 1), rodzaj="zbiorcza",
                   warunki=["PublicationCount >= 1", "DaysVisible >= 0", "ResponseCount <= TrackedApplicationCount",
                            "SilenceCount <= TrackedApplicationCount"]),
            slownik("BadgeLevel", 9, "Poziom odznaki zaufania – przedział wyniku, który mu odpowiada.",
                    [("Wysokie zaufanie", 70, 100), ("Średnie zaufanie", 40, 69), ("Niskie zaufanie", 0, 39),
                     ("Za mało danych", None, None)], (2, 0), opis_nazwy="Nazwa poziomu",
                    kolumny=[kol("MinScore", "NUMBER(3)", "Najniższy wynik dla tego poziomu", pusta=True),
                             kol("MaxScore", "NUMBER(3)", "Najwyższy wynik dla tego poziomu", pusta=True)],
                    warunki=["MinScore <= MaxScore",
                             "(MinScore IS NULL AND MaxScore IS NULL) OR (MinScore IS NOT NULL AND MaxScore IS NOT NULL)"]),
            tabela("BadgeViewDaily", 10000000000, "Ile razy jednego dnia pokazano odznakę przy jednej ofercie – bez "
                   "danych osób.", [
                       fk("JobPosting", "Oferta, przy której była odznaka"),
                       fk("BadgeLevel", "Jaki poziom odznaki pokazano"),
                       kol("ViewDate", "DATE", "Dzień"),
                       kol("ViewCount", "NUMBER(9)", "Ile razy pokazano odznakę"),
                       kol("DetailsClickCount", "NUMBER(9)", "Ile razy ktoś kliknął, żeby zobaczyć powody"),
                   ], (1, 0), rodzaj="migawka", unikalne=[("JobPostingKey", "ViewDate", "BadgeLevelKey")],
                   warunki=["ViewCount >= 0 AND DetailsClickCount >= 0", "DetailsClickCount <= ViewCount"]),
            slownik("PublicReportType", 20, "Rodzaj raportu publicznego.",
                    ["Raport miesięczny rynku pracy", "Raport branżowy (PKD)", "Raport regionalny (województwo)"],
                    (0, 2), opis_nazwy="Nazwa rodzaju raportu"),
            tabela("PublicReport", 10000, "Raport publiczny: rodzaj, okres i – gdy trzeba – branża albo województwo.", [
                fk("PublicReportType", "Rodzaj raportu"),
                kol("ReportTitle", "VARCHAR2(200)", "Tytuł"),
                kol("PeriodFrom", "DATE", "Początek okresu"),
                kol("PeriodTo", "DATE", "Koniec okresu"),
                fk("PKDCode", "Branża – w raporcie branżowym", pusta=True),
                fk("Region", "Województwo – w raporcie regionalnym", pusta=True),
            ], (1, 2), warunki=["PeriodTo >= PeriodFrom"]),
            tabela("PublicReportVersion", 30000, "Wersja raportu – poprawka po publikacji to nowa wersja, aktualna jest "
                   "jedna.", [
                       fk("PublicReport", "Raport"),
                       kol("VersionNumber", "NUMBER(2)", "Numer wersji (1, 2…)"),
                       kol("PublishedAt", "TIMESTAMP", "Kiedy opublikowano"),
                       kol("DocumentURL", "VARCHAR2(300)", "Adres pliku z raportem"),
                       fk("AppUser", "Kto zatwierdził publikację"),
                       flaga("IsCurrent", "1 = wersja aktualna"),
                   ], (1, 3), rodzaj="historia", unikalne=[("PublicReportKey", "VersionNumber")],
                   warunki=["VersionNumber >= 1"], unikalne_gdy=[("IsCurrent = 1", ("PublicReportKey",))]),
            tabela("ReportFigure", 1000000, "Liczba zbiorcza w raporcie – jeden sygnał w jednej wersji raportu.", [
                fk("PublicReportVersion", "Wersja raportu"),
                fk("SignalType", "Jaki sygnał, np. odsetek powtórek"),
                kol("FigureValue", "NUMBER(12,4)", "Wartość zbiorcza, np. średnia dla branży"),
                kol("EmployerCount", "NUMBER(7)", "Z ilu firm policzono"),
            ], (1, 4), unikalne=[("PublicReportVersionKey", "SignalTypeKey")], warunki=["EmployerCount >= 5"]),
        ],
        zewnetrzne={"JobPosting": (0, 0), "PKDCode": (0, 1), "Region": (2, 1), "AppUser": (2, 3),
                    "SignalType": (2, 4), "Employer": (3, 0), "EmployerStatus": (3, 1), "SourcePlatform": (3, 2),
                    "PostingFamily": (3, 3)},
    ),
    organizm(
        23, "F", "Programy, parametry i kolejka zleceń",
        "Zaplecze: nasze programy, ich ustawienia z historią, harmonogram, każde uruchomienie, zlecenia i alarmy.",
        "Program to w szerszym kontekście pracownik systemu – ma swoje konto w bazie, ustawienia, godziny pracy i "
        "zadania od innych programów. Zapisujemy, kiedy pracował i z jakim skutkiem, a zlecenia między programami czekają "
        "w kolejce, żeby awaria jednego programu nie gubiła pracy poprzedniego.",
        [
            ("Programów jest 37 (z mapy warstw); każdy ma własne konto w bazie.", ["SystemProgram"]),
            ("Ustawienia (progi, terminy, limity) zmieniają się w czasie – każda zmiana to nowa wartość z autorem.",
             ["SystemParameter", "ParameterValue"]),
            ("Program działa według harmonogramu albo jest uruchamiany ręcznie; każde uruchomienie kończy się różnie.",
             ["JobSchedule", "JobRun", "JobRunStatus"]),
            ("Zlecenia między programami mają rodzaj, nadawcę, wykonawcę i stan.",
             ["TaskQueueItem", "TaskType", "TaskStatus"]),
            ("Alarm techniczny ma rodzaj z listy; zamknąć go może tylko człowiek.", ["SystemAlert", "SystemAlertType"]),
        ],
        [
            "Czy zlecenie w kolejce może wskazywać „numer wiersza” bez klucza obcego (tak jest teraz – tabelę wyznacza "
            "rodzaj zlecenia), czy potrzebne są osobne kolejki dla każdego rodzaju?",
        ],
        [(6, "zbiory system_parameters, job_runs, task_queue i system_alerts")],
        [
            tabela("SystemProgram", 99, "Program systemu – „pracownik” z mapy warstw, z własnym kontem w bazie.", [
                kol("SystemProgramName", "VARCHAR2(60)", "Nazwa, np. Importer ogłoszeń", unikalna=True),
                kol("ProgramFile", "VARCHAR2(60)", "Plik albo usługa, np. import_job_posting.py"),
                kol("DatabaseAccount", "VARCHAR2(30)", "Konto programu w bazie – osobny użytkownik z własnymi "
                    "uprawnieniami", unikalna=True),
                kol("LayerNumber", "NUMBER(1)", "Warstwa na mapie (1–6)"),
                flaga("IsActive", "1 = program działa"),
            ], (1, 1), rodzaj="słownik", wartosci=_PROGRAMY,
                warunki=["LayerNumber BETWEEN 1 AND 6", "REGEXP_LIKE(DatabaseAccount, '^[A-Z][A-Z0-9_]*$')"]),
            tabela("SystemParameter", 500, "Ustawienie systemu: próg, termin albo limit. Wartość ma osobną tabelę z "
                   "historią.", [
                       kol("SystemParameterName", "VARCHAR2(80)", "Nazwa ustawienia", unikalna=True),
                       kol("ParameterDescription", "VARCHAR2(300)", "Do czego służy"),
                       fk("MeasureUnit", "Jednostka (słownik z organizmu 8)"),
                       fk("SystemProgram", "Program, który go używa (puste = kilka programów)", pusta=True),
                   ], (1, 0), rodzaj="słownik", wartosci=_PARAMETRY),
            tabela("ParameterValue", 10000, "Wartość ustawienia – każda zmiana to nowy wiersz z autorem, aktualna jest "
                   "jedna.", [
                       fk("SystemParameter", "Ustawienie"),
                       kol("NumericValue", "NUMBER(12,4)", "Wartość"),
                       kol("ValidFrom", "TIMESTAMP", "Od kiedy obowiązuje"),
                       kol("ValidTo", "TIMESTAMP", "Do kiedy (puste = nadal)", pusta=True),
                       flaga("IsCurrent", "1 = wartość aktualna"),
                       fk("AppUser", "Kto ustawił (puste = wartość startowa)", pusta=True),
                   ], (2, 0), rodzaj="historia", wartosci=_WARTOSCI_PARAMETROW,
                   warunki=[po_kolei("ValidFrom", "ValidTo", ostro=True), zamkniety("IsCurrent", "ValidTo")],
                   unikalne_gdy=[("IsCurrent = 1", ("SystemParameterKey",))]),
            tabela("JobSchedule", 500, "Harmonogram programu: kiedy uruchamiać.", [
                fk("SystemProgram", "Program"),
                kol("CronExpression", "VARCHAR2(50)", "Kiedy – zapis cron, np. 0 10 * * * = codziennie o 10:00"),
                kol("ScheduleNote", "VARCHAR2(200)", "Opis po polsku", pusta=True),
                flaga("IsActive", "1 = harmonogram działa"),
            ], (0, 1)),
            slownik("JobRunStatus", 9, "Wynik uruchomienia programu.",
                    ["W toku", "Zakończone", "Zakończone z błędami", "Przerwane"], (0, 2), dlugosc=30,
                    opis_nazwy="Nazwa wyniku"),
            tabela("JobRun", 100000000, "Jedno uruchomienie programu: kiedy, według którego harmonogramu i z jakim "
                   "skutkiem.", [
                       fk("SystemProgram", "Program"),
                       fk("JobSchedule", "Według którego harmonogramu (puste = uruchomione ręcznie)", pusta=True),
                       fk("JobRunStatus", "Wynik"),
                       kol("StartedAt", "TIMESTAMP", "Początek"),
                       kol("FinishedAt", "TIMESTAMP", "Koniec (puste = trwa)", pusta=True),
                       kol("ProcessedCount", "NUMBER(9)", "Ile rekordów przetworzył", pusta=True),
                       kol("ErrorCount", "NUMBER(7)", "Ile było błędów", pusta=True),
                   ], (1, 2), rodzaj="zdarzenia",
                   warunki=[po_kolei("StartedAt", "FinishedAt"), "ProcessedCount >= 0 AND ErrorCount >= 0"]),
            slownik("TaskType", 50, "Rodzaj zlecenia między programami.",
                    ["Sprawdź firmę w rejestrach", "Porównaj ogłoszenie z poprzednimi", "Przelicz sygnały firmy",
                     "Wyślij przypomnienie użytkownikowi", "Zbierz dane osoby (RODO)", "Usuń dane osoby (RODO)",
                     "Przygotuj teczkę sprawy"], (3, 2), opis_nazwy="Nazwa rodzaju zlecenia"),
            slownik("TaskStatus", 9, "Stan zlecenia.", ["Czeka", "W toku", "Wykonane", "Błąd"], (2, 3), dlugosc=20,
                    opis_nazwy="Nazwa stanu"),
            tabela("TaskQueueItem", 10000000000, "Zlecenie od jednego programu dla drugiego – czeka w kolejce, aż "
                   "wykonawca je weźmie.", [
                       fk("TaskType", "Rodzaj zlecenia"),
                       fk("SystemProgram", "Program, który zlecił", nazwa="CreatedByProgramKey"),
                       fk("SystemProgram", "Program, który ma wykonać", nazwa="AssignedProgramKey"),
                       fk("TaskStatus", "Stan"),
                       kol("ReferenceKey", "NUMBER(12)", "Numer wiersza, którego dotyczy zlecenie – tabelę wyznacza "
                           "rodzaj zlecenia"),
                       kol("CreatedAt", "TIMESTAMP", "Kiedy zlecono"),
                       kol("TakenAt", "TIMESTAMP", "Kiedy wykonawca wziął zlecenie", pusta=True),
                       kol("FinishedAt", "TIMESTAMP", "Kiedy skończył", pusta=True),
                       kol("AttemptCount", "NUMBER(2)", "Ile było prób (ponowienia po błędzie)"),
                       fk("JobRun", "W którym uruchomieniu programu wykonano", pusta=True),
                   ], (2, 2), warunki=[po_kolei("CreatedAt", "TakenAt"), po_kolei("TakenAt", "FinishedAt"),
                                       "FinishedAt IS NULL OR TakenAt IS NOT NULL", "AttemptCount >= 0"]),
            slownik("SystemAlertType", 50, "Rodzaj alarmu technicznego.",
                    ["Program nie uruchomił się o czasie", "Za dużo błędów w uruchomieniu", "Kolejka zleceń rośnie",
                     "Budżet na AI prawie wyczerpany"], (3, 1), opis_nazwy="Nazwa rodzaju alarmu"),
            tabela("SystemAlert", 1000000, "Alarm techniczny dla administratora – zamknąć go może tylko człowiek.", [
                fk("SystemAlertType", "Rodzaj alarmu"),
                fk("SystemProgram", "Którego programu dotyczy", pusta=True),
                fk("JobRun", "Którego uruchomienia dotyczy", pusta=True),
                kol("RaisedAt", "TIMESTAMP", "Kiedy podniesiono"),
                kol("ResolvedAt", "TIMESTAMP", "Kiedy zamknięto (puste = otwarty)", pusta=True),
                fk("AppUser", "Kto zamknął", pusta=True),
                kol("AlertNote", "VARCHAR2(300)", "Opis", pusta=True),
            ], (2, 1), rodzaj="zdarzenia",
                warunki=[po_kolei("RaisedAt", "ResolvedAt"), "ResolvedAt IS NULL OR AppUserKey IS NOT NULL"]),
        ],
        zewnetrzne={"MeasureUnit": (0, 0), "AppUser": (3, 0)},
    ),
    organizm(
        24, "F", "Zapytania do AI: pamięć i koszty",
        "Każde zapytanie do modelu AI: którym modelem, jakim poleceniem, ile tokenów i ile kosztowało – z pamięcią odpowiedzi.",
        "Zapytanie do AI to w szerszym kontekście płatna usługa zewnętrzna: kilka programów (odczyt wymagań, wektory, "
        "teczki spraw) wysyła treść do modelu przez jednego pośrednika. Ta sama treść z tym samym poleceniem nie powinna "
        "kosztować drugi raz – odpowiedź bierzemy z pamięci. Ceny i polecenia się zmieniają, więc mają historię.",
        [
            ("Modele mają różnych dostawców, a cena modelu zmienia się w czasie.",
             ["AIProvider", "AIModel", "AIModelPrice"]),
            ("Polecenie dla modelu (prompt) ma wersje – po zmianie polecenia stare odpowiedzi z pamięci przestają "
             "pasować.", ["PromptVersion"]),
            ("Odpowiedź zapisujemy pod skrótem treści, modelem i wersją polecenia; ten sam zestaw = odpowiedź z pamięci, "
             "bez opłaty.", ["AIResponseCache"]),
            ("Każde zapytanie zapisujemy z tokenami i kosztem; budżet jest na miesiąc – dla całego systemu albo programu.",
             ["AIUsageLog", "AIBudget"]),
        ],
        [
            "Czy koszt zapytania zapisywać w wierszu (tak jest teraz – cena mogła się potem zmienić), czy liczyć z "
            "historii cen przy każdym zestawieniu?",
        ],
        [(6, "zbiory llm_cache i llm_usage_log, program Pośrednik zapytań do AI")],
        [
            slownik("AIProvider", 20, "Dostawca modeli AI.",
                    ["Dostawca A (usługa w chmurze)", "Dostawca B (usługa w chmurze)",
                     "Model uruchamiany na naszym serwerze"], (0, 0), dlugosc=60, opis_nazwy="Nazwa dostawcy"),
            tabela("AIModel", 200, "Model AI jednego dostawcy.", [
                fk("AIProvider", "Dostawca"),
                kol("AIModelName", "VARCHAR2(80)", "Nazwa modelu u dostawcy"),
                flaga("IsActive", "1 = model w użyciu"),
            ], (1, 0), unikalne=[("AIProviderKey", "AIModelName")]),
            tabela("AIModelPrice", 2000, "Cena modelu – zmienia się w czasie, aktualna jest jedna.", [
                fk("AIModel", "Model"),
                kol("InputPricePer1M", "NUMBER(8,4)", "Cena za milion tokenów wysłanych"),
                kol("OutputPricePer1M", "NUMBER(8,4)", "Cena za milion tokenów odpowiedzi"),
                fk("Currency", "Waluta (słownik z organizmu 4)"),
                kol("ValidFrom", "DATE", "Od kiedy"),
                kol("ValidTo", "DATE", "Do kiedy (puste = nadal)", pusta=True),
                flaga("IsCurrent", "1 = cena aktualna"),
            ], (2, 0), rodzaj="historia",
                warunki=["InputPricePer1M >= 0 AND OutputPricePer1M >= 0", po_kolei("ValidFrom", "ValidTo"),
                         zamkniety("IsCurrent", "ValidTo")],
                unikalne_gdy=[("IsCurrent = 1", ("AIModelKey",))]),
            tabela("PromptVersion", 1000, "Wersja polecenia, które program wysyła do modelu.", [
                fk("SystemProgram", "Program, który wysyła polecenie"),
                kol("PromptName", "VARCHAR2(80)", "Do czego służy, np. „Wymagania z treści ogłoszenia”"),
                kol("VersionLabel", "VARCHAR2(20)", "Wersja, np. 1.1"),
                kol("PromptText", "CLOB", "Pełna treść polecenia"),
                kol("ValidFrom", "DATE", "Od kiedy"),
                kol("ValidTo", "DATE", "Do kiedy (puste = nadal)", pusta=True),
                flaga("IsCurrent", "1 = wersja w użyciu"),
            ], (1, 2), rodzaj="historia", unikalne=[("SystemProgramKey", "PromptName", "VersionLabel")],
                warunki=[po_kolei("ValidFrom", "ValidTo"), zamkniety("IsCurrent", "ValidTo")],
                unikalne_gdy=[("IsCurrent = 1", ("SystemProgramKey", "PromptName"))]),
            tabela("AIResponseCache", 1000000000, "Pamięć odpowiedzi: ta sama treść, model i wersja polecenia = ta sama "
                   "odpowiedź bez opłaty.", [
                       fk("AIModel", "Model"),
                       fk("PromptVersion", "Wersja polecenia"),
                       kol("InputHash", "VARCHAR2(64)", "Skrót treści wysłanej do modelu"),
                       kol("ResponseText", "CLOB", "Odpowiedź modelu"),
                       kol("CreatedAt", "TIMESTAMP", "Kiedy zapisano"),
                       kol("HitCount", "NUMBER(9)", "Ile razy odpowiedź wzięto z pamięci"),
                   ], (1, 1), unikalne=[("AIModelKey", "PromptVersionKey", "InputHash")], warunki=["HitCount >= 0"]),
            tabela("AIUsageLog", 10000000000, "Jedno zapytanie do AI: tokeny i koszt. Odpowiedź z pamięci nic nie "
                   "kosztuje.", [
                       fk("AIModel", "Model"),
                       fk("PromptVersion", "Wersja polecenia (z niej wiadomo, który program pytał)"),
                       fk("AIResponseCache", "Odpowiedź w pamięci – wzięta z niej albo do niej zapisana", pusta=True),
                       kol("CalledAt", "TIMESTAMP", "Kiedy"),
                       kol("InputTokens", "NUMBER(9)", "Tokeny wysłane"),
                       kol("OutputTokens", "NUMBER(9)", "Tokeny odpowiedzi"),
                       flaga("WasCacheHit", "1 = odpowiedź z pamięci, bez opłaty"),
                       kol("CostAmount", "NUMBER(12,6)", "Koszt zapytania"),
                       fk("Currency", "Waluta kosztu"),
                   ], (2, 1), rodzaj="zdarzenia",
                   warunki=["InputTokens >= 0 AND OutputTokens >= 0 AND CostAmount >= 0",
                            "WasCacheHit = 0 OR (InputTokens = 0 AND OutputTokens = 0 AND CostAmount = 0)",
                            "WasCacheHit = 0 OR AIResponseCacheKey IS NOT NULL"]),
            tabela("AIBudget", 10000, "Budżet na zapytania do AI na miesiąc – dla całego systemu albo jednego programu.", [
                kol("BudgetMonth", "DATE", "Miesiąc – pierwszy dzień miesiąca"),
                fk("SystemProgram", "Program (puste = cały system)", pusta=True),
                kol("BudgetAmount", "NUMBER(10,2)", "Kwota"),
                fk("Currency", "Waluta"),
            ], (3, 2), unikalne=[("BudgetMonth", "SystemProgramKey")],
                warunki=["BudgetMonth = TRUNC(BudgetMonth, 'MM')", "BudgetAmount > 0"]),
        ],
        zewnetrzne={"Currency": (3, 0), "SystemProgram": (2, 2)},
    ),
    organizm(
        25, "F", "Dziennik audytu",
        "Kto (człowiek albo program), kiedy i na czym coś zrobił – dziennik, którego nikt nie poprawia.",
        "Dziennik audytu to w szerszym kontekście dowód: gdy firma zakwestionuje wynik, gdy osoba zapyta, kto oglądał jej "
        "dane, albo gdy coś zmieni się bez powodu – sprawdzamy, kto to zrobił i kiedy. RODO wymaga, żebyśmy umieli to "
        "wykazać. Wpisy tylko przybywają, a dziennik nie ma kluczy obcych do opisywanych obiektów, bo musi przetrwać ich "
        "usunięcie.",
        [
            ("Działania są różnych rodzajów: logowanie, odczyt danych osobowych, zmiana, usunięcie, eksport, zmiana "
             "uprawnień.", ["AuditActionType"]),
            ("Działa człowiek (w ramach sesji logowania) albo program – wypełniony jest dokładnie jeden z dwóch kluczy "
             "(łuk).", ["AuditEntry", "UserSession"]),
            ("Obiekt opisujemy rodzajem z listy i numerem wiersza – bez klucza obcego.", ["AuditedObjectType"]),
        ],
        [
            "Czy dziennik bez kluczy obcych do obiektów (tak jest teraz – zapis przetrwa usunięcie obiektu) jest "
            "dobrym wyjątkiem od zasady „relacje przez klucze”?",
        ],
        [(6, "zbiór audit_log i program Zapisywacz dziennika audytu")],
        [
            slownik("AuditActionType", 50, "Rodzaj działania zapisanego w dzienniku.",
                    ["Logowanie", "Odczyt danych osobowych", "Zmiana danych", "Usunięcie lub anonimizacja",
                     "Eksport danych", "Zmiana uprawnień"], (2, 0), opis_nazwy="Nazwa rodzaju działania"),
            slownik("AuditedObjectType", 50, "Rodzaj obiektu, którego dotyczy wpis, i tabela, w której leży.",
                    [("Publikacja wyniku firmy", "ORG08_PublishedScore"), ("Ocena zgłoszenia", "ORG07_ReportVerdict"),
                     ("Decyzja moderatora", "ORG09_ModeratorDecision"), ("Wniosek RODO", "ORG09_PrivacyRequest"),
                     ("Wartość parametru", "ORG10_ParameterValue"), ("Konto użytkownika", "ORG06_AppUser")],
                    (1, 2), opis_nazwy="Nazwa rodzaju obiektu",
                    kolumny=[kol("ObjectTableName", "VARCHAR2(128)", "Tabela, w której leży obiekt")]),
            tabela("AuditEntry", 100000000000, "Wpis w dzienniku audytu – tylko dopisujemy, nikt go nie poprawia.", [
                kol("OccurredAt", "TIMESTAMP", "Kiedy"),
                fk("AuditActionType", "Rodzaj działania"),
                fk("UserSession", "Sesja człowieka, który to zrobił", pusta=True),
                fk("SystemProgram", "Program, który to zrobił", pusta=True),
                fk("AuditedObjectType", "Rodzaj obiektu", pusta=True),
                kol("ObjectKey", "NUMBER(12)", "Numer wiersza obiektu (bez klucza obcego)", pusta=True),
                kol("ChangeDescription", "VARCHAR2(1000)", "Co zrobiono, np. „ocena zgłoszenia: Odrzucone”", pusta=True),
            ], (1, 1), rodzaj="zdarzenia",
                warunki=["NVL2(UserSessionKey, 1, 0) + NVL2(SystemProgramKey, 1, 0) = 1",
                         "(AuditedObjectTypeKey IS NULL AND ObjectKey IS NULL) OR "
                         "(AuditedObjectTypeKey IS NOT NULL AND ObjectKey IS NOT NULL)"]),
        ],
        zewnetrzne={"UserSession": (0, 0), "SystemProgram": (2, 1)},
    ),
]


from grupy import GRUPY  # noqa: E402
from uklad import UKLAD  # noqa: E402

CZESCI = {o["id"]: o for o in ORGANIZMY}


def polacz(nr, tytul, krotko, stare, uklad):
    """Nowy organizm z kolejnych dawnych: tabele obok siebie (albo pod sobą), szare ramki tylko dla tabel spoza."""
    czesci = [CZESCI[i] for i in stare]
    wlasne = {t["name"] for c in czesci for t in c["tables"]}
    tabele, ramki, przes = [], {}, 0
    for c in czesci:
        pola = [t["pos"] for t in c["tables"]] + list(c["stubs"].values())
        for t in c["tables"]:
            t = dict(t)
            k, w = t["pos"]
            t["pos"] = (k + przes, w) if uklad == "poziomo" else (k, w + przes)
            tabele.append(t)
        for n, (k, w) in c["stubs"].items():
            if n not in wlasne and n not in ramki:
                ramki[n] = (k + przes, w) if uklad == "poziomo" else (k, w + przes)
        przes += 1 + max(p[0] if uklad == "poziomo" else p[1] for p in pola)
    mapa, widziane = [], set()
    for c in czesci:
        for m in c["map"]:
            if (m["layer"], m["what"]) not in widziane:
                widziane.add((m["layer"], m["what"]))
                mapa.append(m)
    scalone = []  # dawne numery nic nie mówią czytelnikowi – nie pokazujemy ich
    # ułożenie znalezione przez narzedzia/optymalizuj_uklad.py (jeśli jest i pasuje do tabel)
    gotowe = UKLAD.get(nr, {})
    if set(gotowe) == {t["name"] for t in tabele} | set(ramki):
        for t in tabele:
            t["pos"] = tuple(gotowe[t["name"]])
        ramki = {n: tuple(gotowe[n]) for n in ramki}
    return {"id": nr, "stage": czesci[0]["stage"], "title": tytul, "short": krotko,
            "context": " ".join(c["context"] for c in czesci),
            "variants": [v for c in czesci for v in c["variants"]],
            "questions": [q for c in czesci for q in c["questions"]],
            "map": mapa, "tables": tabele, "stubs": ramki, "merged": scalone}


ORGANIZMY = [polacz(*g) for g in GRUPY]
