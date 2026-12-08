"""Dodatkowe przykładowe wiersze do ściągawek (druk/), dopisane do przykładów z przyklady.py.

Ta sama historia co na stronie (Przykład Logistyka, Kadry Przykład, pracuj.pl, OLX), tylko szersza: więcej platform,
firm, ogłoszeń, kandydatów, zgłoszeń, spraw i wpisów w dziennikach. Klucze zaczynają się tam, gdzie kończą się
przykłady ze strony, więc wiersze ze strony zostają bez zmian.

Wiersze trafiają do sql/organizmy/przyklady_do_druku.sql (uruchamiany po przyklady_danych.sql) – baza sprawdza
wszystkie klucze obce, unikalności i warunki CHECK.
"""
from datetime import date

import trust_score as ts


def nip(dziewiec):
    """NIP z cyfrą kontrolną (wagi 6, 5, 7, 2, 3, 4, 5, 6, 7)."""
    s = sum(int(c) * w for c, w in zip(dziewiec, (6, 5, 7, 2, 3, 4, 5, 6, 7))) % 11
    assert s != 10, dziewiec
    return dziewiec + str(s)


def regon(osiem):
    """REGON 9-cyfrowy z cyfrą kontrolną (wagi 8, 9, 2, 3, 4, 5, 6, 7; 10 → 0)."""
    s = sum(int(c) * w for c, w in zip(osiem, (8, 9, 2, 3, 4, 5, 6, 7))) % 11
    return osiem + str(0 if s == 10 else s)


def regon_ok(r):
    return len(r) == 9 and regon(r[:8]) == r


def dni(od, do):
    return (date.fromisoformat(do) - date.fromisoformat(od)).days


NIP_DATANEST = nip("526104829")
NIP_PIEKARNIA = nip("677235418")
NIP_GMINA = nip("683100551")
NIP_KOWALCZYK = nip("945216872")
NIP_KADRY = "9876543210"          # z przykładów na stronie
REGON_ZLY = "021345678"
assert not regon_ok(REGON_ZLY)

D = {}

# ───────────── organizm 1: platformy, API, endpointy ─────────────
D["SourcePlatform"] = [
    (3, "justjoin.it", "https://justjoin.it", "2026-10-15"),
    (4, "praca.gov.pl", "https://praca.gov.pl", "2026-11-01"),
]
D["PlatformClassification"] = [
    (4, 3, 1, 1),
    (5, 4, 5, 1),
    (6, 4, 1, 0),
]
D["PlatformDomain"] = [
    (5, 3, "justjoin.it", 1, "2026-10-15", None, 1),
    (6, 3, "jjit.pl", 0, "2026-10-15", None, 1),
    (7, 4, "praca.gov.pl", 1, "2026-11-01", None, 1),
    (8, 4, "oferty.praca.gov.pl", 0, "2026-11-01", None, 1),
    (9, 1, "pracuj.com", 0, "2026-10-01", "2026-11-30", 0),
]
D["PlatformMarket"] = [
    (6, 3, 1, "2026-10-15", None, 1),
    (7, 3, 3, "2026-11-01", None, 1),
    (8, 4, 1, "2026-11-01", None, 1),
    (9, 1, 2, "2026-12-01", None, 1),
]
D["PartnerAgreement"] = [
    (4, 2, 1, None, "2026-10-01", "2026-11-15", 0, 0),
    (5, 2, 2, "2026-11-14", "2026-11-16", None, 1, 1),
    (6, 3, 1, None, "2026-10-15", "2026-11-30", 0, 0),
    (7, 3, 3, "2026-11-28", "2026-12-01", None, 1, 1),
    (8, 4, 3, "2026-10-28", "2026-11-01", None, 1, 1),
]
D["PlatformAPI"] = [
    (3, 1, 4, 1, 4, 2, "Webhooki ogłoszeń", "https://api.pracuj.example/docs/webhooks"),
    (4, 3, 1, 1, 1, 1, "Job Board API", "https://docs.justjoin.example/api"),
    (5, 4, 5, 3, 3, 1, "Eksport ofert CBOP", "https://oferty.praca.gov.example/eksport"),
    (6, 2, 1, 1, 2, 1, "OLX Partner API", "https://developer.olx.example"),
]
D["APIVersion"] = [
    (4, 3, "2026-10", "2026-10-01", None, 1),
    (5, 4, "v3", "2025-02-01", None, 1),
    (6, 4, "v2", "2023-01-10", "2026-12-31", 0),
    (7, 5, "1.4", "2024-01-01", None, 1),
    (8, 6, "v1", "2026-11-16", None, 1),
]
D["APIEnvironment"] = [
    (5, 4, 2, "https://hooks.pracuj.example", None),
    (6, 5, 1, "https://sandbox.justjoin.example", 30),
    (7, 5, 2, "https://api.justjoin.example", 120),
    (8, 6, 2, "https://api.justjoin.example", 60),
    (9, 7, 2, "https://oferty.praca.gov.example", None),
    (10, 8, 1, "https://sandbox.partner.olx.example", 20),
    (11, 8, 2, "https://partner.olx.example", 300),
]
D["APIEndpoint"] = [
    (7, 4, 2, 3, "/hooks/job-events", 0, "Zdarzenie ogłoszenia wysłane przez pracuj.pl"),
    (8, 5, 1, 2, "/v3/offers", 1, "Oferty IT"),
    (9, 5, 1, 1, "/v3/companies/{id}", 0, "Profil firmy"),
    (10, 5, 1, 4, "/v3/applications", 1, "Aplikacje na oferty"),
    (11, 6, 1, 2, "/v2/offers", 1, "Oferty – wersja wycofywana"),
    (12, 7, 1, 2, "/eksport/oferty.csv", 0, "Dzienny plik z ofertami"),
    (13, 8, 1, 2, "/v1/jobs", 1, "Ogłoszenia OLX Praca"),
    (14, 8, 1, 1, "/v1/advertisers/{id}", 0, "Konto ogłoszeniodawcy"),
    (15, 2, 1, 5, "/v2/applications/{id}/status", 0, "Status aplikacji w systemie firmy"),
    (16, 2, 1, 3, "/v2/jobs/{id}/events", 1, "Historia zdarzeń ogłoszenia"),
]
D["EndpointResponse"] = [
    (6, 3, "429", 1, 1, "Za dużo zapytań"),
    (7, 2, "200", 1, 0, "Dane konta firmy"),
    (8, 2, "404", 1, 1, "Nie ma takiego konta"),
    (9, 4, "202", 1, 0, "Pytanie przyjęte – odpowiedź przyjdzie w logu aplikacji"),
    (10, 7, "200", 1, 0, "Zdarzenie przyjęte przez nas"),
    (11, 8, "200", 1, 0, "Lista ofert IT"),
    (12, 8, "200", 2, 0, "Lista ofert IT w XML"),
    (13, 10, "200", 1, 0, "Lista aplikacji"),
    (14, 12, "200", 3, 0, "Plik CSV z ofertami"),
    (15, 13, "200", 1, 0, "Lista ogłoszeń OLX"),
    (16, 13, "401", 1, 1, "Wygasły token OAuth"),
    (17, 15, "200", 1, 0, "Status aplikacji"),
    (18, 5, "410", 1, 1, "Wersja v1 wyłączona"),
    (19, 1, "500", 1, 1, "Błąd po stronie platformy"),
]
D["EndpointData"] = [
    (9, 7, "id", "id", 1, 1, "77120"),
    (10, 7, "name", "name", 1, 1, "Przykład Logistyka"),
    (11, 7, "nip", "nip", 1, 0, "1234563218"),
    (12, 7, "website", "website", 1, 0, "przyklad-logistyka.pl"),
    (13, 1, "employer_id", "employer_id", 1, 1, "77120"),
    (14, 1, "contract", "contract", 1, 0, "umowa_o_prace"),
    (15, 1, "published_at", "published_at", 6, 1, "2026-11-03T05:00:00Z"),
    (16, 1, "locations", "locations", 7, 0, '["Kraków", "Wieliczka"]'),
    (17, 4, "candidate_email_hash", "candidate_email_hash", 1, 1, "c3f9a7e1…4b20"),
    (18, 4, "job_id", "job_id", 1, 1, "1004567"),
    (19, 11, "slug", "slug", 1, 1, "analityk-danych-sql"),
    (20, 11, "salary_from", "employment.salary_from", 2, 0, "14000"),
    (21, 11, "company_name", "company_name", 1, 1, "DataNest"),
    (22, 15, "title", "title", 1, 1, "Kierowca kat. C – Wieliczka"),
    (23, 15, "min", "salary.min", 2, 0, "7000"),
    (24, 14, "NIP_PRACODAWCY", "NIP_PRACODAWCY", 1, 1, NIP_PIEKARNIA),
    (25, 14, "WYNAGRODZENIE", "WYNAGRODZENIE", 3, 0, "4666.00"),
    (26, 17, "status", "status", 1, 1, "interview"),
]
D["CanonicalField"] = [
    (5, "Tytuł ogłoszenia", 2, None),
    (6, "Data publikacji", 2, None),
    (7, "Nazwa konta firmy", 1, None),
    (8, "Status aplikacji", 5, "Etap w systemie rekrutacyjnym firmy"),
    (9, "Miejsce pracy", 2, None),
    (10, "Wynagrodzenie do", 2, "Górna granica widełek"),
]
D["FieldMapping"] = [
    (4, 5, 10, None),
    (5, 2, 5, None),
    (6, 15, 6, "czas UTC na czas polski"),
    (7, 11, 3, None),
    (8, 10, 7, None),
    (9, 14, 2, "umowa_o_prace → Umowa o pracę"),
    (10, 16, 9, "pierwsza pozycja listy = główne miejsce"),
    (11, 20, 1, None),
    (12, 23, 1, None),
    (13, 24, 3, None),
    (14, 25, 1, "tekst na liczbę"),
    (15, 26, 8, "interview → Zaproszenie na rozmowę"),
    (16, 22, 5, None),
    (17, 21, 7, None),
]

# ───────────── organizm 2: dostawy danych i konta firm ─────────────
D["DataDelivery"] = [
    (5, 1, 1, 1, 2, "2026-10-28 12:00", "2026-10-28 12:00", 10, 10),
    (6, 5, 3, 4, 2, "2026-11-02 22:00", "2026-11-02 23:40", 5400, 5385),
    (7, 1, 2, 1, 2, "2026-11-03 08:00", "2026-11-03 08:01", 64, 64),
    (8, 2, 2, 1, 2, "2026-11-03 06:03", "2026-11-03 06:03", 1, 1),
    (9, 6, 4, 1, 3, "2026-11-03 09:15", "2026-11-03 09:16", 48, 47),
    (10, 7, 5, 2, 2, "2026-11-24 06:00", "2026-11-24 06:00", 1, 1),
    (11, 8, 7, 1, 3, "2026-12-01 06:00", "2026-12-01 06:03", 230, 229),
    (12, 12, 9, 3, 3, "2026-12-02 01:00", "2026-12-02 01:12", 1800, 1650),
    (13, 13, 11, 1, 4, "2026-12-02 06:00", "2026-12-02 06:00", 0, 0),
    (14, 13, 11, 1, 2, "2026-12-02 07:00", "2026-12-02 07:04", 310, 310),
    (15, 3, 2, 1, 2, "2026-12-08 19:00", "2026-12-08 19:01", 41, 41),
    (16, 10, 7, 1, 1, "2026-12-09 06:00", None, None, None),
    (17, 1, 2, 1, 4, "2026-12-09 06:00", "2026-12-09 06:05", None, None),
]
D["RawRecord"] = [
    (5, 7, "1004575", '{"id": "1004575", "title": "Kierownik/czka zmiany w magazynie", …}', "3b8e10c4…6d21", "2026-11-03 08:00"),
    (6, 8, "77120", '{"id": "77120", "name": "Przykład Logistyka", "nip": "1234563218", …}', "e0a71b95…c3f8", "2026-11-03 06:03"),
    (7, 9, "889120", "<item><title>Magazynier/ka od zaraz – Kraków</title>…</item>", "4c2d8e71…09ab", "2026-11-03 09:15"),
    (8, 10, "1004567", '{"event": "refreshed", "job_id": "1004567", …}', "71f0a3c9…e512", "2026-11-24 06:00"),
    (9, 11, "analityk-danych-sql", '{"slug": "analityk-danych-sql", "company_name": "DataNest", …}', "a9d4c21e…77b3", "2026-12-01 06:01"),
    (10, 11, "mlodszy-programista-java", '{"slug": "mlodszy-programista-java", "salary_from": "do uzgodnienia", …}', "5be3f0d2…1a8c", "2026-12-01 06:01"),
    (11, 12, "CBOP-2026-118842", f"{NIP_PIEKARNIA};Pomocnik/czka piekarza;4666.00;…", "d93a0b6e…44f1", "2026-12-02 01:05"),
    (12, 12, "CBOP-2026-118843", ";Sprzedawca/czyni;;…", "0f6c2e9a…b730", "2026-12-02 01:05"),
    (13, 14, "OLX-998877", '{"title": "Kierowca kat. C – Wieliczka", "salary": {"min": 7000}, …}', "8e51d7a0…2c94", "2026-12-02 07:01"),
    (14, 15, "APP-90410", '{"candidate_email_hash": "c55d0a19…3e42", "job_id": "91002-7", …}', "b2c7e8f1…5d06",
     "2026-12-08 19:00"),
    (15, 6, "998001", '{"id": "998001", "title": "Magazynier/ka", …}', "a41f2c90…09c2", "2026-11-02 22:10"),
    (16, 6, "999310", '{"id": "999310", "title": "Magazynier/ka – od zaraz", …}', "6d0e9a35…f7c1", "2026-11-02 22:11"),
]
D["DeliveryError"] = [
    (4, 9, None, 2, "Nieczytelny XML w jednym elemencie <item>", "2026-11-03 09:16"),
    (5, 12, 12, 1, "Brak pola NIP_PRACODAWCY (150 wierszy pliku)", "2026-12-02 01:06"),
    (6, 13, None, 3, "Odpowiedź 401: wygasły token OAuth", "2026-12-02 06:00"),
    (7, 17, None, 5, "Odpowiedź 500 po 3 próbach", "2026-12-09 06:05"),
    (8, 11, 10, 2, "Pole salary_from nie jest liczbą: „do uzgodnienia”", "2026-12-01 06:02"),
    (9, 6, None, 6, "15 rekordów w nieznanej wersji formatu (v0)", "2026-11-02 23:10"),
]
# kolumny: platforma, firma (puste = jeszcze nie wiemy), numer konta na platformie, rodzaj konta, pierwszy raz
D["EmployerAccount"] = [
    (4, 1, 2, "80455", 2, "2026-11-03 08:00"),
    (5, 3, 3, "datanest", 1, "2026-12-01 06:01"),
    (6, 4, 4, "PUP-KR-1188", 1, "2026-12-02 01:05"),
    (7, 2, 6, "4410023", 1, "2026-12-02 07:01"),
    (8, 1, 3, "91002", 1, "2026-11-05 12:00"),
    (9, 4, 5, "PUP-GM-0042", 4, "2026-11-04 09:00"),
    (10, 1, 7, "93310", 1, "2026-11-20 08:00"),
]
D["EmployerAccountVersion"] = [
    (5, 4, "Kadry Przykład – agencja pracy", NIP_KADRY, "kadry-przyklad.pl", 1, 1, "2026-11-03 08:00", None, 1, None),
    (6, 5, "DataNest", NIP_DATANEST, "datanest.example", 1, 1, "2026-12-01 06:01", None, 1, 9),
    (7, 6, "Piekarnia Kłos s.c.", NIP_PIEKARNIA, None, 1, 0, "2026-12-02 01:05", None, 1, 11),
    (8, 7, "Transport Kowalczyk", None, None, 1, 0, "2026-12-02 07:01", "2026-12-06 10:00", 0, 13),
    (9, 7, "Transport Kowalczyk – kierowcy", NIP_KOWALCZYK, "transport-kowalczyk.example", 1, 0, "2026-12-06 10:00", None, 1, None),
    (10, 8, "DataNest S.A.", NIP_DATANEST, "datanest.example", 1, 1, "2026-11-05 12:00", None, 1, None),
    (11, 9, "Gmina Przykładowo", NIP_GMINA, "przykladowo.example", 1, 1, "2026-11-04 09:00", None, 1, None),
    (12, 10, "Nordlicht Logistik GmbH", None, "nordlicht.example", 1, 0, "2026-11-20 08:00", None, 1, None),
]

# ───────────── organizm 3: firmy z rejestrów i powiązania kont ─────────────
D["PKDCode"] = [
    (4, "62.01.Z", "Działalność związana z oprogramowaniem", 1),
    (5, "10.71.Z", "Produkcja pieczywa; produkcja świeżych wyrobów ciastkarskich i ciastek", 1),
    (6, "84.11.Z", "Kierowanie podstawowymi rodzajami działalności publicznej", 1),
    (7, "62.10.Z", "Działalność związana z programowaniem", 2),
    (8, "49.41.Z", "Transport drogowy towarów", 2),
    (9, "52.29.C", "Działalność pozostałych agencji transportowych", 1),
]
D["Employer"] = [
    (3, "DataNest S.A.", 2, 1, 1, "2016-04-20"),
    (4, "Piekarnia Kłos s.c.", 4, 1, 1, "2009-09-01"),
    (5, "Gmina Przykładowo", 8, 1, 1, None),
    (6, "Transport Kowalczyk Jan Kowalczyk", 3, 1, 2, "2021-02-15"),
    (7, "Nordlicht Logistik GmbH", 9, 2, 1, "2012-05-10"),
]
D["EmployerIdentifier"] = [
    (5, 3, 1, NIP_DATANEST, 1),
    (6, 3, 2, regon("36512478"), 1),
    (7, 3, 3, "0000614520", 1),
    (8, 4, 1, NIP_PIEKARNIA, 1),
    (9, 5, 1, NIP_GMINA, 1),
    (10, 6, 1, NIP_KOWALCZYK, 1),
    (11, 6, 2, REGON_ZLY, 0),
    (12, 7, 4, "DE811234567", 1),
    (13, 7, 5, "HRB 98765 B (Berlin)", 1),
    (14, 2, 2, regon("14205531"), 1),
]
D["EmployerPKD"] = [
    (5, 3, 4, 1, "2016-04-20", None, 1),
    (6, 3, 7, 0, "2025-01-01", None, 1),
    (7, 4, 5, 1, "2009-09-01", None, 1),
    (8, 5, 6, 1, None, None, 1),
    (9, 6, 2, 1, "2021-02-15", None, 1),
    (10, 6, 8, 0, "2025-01-01", None, 1),
    (11, 1, 9, 0, "2020-01-01", "2024-12-31", 0),
]
D["RegistryCheck"] = [
    (4, 2, 1, "2026-11-05 10:02", 1, 1, "KADRY PRZYKŁAD SPÓŁKA Z OGRANICZONĄ ODPOWIEDZIALNOŚCIĄ"),
    (5, 3, 1, "2026-12-01 10:00", 1, 1, "DATANEST SPÓŁKA AKCYJNA"),
    (6, 3, 4, "2026-12-01 10:01", 1, None, "DATANEST S.A."),
    (7, 4, 2, "2026-12-02 10:00", 1, 1, "PIEKARNIA KŁOS S.C."),
    (8, 5, 3, "2026-11-04 10:00", 1, 1, "GMINA PRZYKŁADOWO"),
    (9, 6, 2, "2026-12-06 10:05", 1, 2, "JAN KOWALCZYK TRANSPORT KOWALCZYK"),
    (10, 6, 4, "2026-12-06 10:06", 0, 6, None),
    (11, 7, 5, "2026-11-20 10:00", 1, None, "NORDLICHT LOGISTIK GMBH"),
]
D["AccountEmployerLink"] = [
    (4, 4, 2, 1, 0.99, "2026-11-03 08:05", None, 1),
    (5, 5, 3, 1, 0.97, "2026-12-01 06:05", None, 1),
    (6, 8, 3, 2, 0.86, "2026-11-05 12:05", None, 1),
    (7, 6, 4, 1, 0.95, "2026-12-02 01:10", None, 1),
    (8, 7, 6, 2, 0.62, "2026-12-02 07:05", "2026-12-06 10:00", 0),
    (9, 7, 6, 1, 0.99, "2026-12-06 10:00", None, 1),
    (10, 9, 5, 4, 1.0, "2026-11-04 09:30", None, 1),
    (11, 10, 7, 3, 1.0, "2026-11-21 09:00", None, 1),
]
D["LinkEvidence"] = [
    (5, 4, 1, f"NIP {NIP_KADRY} w koncie i w rejestrze"),
    (6, 5, 1, f"NIP {NIP_DATANEST} w koncie i w rejestrze"),
    (7, 5, 3, "datanest.example"),
    (8, 6, 2, "„DataNest S.A.” ≈ „DATANEST SPÓŁKA AKCYJNA”"),
    (9, 6, 3, "datanest.example"),
    (10, 7, 1, f"NIP {NIP_PIEKARNIA} z pliku CBOP i z CEIDG"),
    (11, 8, 2, "„Transport Kowalczyk” ≈ „JAN KOWALCZYK TRANSPORT KOWALCZYK”"),
    (12, 9, 1, "NIP podany w nowej wersji konta"),
    (13, 10, 5, "Pismo z urzędu gminy z pieczęcią"),
    (14, 11, 5, "Wyciąg z Handelsregister przesłany przez firmę"),
]
D["AgencyClient"] = [
    (2, 2, 3, "2026-11-15", None, 1),
    (3, 2, 4, "2025-01-01", "2025-12-31", 0),
    (4, 2, 1, "2025-03-01", "2025-10-31", 0),
]
D["LinkChange"] = [
    (5, 4, 1, "2026-11-03 08:05", None, None),
    (6, 5, 1, "2026-12-01 06:05", None, None),
    (7, 6, 1, "2026-11-05 12:05", None, None),
    (8, 7, 1, "2026-12-02 01:10", None, None),
    (9, 8, 1, "2026-12-02 07:05", None, None),
    (10, 8, 2, "2026-12-06 10:00", "Słabe dopasowanie po nazwie zastąpione dopasowaniem po NIP", 1),
    (11, 9, 1, "2026-12-06 10:00", "Konto podało NIP", None),
    (12, 10, 1, "2026-11-04 09:30", "Gmina potwierdziła konto pismem", 1),
    (13, 11, 1, "2026-11-21 09:00", "Firma zagraniczna bez NIP – decyzja moderatora", 1),
]

# ───────────── organizm 4: ogłoszenia i warunki pracy ─────────────
D["JobPosting"] = [
    (5, 4, "80455-11", "Magazynier/ka – Wieliczka (dla klienta)", 1, 5, "2026-11-12", "2026-12-12", None),
    (6, 5, "analityk-danych-sql", "Analityk/czka danych (SQL)", 1, 1, "2026-12-01", "2027-01-01", 9),
    (7, 5, "mlodszy-programista-java", "Młodszy/a programista/ka Java", 1, 2, "2026-12-01", "2027-01-01", 10),
    (8, 8, "91002-7", "Analityk/czka danych (SQL)", 1, 1, "2026-12-02", "2027-01-02", None),
    (9, 6, "CBOP-2026-118842", "Pomocnik/czka piekarza", 1, 2, "2026-12-02", "2026-12-31", 11),
    (10, 7, "OLX-998877", "Kierowca kat. C – Wieliczka", 3, 1, "2026-12-02", "2027-01-02", 13),
    (11, 9, "PUP-GM-0042-07", "Referent/ka ds. kadr w urzędzie gminy", 2, 1, "2026-11-04", "2026-11-30", None),
    (12, 10, "93310-2", "Lagerist/in – Berlin", 1, 4, "2026-11-20", "2026-12-20", None),
    (13, 1, "998001", "Magazynier/ka", 2, 3, "2026-03-02", "2026-04-01", 15),
    (14, 1, "999310", "Magazynier/ka – od zaraz", 2, 3, "2026-06-01", "2026-07-01", 16),
    (15, 1, "1004575", "Kierownik/czka zmiany w magazynie", 1, 1, "2026-11-03", "2026-12-03", 5),
]
D["PostingSeniority"] = [
    (3, 1, 2), (4, 6, 3), (5, 7, 2), (6, 8, 3), (7, 9, 1), (8, 10, 3), (9, 11, 2), (10, 12, 2), (11, 2, 2),
    (12, 5, 2), (13, 15, 6), (14, 6, 4),
]
D["PostingWorkMode"] = [
    (6, 6, 2), (7, 6, 3), (8, 7, 2), (9, 8, 2), (10, 9, 1), (11, 10, 4), (12, 11, 1), (13, 12, 1), (14, 5, 1),
    (15, 13, 1), (16, 14, 1), (17, 15, 1),
]
D["Location"] = [
    (4, "Warszawa", "0918123", 7, 1),
    (5, "Wrocław", "0986283", 1, 1),
    (6, "Przykładowo", None, 6, 1),
    (7, "Niepołomice", None, 6, 1),
]
D["PostingLocation"] = [
    (6, 6, 4, 1), (7, 6, 5, 0), (8, 7, 4, 1), (9, 8, 4, 1), (10, 9, 1, 1), (11, 10, 2, 1), (12, 11, 6, 1),
    (13, 12, 3, 1), (14, 5, 2, 1), (15, 5, 7, 0), (16, 13, 1, 1), (17, 14, 1, 1), (18, 15, 1, 1),
]
D["PostingSalary"] = [
    (5, 6, 2, 14000, 18000, 1, 2, 0, "2026-12-01 06:01", None, 1),
    (6, 6, 1, 11000, 14000, 1, 2, 1, "2026-12-01 06:01", None, 1),
    (7, 7, 1, 7000, 9000, 1, 2, 1, "2026-12-01 06:01", None, 1),
    (8, 8, 1, 11000, 14000, 1, 2, 1, "2026-12-02 08:00", None, 1),
    (9, 9, 1, 4666, 4666, 1, 2, 1, "2026-12-02 01:05", None, 1),
    (10, 10, 1, 7000, 8500, 1, 2, 1, "2026-12-02 07:01", "2026-12-04 07:00", 0),
    (11, 10, 1, 7500, 9000, 1, 2, 1, "2026-12-04 07:00", None, 1),
    (12, 12, 1, 3200, 3600, 2, 2, 1, "2026-11-20 08:00", None, 1),
    (13, 11, 1, 5000, 5600, 1, 2, 1, "2026-11-04 09:00", None, 1),
    (14, 5, 3, 30, 33, 1, 1, 1, "2026-11-12 08:00", None, 1),
    (15, 13, 1, 5000, 5800, 1, 2, 1, "2026-03-02 06:00", None, 1),
    (16, 14, 1, None, None, None, None, None, "2026-06-01 06:00", None, 1),
    (17, 15, 1, 7500, 8500, 1, 2, 1, "2026-11-03 08:00", None, 1),
]
D["PostingBenefit"] = [
    (3, 6, 1), (4, 6, 3), (5, 6, 4), (6, 7, 3), (7, 7, 1), (8, 8, 1), (9, 8, 3), (10, 12, 5), (11, 11, 4),
    (12, 4, 1), (13, 4, 5), (14, 15, 5),
]

# ───────────── organizm 5: treść, wymagania, historia, powtórki ─────────────
D["Skill"] = [
    (7, "Prawo jazdy kat. C", 6),
    (8, "Język niemiecki", 3),
    (9, "Java", 1),
    (10, "Power BI", 1),
    (11, "Orzeczenie sanitarno-epidemiologiczne", 6),
]
D["SkillSynonym"] = [
    (4, 9, "Java SE"),
    (5, 8, "Deutsch"),
    (6, 10, "PowerBI"),
    (7, 11, "książeczka sanepidowska"),
]
D["PostingResponsibility"] = [
    (3, 1, "Obsługa skanera i systemu magazynowego", 3),
    (4, 4, "Planowanie tras przewozów krajowych", 1),
    (5, 4, "Kontakt z przewoźnikami", 3),
    (6, 6, "Przygotowywanie raportów sprzedaży w SQL", 1),
    (7, 6, "Budowa pulpitów w Power BI", 1),
    (8, 7, "Rozwój usług w Java i Spring", 2),
    (9, 9, "Pomoc przy wypieku pieczywa", 4),
    (10, 10, "Przewóz towarów na trasach krajowych", 3),
    (11, 12, "Kompletowanie towaru (ogłoszenie po niemiecku)", 3),
    (12, 11, "Prowadzenie akt osobowych pracowników", 1),
    (13, 15, "Układanie grafiku zmian", 3),
]
D["PostingRequirement"] = [
    (5, 6, 1, 1, 7, 2, 1),
    (6, 6, 2, 1, 3, None, 1),
    (7, 6, 10, 2, 6, None, 1),
    (8, 7, 9, 1, 6, None, 2),
    (9, 7, 2, 1, 2, None, 2),
    (10, 8, 1, 1, 7, 2, 3),
    (11, 9, 11, 1, None, None, 4),
    (12, 10, 7, 1, None, 2, 3),
    (13, 12, 8, 1, 2, None, 3),
    (14, 4, 4, 2, None, None, 3),
    (15, 4, 2, 2, 2, None, 3),
    (16, 11, 4, 1, None, 3, 1),
    (17, 5, 6, 1, None, 1, 3),
    (18, 2, 5, 2, None, None, 3),
    (19, 15, 6, 1, None, 3, 3),
]
D["PostingEvent"] = [
    (8, 13, 1, 1, "2026-03-02 06:00", 6, None),
    (9, 13, 4, 1, "2026-04-01 00:00", None, None),
    (10, 14, 1, 1, "2026-06-01 06:00", 6, None),
    (11, 14, 4, 1, "2026-07-01 00:00", None, None),
    (12, 3, 1, 1, "2026-10-02 06:00", 6, None),
    (13, 3, 4, 1, "2026-11-01 00:00", None, None),
    (14, 2, 1, 1, "2026-11-03 09:15", 9, None),
    (15, 10, 1, 1, "2026-12-02 07:01", 14, None),
    (16, 10, 2, 1, "2026-12-04 07:00", None, None),
    (17, 10, 5, 1, "2026-12-06 09:00", None, None),
    (18, 6, 1, 1, "2026-12-01 06:01", 11, None),
    (19, 11, 1, 1, "2026-11-04 09:00", None, None),
    (20, 11, 4, 1, "2026-11-30 00:00", None, None),
    (21, 4, 1, 1, "2026-11-10 06:00", None, None),
    (22, 5, 1, 1, "2026-11-12 08:00", None, None),
    (23, 2, 7, 3, "2026-12-14 10:05", None, 1),
    (24, 15, 1, 1, "2026-11-03 08:00", 7, None),
]
D["PostingVersion"] = [
    (3, 4, 1, "Specjalista/ka ds. planowania transportu", "Do zespołu logistyki szukamy osoby… Administratorem Twoich danych jest…",
     "Do zespołu logistyki szukamy osoby…", "1f0a9c3e…7d42", "2026-11-10 06:00", None, 1),
    (4, 6, 1, "Analityk/czka danych (SQL)", "DataNest to zespół 120 analityków… Szukamy analityka… Administratorem danych jest DataNest S.A.…",
     "Szukamy analityka…", "8c21e5b0…3a99", "2026-12-01 06:01", None, 1),
    (5, 8, 1, "Analityk/czka danych (SQL)", "DataNest to zespół 120 analityków… Szukamy analityka… Administratorem danych jest DataNest S.A.…",
     "Szukamy analityka…", "8c21e5b0…3a99", "2026-12-02 08:00", None, 1),
    (6, 10, 1, "Kierowca kat. C – Wieliczka", "Zatrudnię kierowcę kat. C…", "Zatrudnię kierowcę kat. C…",
     "44e0d7a1…c2b5", "2026-12-02 07:01", "2026-12-04 07:00", 0),
    (7, 10, 2, "Kierowca kat. C – Wieliczka", "Zatrudnię kierowcę kat. C, wyższa stawka…", "Zatrudnię kierowcę kat. C, wyższa stawka…",
     "9a7d3f60…18e4", "2026-12-04 07:00", None, 1),
    (8, 13, 1, "Magazynier/ka", "Szukamy osób do pracy w magazynie w Krakowie…", "Szukamy osób do pracy w magazynie w Krakowie…",
     "a41f2c90…09c2", "2026-03-02 06:00", None, 1),
    (9, 2, 1, "Magazynier/ka od zaraz – Kraków", "Agencja Kadry Przykład szuka magazynierów… Zgoda na udział w przyszłych rekrutacjach…",
     "Agencja Kadry Przykład szuka magazynierów…", "d0b3e6c8…5f21", "2026-11-03 09:15", None, 1),
    (10, 9, 1, "Pomocnik/czka piekarza", "Piekarnia w Krakowie zatrudni…", "Piekarnia w Krakowie zatrudni…",
     "6e11b4d7…a0c3", "2026-12-02 01:05", None, 1),
]
D["BoilerplatePattern"] = [
    (4, 4, "<p><br></p><p> </p><div></div>", None),
    (5, 1, "DataNest to zespół 120 analityków i programistów…", 3),
    (6, 2, "Administratorem danych osobowych jest DataNest S.A.…", 3),
    (7, 3, "Zgoda na udział w przyszłych rekrutacjach agencji…", 2),
]
D["VersionBoilerplate"] = [
    (4, 4, 5), (5, 4, 6), (6, 5, 5), (7, 5, 6), (8, 9, 7), (9, 3, 1), (10, 8, 2),
]
D["SimilarityMethodVersion"] = [
    (4, 2, "0.9", "2026-10-01", "2026-10-31", 0),
]
D["SimilarityPair"] = [
    (3, 1, 13, 1, 1, 0.99, "2026-11-03 10:00"),
    (4, 1, 14, 2, 2, 0.91, "2026-11-03 10:00"),
    (5, 3, 13, 1, 1, 0.97, "2026-11-03 10:00"),
    (6, 6, 8, 4, 2, 0.96, "2026-12-02 08:30"),
    (7, 1, 5, 2, 2, 0.83, "2026-11-12 09:00"),
    (8, 2, 5, 2, 3, 0.78, "2026-11-12 09:00"),
    (9, 13, 14, 2, 2, 0.90, "2026-11-03 10:00"),
]
D["PostingFamily"] = [
    (2, 3, "Analityk/czka danych (SQL), Warszawa", "2026-12-01", "2026-12-02"),
    (3, 6, "Kierowca kat. C, Wieliczka", "2026-12-02", "2026-12-04"),
]
D["FamilyMember"] = [
    (5, 1, 13, "2026-11-03 10:05", None, 1),
    (6, 1, 14, "2026-11-03 10:05", None, 1),
    (7, 1, 5, "2026-11-12 09:05", None, 1),
    (8, 2, 6, "2026-12-02 08:35", None, 1),
    (9, 2, 8, "2026-12-02 08:35", None, 1),
    (10, 3, 10, "2026-12-02 07:10", None, 1),
]
D["FamilyLifecycle"] = [
    (3, 1, "2026-10-01", 4, 96, 3, 19, 1, 1),
    (4, 2, "2026-12-08", 2, 8, 0, 1, 2, 1),
    (5, 3, "2026-12-08", 1, 3, 0, 0, 1, 1),
]

# ───────────── organizm 6: użytkownicy nakładki, aplikacje, przypomnienia, zgłoszenia ─────────────
# Konta 1–19 są w przykładach ze strony (1–5 personel, 6–7 użytkownicy nakładki, 8–19 fałszywe konta z 8 grudnia).
# Tu: 20–24 personel i przedstawiciele firm (organizm 9), 25–34 użytkownicy nakładki, 35–38 fałszywe konta z 5 grudnia.
D["AppUser"] = [
    (20, "Paweł", "Mazur", "pawel.mazur@ghostjob.example", None, "$2b$12$Kp…", "2026-11-20 09:00", 1, None),
    (21, "Agnieszka", "Dąbrowska", "agnieszka.dabrowska@ghostjob.example", None, "$2b$12$Rw…", "2026-11-01 09:00", 1,
     None),
    (22, "Joanna", "Król", "joanna.krol@datanest.example", "+48 22 100 20 30", None, "2026-12-03 10:00", 1, None),
    (23, "Jan", "Kowalczyk", "biuro@transport-kowalczyk.example", "+48 602 300 400", "$2b$12$Jk…", "2026-12-07 12:00",
     1, None),
    (24, "Robert", "Pawlak", "robert.pawlak@ghostjob.example", None, "$2b$12$Zd…", "2026-11-01 09:00", 0,
     "2026-11-30 17:00"),
    (25, "Oliwia", "Szymańska", "oliwia.szymanska@poczta.example", None, "$2b$12$Os…", "2026-11-05 20:08", 1, None),
    (26, "Bartosz", "Woźniak", "bartek.wozniak@poczta.example", "+48 512 345 678", None, "2026-11-12 18:28", 1, None),
    (27, "Natalia", "Kozłowska", "n.kozlowska@poczta.example", None, "$2b$12$Nk…", "2026-12-01 08:48", 1, None),
    (28, "Jakub", "Jankowski", "jakub.jankowski@poczta.example", None, "$2b$12$Jj…", "2026-12-02 11:25", 1, None),
    (29, "Zofia", "Mazur", "zofia.mazur@poczta.example", None, None, "2026-11-03 20:55", 1, None),
    (30, "Kamil", "Krawczyk", "kamil.krawczyk@poczta.example", None, "$2b$12$Kk…", "2026-12-02 08:05", 1, None),
    (31, "Wiktoria", "Piotrowska", "w.piotrowska@poczta.example", "+48 698 111 222", "$2b$12$Wp…",
     "2026-12-03 09:50", 1, None),
    (32, "Szymon", "Grabowski", "szymon.grabowski@poczta.example", None, None, "2026-12-03 19:05", 1, None),
    (33, "Julia", "Nowakowska", "julia.nowakowska@poczta.example", None, "$2b$12$Jn…", "2026-12-04 07:45", 1, None),
    (34, "Mateusz", "Pawłowski", "mateusz.pawlowski@poczta.example", None, "$2b$12$Mp…", "2026-11-13 07:35", 1, None),
    (35, "Marek", "Testowy", "konto13@tymczasowa-poczta.example", None, "$2b$12$Zz…", "2026-12-05 20:56", 0,
     "2026-12-07 10:05"),
    (36, "Nina", "Testowa", "konto14@tymczasowa-poczta.example", None, "$2b$12$Zz…", "2026-12-05 21:00", 0,
     "2026-12-07 10:05"),
    (37, "Oskar", "Testowy", "konto15@tymczasowa-poczta.example", None, "$2b$12$Zz…", "2026-12-05 21:04", 0,
     "2026-12-07 10:05"),
    (38, "Paula", "Testowa", "konto16@tymczasowa-poczta.example", None, "$2b$12$Zz…", "2026-12-05 21:09", 0,
     "2026-12-07 10:05"),
]
D["UserSession"] = [
    (7, 20, "2026-12-06 08:58", "2026-12-06 12:30", 1, "b3d14c77…7e20"),
    (8, 20, "2026-12-07 09:55", "2026-12-07 10:20", 1, "b3d14c77…7e20"),
    (9, 21, "2026-12-08 09:00", "2026-12-08 10:10", 1, "c9e20b18…4a51"),
    (10, 23, "2026-12-08 09:55", "2026-12-08 10:05", 1, "5f7a2e66…d913"),
    (11, 22, "2026-12-03 14:50", "2026-12-03 15:05", 1, "0e8b9d42…6c34"),
    (12, 1, "2026-12-16 09:58", None, 1, "3e7a5c10…91bc"),
    (13, 23, "2026-12-08 09:50", "2026-12-08 09:50", 0, "5f7a2e66…d913"),
    (14, 25, "2026-11-05 20:08", "2026-11-05 20:30", 1, "8d2f61a0…77c1"),
    (15, 26, "2026-11-12 18:28", "2026-11-12 19:00", 1, "1c4e9b02…a5f3"),
    (16, 27, "2026-12-01 08:48", "2026-12-01 09:10", 1, "6b7a0d33…12e9"),
    (17, 7, "2026-11-05 08:02", "2026-11-05 08:20", 1, "e2c8f415…09ad"),
    (18, 35, "2026-12-05 20:56", "2026-12-05 21:20", 1, "d4e81b27…90af"),
    (19, 32, "2026-12-03 19:05", "2026-12-03 19:25", 1, "62b0f9c3…1d48"),
]
D["ConsentTextVersion"] = [
    (5, 2, "0.9", "Zgadzam się na zapisanie skrótu urządzenia…", "2026-10-01", "2026-10-31", 0),
    (6, 1, "1.0", "Zgadzam się na przypomnienia e-mailem…", "2026-09-01", "2026-09-30", 0),
]
D["Consent"] = [
    (4, 25, 4, 1, "2026-11-05 20:09"), (5, 25, 2, 1, "2026-11-05 20:10"),
    (6, 26, 4, 1, "2026-11-12 18:29"), (7, 26, 2, 1, "2026-11-12 18:30"), (8, 26, 3, 1, "2026-11-12 18:30"),
    (9, 34, 4, 1, "2026-11-13 07:36"), (10, 34, 2, 0, "2026-11-13 07:37"),
    (11, 27, 4, 1, "2026-12-01 08:49"), (12, 27, 2, 1, "2026-12-01 08:50"), (13, 27, 3, 1, "2026-12-01 09:00"),
    (14, 7, 4, 1, "2026-11-05 08:03"), (15, 7, 2, 1, "2026-11-05 08:15"), (16, 7, 2, 0, "2026-12-12 09:00"),
    (17, 32, 4, 1, "2026-12-03 19:06"), (18, 32, 3, 1, "2026-12-03 19:20"),
    (19, 8, 3, 1, "2026-12-08 19:55"),
    (20, 35, 3, 1, "2026-12-05 20:57"), (21, 36, 3, 1, "2026-12-05 21:01"), (22, 37, 3, 1, "2026-12-05 21:05"),
    (23, 38, 3, 1, "2026-12-05 21:10"),
    (24, 29, 4, 1, "2026-11-03 20:56"), (25, 29, 2, 1, "2026-11-03 21:05"),
    (26, 28, 4, 1, "2026-12-02 11:26"), (27, 30, 4, 1, "2026-12-02 08:06"), (28, 31, 4, 1, "2026-12-03 09:51"),
    (29, 31, 2, 1, "2026-12-03 09:52"), (30, 33, 4, 1, "2026-12-04 07:46"),
]
# aplikacje 1–14 są w przykładach ze strony; tu 15–31
D["Application"] = [
    (15, 25, 15, 1, "2026-11-05 20:00", "2026-11-05 22:00", 4),
    (16, 26, 4, 1, "2026-11-12 18:20", "2026-11-12 22:00", None),
    (17, 34, 4, 1, "2026-11-13 07:40", "2026-11-13 22:00", None),
    (18, 27, 6, 1, "2026-12-01 08:55", None, None),
    (19, 28, 8, 1, "2026-12-02 11:30", "2026-12-02 22:00", None),
    (20, 33, 7, 3, "2026-12-04 07:50", None, None),
    (21, 29, 2, 1, "2026-11-03 21:00", "2026-11-04 06:00", None),
    (22, 30, 10, 1, "2026-12-02 08:10", "2026-12-02 12:00", None),
    (23, 31, 9, 1, "2026-12-03 09:55", None, None),
    (24, 32, 8, 2, "2026-12-03 19:10", "2026-12-08 19:00", 15),
    (25, 6, 4, 1, "2026-11-11 08:00", "2026-11-11 22:00", None),
    (26, 26, 15, 1, "2026-11-12 18:40", "2026-11-12 22:00", None),
    (27, 7, 5, 1, "2026-11-13 09:00", "2026-11-13 22:00", None),
    (28, 35, 10, 1, "2026-12-05 20:58", None, None),
    (29, 36, 10, 1, "2026-12-05 21:02", None, None),
    (30, 37, 10, 1, "2026-12-05 21:06", None, None),
    (31, 38, 10, 1, "2026-12-05 21:11", None, None),
]
D["ApplicationStatusChange"] = [
    (4, 15, 1, "2026-11-05 20:00", 1),
    (5, 16, 1, "2026-11-12 18:20", 0), (6, 16, 2, "2026-11-13 09:00", 0), (7, 16, 4, "2026-11-18 10:00", 0),
    (8, 16, 6, "2026-12-01 08:00", 1),
    (9, 17, 1, "2026-11-13 07:40", 0), (10, 17, 3, "2026-11-13 07:41", 1),
    (11, 18, 1, "2026-12-01 08:55", 1),
    (12, 19, 1, "2026-12-02 11:30", 0), (13, 19, 2, "2026-12-03 10:00", 1),
    (14, 20, 1, "2026-12-04 07:50", 1),
    (15, 24, 1, "2026-12-03 19:10", 0), (16, 24, 7, "2026-12-05 08:00", 1),
    (17, 26, 1, "2026-11-12 18:40", 1),
    (18, 25, 1, "2026-11-11 08:00", 0), (19, 25, 2, "2026-11-11 15:00", 1),
]
# przypomnienia 1–2 są w przykładach ze strony (kolumny: aplikacja, numer, kanał, stan, plan, wysłano, odpowiedź)
D["Reminder"] = [
    (3, 15, 1, 1, 4, "2026-12-05 10:00", "2026-12-05 10:00", "2026-12-05 11:20"),
    (4, 16, 1, 1, 4, "2026-12-12 10:00", "2026-12-12 10:00", "2026-12-12 12:00"),
    (5, 26, 1, 1, 3, "2026-12-12 10:00", "2026-12-12 10:00", None),
    (6, 25, 1, 2, 4, "2026-12-11 10:00", "2026-12-11 10:00", "2026-12-11 12:00"),
    (7, 21, 1, 1, 4, "2026-12-03 10:00", "2026-12-03 10:00", "2026-12-03 12:00"),
    (8, 2, 2, 1, 5, "2026-12-08 10:00", "2026-12-08 10:00", None),
    (9, 23, 1, 1, 1, "2027-01-02 10:00", None, None),
]
# zgłoszenia 1–13 są w przykładach ze strony (kolumny: aplikacja, wynik, etap, kanał, przypomnienie, kiedy, dni)
D["RecruitmentReport"] = [
    (14, 15, 1, 1, 2, 3, "2026-12-05 11:20", 30),
    (15, 16, 5, 5, 2, 4, "2026-12-12 12:00", 30),
    (16, 17, 2, 1, 1, None, "2026-11-14 08:00", 1),
    (17, 18, 3, 3, 1, None, "2026-12-10 18:00", 9),
    (18, 21, 6, 1, 2, 7, "2026-12-03 12:00", 30),
    (19, 25, 1, 1, 2, 6, "2026-12-11 12:00", 30),
    (20, 24, 4, 3, 1, None, "2026-12-09 20:00", 6),
    (21, 23, 5, 5, 1, None, "2026-12-15 09:00", 12),
    (22, 22, 6, 1, 1, None, "2026-12-06 12:00", 4),
    (23, 19, 1, 1, 1, None, "2026-12-15 10:00", 13),
    (24, 28, 5, 5, 1, None, "2026-12-05 21:01", 0),
    (25, 29, 5, 5, 1, None, "2026-12-05 21:04", 0),
    (26, 30, 5, 5, 1, None, "2026-12-05 21:08", 0),
    (27, 31, 5, 5, 1, None, "2026-12-05 21:13", 0),
]

# ───────────── organizm 7: weryfikacja i nadużycia ─────────────
D["VerdictRuleSet"] = [
    (2, "0.9", "Trzy sprawdzenia, bez wykrywania fal", "2026-10-01", "2026-10-31", 0),
]
D["ReportCheck"] = [
    (7, 14, 1, 1, "2026-12-05 11:20", "Token poprawny"),
    (8, 14, 2, 1, "2026-12-05 11:21", "Platforma potwierdziła aplikację z 5 listopada"),
    (9, 15, 1, 1, "2026-12-12 12:00", None),
    (10, 15, 2, 1, "2026-12-12 12:01", "Platforma: status „Zatrudnienie”"),
    (11, 16, 2, 1, "2026-11-14 08:01", None),
    (12, 16, 3, 3, "2026-11-14 08:01", "Brak zgody na zapis cech urządzenia"),
    (13, 17, 2, 3, "2026-12-10 18:01", "justjoin.it nie udostępnia statusów aplikacji"),
    (14, 18, 2, 1, "2026-12-03 12:01", None),
    (15, 19, 2, 1, "2026-12-11 12:01", None),
    (16, 20, 2, 2, "2026-12-09 20:01", "Aplikacja wycofana przez kandydata 5 grudnia"),
    (17, 21, 1, 1, "2026-12-15 09:00", None),
    (18, 21, 2, 4, "2026-12-15 09:01", "Dostawa z praca.gov.pl dopiero w nocy"),
    (19, 22, 2, 1, "2026-12-06 12:01", None),
    (20, 23, 2, 1, "2026-12-15 10:01", None),
    (21, 24, 2, 2, "2026-12-05 21:02", "Platforma nie potwierdziła aplikacji tego konta"),
    (22, 25, 2, 2, "2026-12-05 21:05", "Platforma nie potwierdziła aplikacji tego konta"),
    (23, 26, 2, 2, "2026-12-05 21:09", "Platforma nie potwierdziła aplikacji tego konta"),
    (24, 27, 2, 2, "2026-12-05 21:14", "Platforma nie potwierdziła aplikacji tego konta"),
    (25, 27, 4, 2, "2026-12-05 21:20", "4 zgłoszenia „zatrudnienie” o tej firmie w 15 minut"),
]
# moderator Paweł Mazur ma konto 20
D["ReportVerdict"] = [
    (26, 14, 1, 1, 0.9, "2026-12-05 11:22", 1, None),
    (27, 15, 1, 1, 1.0, "2026-12-12 12:02", 1, None),
    (28, 16, 1, 1, 0.8, "2026-11-14 08:02", 1, None),
    (29, 17, 2, 1, 0.5, "2026-12-10 18:02", 0, None),
    (30, 17, 1, 1, 0.6, "2026-12-11 10:00", 1, 20),
    (31, 18, 1, 1, 0.9, "2026-12-03 12:02", 1, None),
    (32, 19, 1, 1, 0.9, "2026-12-11 12:02", 1, None),
    (33, 20, 3, 1, 0.0, "2026-12-09 20:02", 1, None),
    (34, 21, 2, 1, 0.5, "2026-12-15 09:02", 1, None),
    (35, 22, 1, 1, 0.9, "2026-12-06 12:02", 1, None),
    (36, 23, 1, 1, 0.9, "2026-12-15 10:02", 1, None),
    (37, 24, 2, 1, 0.5, "2026-12-05 21:21", 0, None), (38, 24, 3, 1, 0.0, "2026-12-07 10:00", 1, 20),
    (39, 25, 2, 1, 0.5, "2026-12-05 21:21", 0, None), (40, 25, 3, 1, 0.0, "2026-12-07 10:00", 1, 20),
    (41, 26, 2, 1, 0.5, "2026-12-05 21:21", 0, None), (42, 26, 3, 1, 0.0, "2026-12-07 10:00", 1, 20),
    (43, 27, 2, 1, 0.5, "2026-12-05 21:21", 0, None), (44, 27, 3, 1, 0.0, "2026-12-07 10:00", 1, 20),
]
# skrót urządzenia zapisujemy przy zgłoszeniu (za zgodą) i trzymamy 90 dni
D["DeviceFingerprint"] = [
    (3, "9d41e0b7…3c22", "2026-12-12 11:59", "2027-03-12"),
    (4, "51ac8e2f…e919", "2026-12-10 17:59", "2027-03-10"),
    (5, "c0ffee12…4a7b", "2026-12-05 21:00", "2027-03-05"),
    (6, "7f3d9a01…b6e4", "2026-12-09 19:59", "2027-03-09"),
]
D["ReportDevice"] = [
    (14, 15, 3), (15, 17, 4), (16, 24, 5), (17, 25, 5), (18, 26, 5), (19, 27, 5), (20, 20, 6),
]
D["AbuseAlert"] = [
    (2, 6, 2, "2026-12-05 21:00", "2026-12-05 21:15", "2026-12-05 21:20", 4),
    (3, 1, 1, "2026-12-08 20:00", "2026-12-08 23:00", "2026-12-08 23:06", 12),
]
D["AlertStatusChange"] = [
    (4, 2, 1, "2026-12-05 21:20", None, None, 0),
    (5, 2, 2, "2026-12-06 09:00", "Przejmuję", 20, 0),
    (6, 2, 3, "2026-12-07 10:00", "4 nowe konta z jednego urządzenia; platforma nie potwierdziła aplikacji", 20, 1),
    (7, 3, 1, "2026-12-08 23:06", None, None, 0),
    (8, 3, 4, "2026-12-09 09:31", "To ta sama fala co alert 1", 1, 1),
]
D["AlertReport"] = [
    (13, 2, 24), (14, 2, 25), (15, 2, 26), (16, 2, 27), (17, 3, 2), (18, 3, 3), (19, 3, 4), (20, 3, 5),
]

# ───────────── organizm 8: ocena firmy i publikacja ─────────────
# Wartości, punkty, wyniki i pewność liczy narzedzia/trust_score.py – tym samym wzorem co na stronie.
# Stany: 1–3 są na stronie (Przykład Logistyka listopad i grudzień, Kadry Przykład grudzień).
D["SignalSnapshot"] = [
    (4, 3, "2026-12-01"),   # DataNest – miesięczne liczenie
    (5, 4, "2026-12-02"),   # Piekarnia Kłos – pierwsze liczenie zaraz po powiązaniu konta z firmą
    (6, 6, "2026-12-06"),   # Transport Kowalczyk – pierwsze liczenie po podaniu NIP
]
_WARTOSCI = [
    # (stan, sygnał, wartość, na ilu danych)
    (1, 2, 3.6, 5), (1, 3, 0.7, 280), (1, 4, 30, 280), (1, 5, 83, 18), (1, 6, dni("2019-03-12", "2026-11-01"), None),
    (4, 1, 6.3, 32), (4, 2, 1.1, 29), (4, 3, 2.9, 380), (4, 4, 12.1, 380), (4, 5, 93.8, 32),
    (4, 6, dni("2016-04-20", "2026-12-01"), None),
    (5, 1, 0, 1), (5, 2, 1.0, 1), (5, 5, 100, 1), (5, 6, dni("2009-09-01", "2026-12-02"), None),
    (6, 1, 0, 1), (6, 2, 1.0, 1), (6, 3, 0, 5), (6, 4, 0, 5), (6, 5, 100, 1), (6, 6, dni("2021-02-15", "2026-12-06"), None),
]
D["SignalValue"] = [(13 + i, s, t, v, n, ts.punkty(t, v)) for i, (s, t, v, n) in enumerate(_WARTOSCI)]


def _wynik(stan, metoda_wagi=None):
    wart = {t: v for s, t, v, _ in _WARTOSCI if s == stan}
    if stan == 1:
        wart[1] = 33                      # sygnał 1 z listopada jest w przykładach ze strony
    if metoda_wagi:
        return ts.zaokr(sum(ts.punkty(t, v) * metoda_wagi[t] for t, v in wart.items())), len(wart)
    return ts.wynik(wart)[0], len(wart)


WAGI_MODEL = {1: 0.31, 2: 0.09, 3: 0.27, 4: 0.18, 5: 0.07, 6: 0.08}
D["ScoringMethod"] = [
    (2, 2, "0.9", "2026-11-15", "2026-11-30", 0),
]
D["ScoringWeight"] = [(6 + t, 2, t, w) for t, w in WAGI_MODEL.items()]
_TS = [  # (klucz, stan, metoda, aplikacje, ogłoszenia, kiedy)
    (3, 4, 1, 380, 32, "2026-12-01 03:00"),
    (4, 5, 1, 0, 1, "2026-12-02 01:15"),
    (5, 6, 1, 5, 1, "2026-12-06 10:10"),
    (6, 1, 1, 280, 18, "2026-11-01 03:00"),
    (7, 1, 2, 280, 18, "2026-11-20 12:00"),
]
D["TrustScore"] = []
WYNIKI_DRUK = {}
for k, stan, metoda, apl, ogl, kiedy in _TS:
    w, n = _wynik(stan, WAGI_MODEL if metoda == 2 else None)
    p = ts.pewnosc(apl, ogl, n)
    WYNIKI_DRUK[k] = (w, p)
    D["TrustScore"].append((k, stan, metoda, w, p, apl, ogl, n, kiedy))
assert WYNIKI_DRUK[3] == (88, 0.76) and WYNIKI_DRUK[6][1] < ts.PROG_PUBLIKACJI, WYNIKI_DRUK
D["ScoreReason"] = [
    (4, 3, 1, 1, "Tylko 2 z 32 ogłoszeń wróciły po przerwie"),
    (5, 3, 4, 2, "Tylko 12 na 100 aplikacji kończy się ciszą"),
    (6, 3, 3, 3, "11 zatrudnień na 380 aplikacji"),
    (7, 4, 6, 1, "Firma działa od 2009 roku"),
    (8, 4, 1, 2, "Jedno ogłoszenie, bez powtórek – za mało danych do oceny"),
    (9, 5, 3, 1, "Brak przyjętych zgłoszeń zatrudnienia (5 aplikacji)"),
    (10, 5, 6, 2, "Firma działa od 2021 roku"),
    (11, 6, 1, 1, "33% ogłoszeń wróciło po przerwie"),
    (12, 6, 3, 2, "0,7 zatrudnienia na 100 aplikacji"),
    (13, 7, 1, 1, "Model: powroty ogłoszeń ważą najwięcej (waga 0,31)"),
]
D["PublishedScore"] = [
    (3, 3, 3, 1, "2026-12-01 03:05", None, 1),
    (4, 6, 5, 3, "2026-12-06 10:15", "2026-12-07 10:05", 0),
    (5, 6, 5, 2, "2026-12-07 10:05", None, 1),
    (6, 4, 4, 2, "2026-12-02 01:20", None, 1),
    (7, 1, 6, 2, "2026-11-01 03:05", "2026-12-01 03:05", 0),
]
D["BadgeViewDaily"] = [
    (4, 1, 2, "2026-12-03", 401, 35), (5, 1, 2, "2026-12-04", 379, 29),
    (6, 6, 1, "2026-12-01", 920, 140), (7, 6, 1, "2026-12-02", 1010, 151), (8, 8, 1, "2026-12-02", 530, 66),
    (9, 10, 4, "2026-12-02", 210, 8), (10, 10, 4, "2026-12-03", 198, 5), (11, 9, 4, "2026-12-02", 60, 2),
    (12, 5, 4, "2026-12-01", 150, 9), (13, 4, 2, "2026-12-01", 88, 6),
]
# karty firm 1–2 są na stronie; tu reszta firm (stan na noc z 9 na 10 grudnia)
D["EmployerScoreCard"] = [
    (3, 3, "DataNest S.A.", NIP_DATANEST, 1, 3, WYNIKI_DRUK[3][0], WYNIKI_DRUK[3][1], 1, 2, 3, 32, 6.3, 93.8, 380,
     290, 76.3, 5, 46, 268, 11, "2026-12-09 20:00", "2026-12-10 02:00"),
    (4, 4, "Piekarnia Kłos s.c.", NIP_PIEKARNIA, 1, 6, None, WYNIKI_DRUK[4][1], 4, 1, 1, 1, 0, 100, 1, 0, 0, None,
     0, 0, 0, None, "2026-12-10 02:00"),
    (5, 5, "Gmina Przykładowo", NIP_GMINA, 1, None, None, None, 4, 1, 0, 1, 0, 100, 0, 0, None, None, 0, 0, 0, None,
     "2026-12-10 02:00"),
    (6, 6, "Transport Kowalczyk Jan Kowalczyk", NIP_KOWALCZYK, 2, 5, None, WYNIKI_DRUK[5][1], 4, 1, 0, 1, 0, 100, 1,
     0, 0, None, 0, 0, 0, "2026-12-06 12:00", "2026-12-10 02:00"),
    (7, 7, "Nordlicht Logistik GmbH", None, 1, None, None, None, 4, 1, 1, 1, 0, 100, 0, 0, None, None, 0, 0, 0, None,
     "2026-12-10 02:00"),
]
# karty ogłoszeń 1–4 są na stronie; liczby rodziny (publikacje, pierwsza data, dni widoczności) – z FamilyLifecycle
D["PostingCard"] = [
    (5, 5, 2, 1, 1, 7, "2026-03-02", 160, 1, 1, 0, 0, 4, "2026-12-10 02:00"),
    (6, 6, 3, 3, 2, 2, "2026-12-01", 9, 1, 1, 0, 0, 1, "2026-12-10 02:00"),
    (7, 7, 3, 3, None, 1, "2026-12-01", 9, 1, 1, 0, 0, 1, "2026-12-10 02:00"),
    (8, 8, 3, 1, 2, 2, "2026-12-01", 9, 1, 2, 0, 0, 1, "2026-12-10 02:00"),
    (9, 9, 4, 4, None, 1, "2026-12-02", 8, 1, 1, 0, 0, 4, "2026-12-10 02:00"),
    (10, 10, 6, 2, 3, 1, "2026-12-02", 3, 1, 1, 0, 0, 4, "2026-12-10 02:00"),
    (11, 11, 5, 4, None, 1, "2026-11-04", 26, 1, 0, 0, 0, 4, "2026-12-10 02:00"),
    (12, 12, 7, 1, None, 1, "2026-11-20", 20, 1, 0, 0, 0, 4, "2026-12-10 02:00"),
    (13, 13, 1, 1, 1, 7, "2026-03-02", 160, 1, 0, 0, 0, 2, "2026-12-10 02:00"),
    (14, 14, 1, 1, 1, 7, "2026-03-02", 160, 0, 0, 0, 0, 2, "2026-12-10 02:00"),
    (15, 15, 1, 1, None, 1, "2026-11-03", 30, 1, 2, 0, 1, 2, "2026-12-10 02:00"),
]
D["PublicReport"] = [
    (3, 2, "Transport drogowy: ogłoszenia bez odpowiedzi", "2026-09-01", "2026-11-30", 2, None),
    (4, 1, "Ogłoszenia-widma w październiku 2026", "2026-10-01", "2026-10-31", None, None),
    (5, 3, "Mazowsze: odpowiedzi firm na aplikacje, jesień 2026", "2026-09-01", "2026-11-30", None, 7),
]
# raporty publikuje analityczka Agnieszka Dąbrowska (konto 21)
D["PublicReportVersion"] = [
    (4, 3, 1, "2026-12-08 10:00", "https://ghostjob.example/raporty/transport-jesien-2026.pdf", 21, 1),
    (5, 4, 1, "2026-11-05 10:00", "https://ghostjob.example/raporty/2026-10-v1.pdf", 1, 1),
    (6, 5, 1, "2026-12-09 10:00", "https://ghostjob.example/raporty/mazowsze-jesien-2026-v1.pdf", 21, 0),
    (7, 5, 2, "2026-12-10 10:00", "https://ghostjob.example/raporty/mazowsze-jesien-2026-v2.pdf", 21, 1),
]
D["ReportFigure"] = [
    (4, 1, 1, 21.9, 1835), (5, 3, 4, 31, 212), (6, 4, 4, 41, 386), (7, 4, 1, 19.5, 386), (8, 5, 1, 20.2, 1702),
    (9, 5, 4, 25, 1702), (10, 7, 3, 1.8, 940), (11, 7, 4, 29, 940), (12, 6, 3, 1.7, 936), (13, 2, 3, 1.2, 1840),
    (14, 2, 5, 64, 1840),
]

# ───────────── organizm 9: role, moderacja, RODO ─────────────
# konta personelu i przedstawicieli firm są w organizmie 6 (20–24); role 1–8 są na stronie
D["UserRole"] = [
    (9, 20, 2, "2026-11-20", None, 1),
    (10, 21, 3, "2026-11-01", None, 1),
    (11, 22, 5, "2026-12-03", None, 1),
    (12, 23, 5, "2026-12-07", None, 1),
    (13, 24, 2, "2026-11-01", "2026-11-30", 0),
    (14, 5, 4, "2026-10-01", "2026-10-19", 0),
] + [(15 + i, u, 6, d, None, 1) for i, (u, d) in enumerate([
    (25, "2026-11-05"), (26, "2026-11-12"), (27, "2026-12-01"), (28, "2026-12-02"), (29, "2026-11-03"),
    (30, "2026-12-02"), (31, "2026-12-03"), (32, "2026-12-03"), (33, "2026-12-04"), (34, "2026-11-13")])]
D["EmployerRepresentative"] = [
    (2, 22, 3, "2026-12-03", None, 1, "2026-12-03 15:00"),
    (3, 23, 6, "2026-12-07", None, 1, "2026-12-08 09:00"),
]
D["Appeal"] = [
    (2, 4, 3, 4, "Zgłoszenia o zatrudnieniu nie pochodziły od nas – prosimy o wyjaśnienie wstrzymania.", "2026-12-08 10:00"),
    (3, 1, 1, 2, "Stanowisko z ogłoszenia z listopada zostało obsadzone 1 grudnia.", "2026-12-16 09:00"),
]
D["AppealAttachment"] = [
    (2, 1, "umowy_najmu_magazynow.pdf", 512, "4e8a0c13…77d2", "zalaczniki/2026/12/4e8a77d2.pdf", "2026-12-10 16:02"),
    (3, 2, "oswiadczenie.pdf", 88, "9c0b5f21…e1a3", "zalaczniki/2026/12/9c0be1a3.pdf", "2026-12-08 10:01"),
    (4, 3, "umowa_o_prace_skan.pdf", 1310, "2d7e4a90…0b5c", "zalaczniki/2026/12/2d7e0b5c.pdf", "2026-12-16 09:02"),
]
D["ModerationCase"] = [
    (3, 2, None, None, None, "2026-12-08 10:01", "2026-12-22"),
    (4, None, 2, None, None, "2026-12-05 21:20", "2026-12-19"),
    (5, None, None, 17, None, "2026-12-10 18:02", "2026-12-24"),
    (6, None, None, None, 4, "2026-12-06 10:15", "2026-12-20"),
    (7, 3, None, None, None, "2026-12-16 09:01", "2026-12-30"),
    (8, None, None, 21, None, "2026-12-15 09:02", "2026-12-29"),
]
D["CaseFile"] = [
    (3, 4, "2026-12-05 21:30", "4 zgłoszenia „zatrudnienie” w 15 minut z jednego urządzenia; 4 konta założone tego "
     "wieczoru, platforma nie potwierdziła żadnej aplikacji.", 0),
    (4, 4, "2026-12-06 10:20", "Jak wyżej; konto firmy na OLX od 2 grudnia, NIP podany 6 grudnia o 10:00.", 1),
    (5, 3, "2026-12-08 10:05", "Firma pisze, że zgłoszenia nie są od niej; brak dowodu, kto je wysłał.", 1),
    (6, 5, "2026-12-10 18:05", "Użytkowniczka zgłasza odmowę po rozmowie; justjoin.it nie potwierdza statusów.", 1),
    (7, 6, "2026-12-06 10:20", f"Wynik {WYNIKI_DRUK[5][0]} przy otwartym alercie 2 (fala zgłoszeń) – publikacja "
     "wstrzymana.", 1),
    (8, 7, "2026-12-16 09:05", "Firma przesyła skan umowy o pracę z 1 grudnia.", 1),
    (9, 8, "2026-12-15 09:05", "Zgłoszenie zatrudnienia przed dostawą danych z praca.gov.pl.", 1),
]
D["CaseAssignment"] = [
    (3, 4, 20, "2026-12-06 09:00", None, 1),
    (4, 3, 20, "2026-12-08 11:00", None, 1),
    (5, 5, 1, "2026-12-11 08:00", "2026-12-11 09:00", 0),
    (6, 5, 20, "2026-12-11 09:00", None, 1),
    (7, 6, 1, "2026-12-06 10:15", "2026-12-06 12:00", 0),
    (8, 6, 20, "2026-12-06 12:00", None, 1),
    (9, 7, 1, "2026-12-16 10:00", None, 1),
    (10, 8, 20, "2026-12-15 10:00", None, 1),
]
D["ModeratorDecision"] = [
    (3, 4, 1, 20, "Fala fałszywych zgłoszeń potwierdzona – 4 zgłoszenia odrzucone, 4 konta wyłączone.",
     "2026-12-07 10:00", 1),
    (4, 6, 1, 20, "Wstrzymanie słuszne; po odrzuceniu fali za mało danych do publikacji.", "2026-12-07 10:05", 1),
    (5, 3, 3, 20, "Wstrzymanie wynikało z fali zgłoszeń – odwołanie bezzasadne.", "2026-12-09 12:00", 0),
    (6, 3, 2, 20, "Częściowo: nie ma dowodu, że zgłoszenia wysłała firma; wynik dalej „za mało danych”.",
     "2026-12-10 09:00", 1),
    (7, 5, 1, 20, "Zgłoszenie przyjęte z mniejszą wagą (0,6).", "2026-12-11 10:00", 1),
]
D["PrivacyRequest"] = [
    (3, 5, 25, "2026-12-12 15:00", "2027-01-12", None),
    (4, 6, 26, "2026-12-14 10:00", "2027-01-14", None),
    (5, 2, 34, "2026-12-01 09:00", "2027-01-01", "2027-03-01"),
    (6, 3, 29, "2026-12-16 08:00", "2027-01-16", None),
]
D["PrivacyRequestStatusChange"] = [
    (5, 3, 1, None, "2026-12-12 15:00", 0), (6, 3, 3, 4, "2026-12-13 09:30", 1),
    (7, 4, 1, None, "2026-12-14 10:00", 0), (8, 4, 4, 4, "2026-12-15 11:00", 1),
    (9, 5, 1, None, "2026-12-01 09:00", 0), (10, 5, 2, 4, "2026-12-02 10:00", 1),
    (11, 6, 1, None, "2026-12-16 08:00", 1),
]
# kategorie: 1 dane konta, 2 aplikacje, 3 zgody, 4 przypomnienia, 5 zgłoszenia, 6 skrót urządzenia, 7 logowania
D["PrivacyRequestScope"] = [
    (6, 3, 1), (7, 3, 2), (8, 3, 5), (9, 4, 6), (10, 5, 1), (11, 6, 1), (12, 6, 2), (13, 6, 4), (14, 6, 5),
]
D["PrivacyAction"] = [
    (3, 6, 1, 14, 1, "2026-12-13 09:30"),
    (4, 7, 1, 14, 1, "2026-12-13 09:30"),
    (5, 8, 1, 14, 1, "2026-12-13 09:30"),
]

# ───────────── organizm 10: zaplecze ─────────────
D["JobSchedule"] = [
    (5, 8, "30 * * * *", "Co godzinę szuka podobnych ogłoszeń", 1),
    (6, 20, "0 3 1 * *", "Pierwszego dnia miesiąca o 3:00 liczy Trust Score", 1),
    (7, 22, "5 3 1 * *", "Pierwszego dnia miesiąca o 3:05 publikuje wyniki", 1),
    (8, 36, "0 1 * * *", "Codziennie o 1:00 usuwa przeterminowane dane", 1),
    (9, 37, "0 0 * * 0", "W każdą niedzielę o północy robi kopię zapasową", 1),
    (10, 15, "*/15 * * * *", "Co 15 minut szuka fal zgłoszeń", 1),
    (11, 4, "0 */2 * * *", "Stary harmonogram: co 2 godziny", 0),
]
D["JobRun"] = [
    (6, 20, 6, 2, "2026-12-01 03:00", "2026-12-01 03:04", 3, 0),
    (7, 22, 7, 2, "2026-12-01 03:05", "2026-12-01 03:05", 3, 0),
    (8, 15, 10, 2, "2026-12-05 21:15", "2026-12-05 21:20", 4, 0),
    (9, 15, 10, 2, "2026-12-08 23:00", "2026-12-08 23:05", 12, 0),
    (10, 36, 8, 3, "2026-12-10 01:00", "2026-12-10 01:07", 820, 3),
    (11, 4, 1, 4, "2026-12-09 06:00", "2026-12-09 06:05", 0, 1),
    (12, 37, 9, 2, "2026-12-13 00:00", "2026-12-13 00:41", 175, 0),
    (13, 8, 5, 2, "2026-12-02 08:30", "2026-12-02 08:31", 31, 0),
]
D["TaskQueueItem"] = [
    (7, 1, 1, 2, 3, 3, "2026-12-01 06:05", "2026-12-01 10:00", "2026-12-01 10:01", 1, None),
    (8, 2, 4, 8, 3, 6, "2026-12-01 06:02", "2026-12-02 08:30", "2026-12-02 08:31", 1, 13),
    (9, 2, 4, 8, 3, 8, "2026-12-02 08:00", "2026-12-02 08:30", "2026-12-02 08:31", 1, 13),
    (10, 7, 15, 21, 3, 4, "2026-12-05 21:20", "2026-12-05 21:25", "2026-12-05 21:30", 1, None),
    (11, 4, 17, 17, 3, 3, "2026-12-05 10:00", "2026-12-05 10:00", "2026-12-05 10:00", 1, None),
    (12, 3, 3, 19, 3, 6, "2026-12-06 10:05", "2026-12-06 10:08", "2026-12-06 10:10", 1, None),
    (13, 1, 1, 2, 4, 6, "2026-12-06 10:01", "2026-12-06 10:05", "2026-12-06 10:06", 3, None),
    (14, 5, 28, 12, 3, 3, "2026-12-12 15:05", "2026-12-13 09:20", "2026-12-13 09:25", 1, None),
    (15, 3, 3, 19, 3, 4, "2026-12-02 01:10", "2026-12-02 01:12", "2026-12-02 01:15", 1, None),
]
D["SystemAlert"] = [
    (3, 1, 37, None, "2026-12-06 00:10", "2026-12-06 09:00", 5, "Kopia nie ruszyła – serwer w aktualizacji"),
    (4, 2, 36, 10, "2026-12-10 01:08", "2026-12-10 08:30", 5, "3 błędy usuwania – blokada wierszy"),
    (5, 3, None, None, "2026-12-05 21:25", None, None, "Kolejka spraw moderatora: 6 otwartych"),
    (6, 2, 4, 11, "2026-12-09 06:06", "2026-12-09 07:00", 5, "Odpowiedź 500 od pracuj.pl"),
]
D["AIModel"] = [
    (4, 2, "model-tekstowy-b", 1),
    (5, 1, "model-tekstowy-a-mini", 1),
]
D["AIModelPrice"] = [
    (4, 4, 1.0, 4.0, 3, "2026-11-01", None, 1),
    (5, 5, 0.15, 0.6, 3, "2026-11-01", None, 1),
    (6, 3, 0, 0, 1, "2026-10-01", "2026-11-15", 0),
]
D["PromptVersion"] = [
    (5, 5, "Czyszczenie treści", "1.0", "Usuń stopki, klauzule i formatowanie…", "2026-10-01", None, 1),
    (6, 16, "Ocena opisu zgłoszenia", "1.0", "Czy opis zgłoszenia jest spójny z…", "2026-11-01", None, 1),
    (7, 21, "Teczka sprawy", "0.9", "Wypisz fakty o firmie…", "2026-11-15", "2026-11-30", 0),
]
D["AIResponseCache"] = [
    (3, 2, 4, "9b0c7d1e…11fe", "[0.012, -0.087, 0.143, …] (1536 liczb)", "2026-12-01 06:02", 2),
    (4, 1, 3, "7e44b2c0…a903", "Oś czasu: 4 zgłoszenia w 15 minut…", "2026-12-05 21:28", 0),
    (5, 5, 5, "c2a1f0e9…0b77", "Szukamy analityka danych…", "2026-12-01 06:02", 0),
    (6, 4, 6, "31dd8a4f…e5c0", "Opis spójny: odmowa po rozmowie…", "2026-12-10 18:01", 0),
    (7, 1, 2, "aa90c3d5…4410", '{"wymagania": ["SQL", "Power BI", …]}', "2026-12-01 06:03", 1),
]
D["AIUsageLog"] = [
    (4, 2, 4, 3, "2026-12-01 06:02", 820, 0, 0, 0.000016, 3),
    (5, 2, 4, 3, "2026-12-02 08:00", 0, 0, 1, 0, 3),
    (6, 1, 3, 4, "2026-12-05 21:28", 3100, 420, 0, 0.013, 3),
    (7, 5, 5, 5, "2026-12-01 06:02", 2400, 900, 0, 0.0009, 3),
    (8, 4, 6, 6, "2026-12-10 18:01", 600, 80, 0, 0.00092, 3),
    (9, 1, 2, 7, "2026-12-01 06:03", 2100, 260, 0, 0.0085, 3),
    (10, 1, 2, 7, "2026-12-02 08:01", 0, 0, 1, 0, 3),
    (11, 2, 4, 3, "2026-12-03 07:00", 0, 0, 1, 0, 3),
]
D["AIBudget"] = [
    (3, "2026-11-01", None, 40, 3),
    (4, "2026-12-01", 7, 5, 3),
    (5, "2026-12-01", 16, 3, 3),
    (6, "2027-01-01", None, 60, 3),
]
# sesje użytkowników są w organizmie 6 (UserSession 7–19)
D["AuditEntry"] = [
    (6, "2026-12-01 03:05", 3, None, 22, 1, 3, "Opublikowano wynik 88 dla DataNest S.A."),
    (7, "2026-12-06 10:15", 3, None, 22, 1, 4, "Wstrzymano publikację wyniku Transport Kowalczyk – otwarty alert 2"),
    (8, "2026-12-07 10:00", 3, 8, None, 3, 3, "Alert 2: decyzja „Uznano za zasadne”"),
    (9, "2026-12-07 10:01", 3, 8, None, 2, 38, "Zgłoszenie 24: ocena „Odrzucone”"),
    (10, "2026-12-08 09:55", 1, 10, None, None, None, "Logowanie przedstawiciela Transport Kowalczyk"),
    (11, "2026-12-08 09:50", 1, 13, None, None, None, "Nieudane logowanie: złe hasło"),
    (12, "2026-12-13 09:25", 5, None, 28, 4, 3, "Wydano kopię danych dla wniosku 3"),
    (13, "2026-12-07 10:05", 3, 8, None, 6, 35, "Wyłączono konto 35 – fałszywe konto z fali 5 grudnia"),
    (14, "2026-11-20 09:05", 6, None, 31, 6, 20, "Nadano rolę „Moderator” kontu Pawła Mazura"),
    (15, "2026-12-08 09:10", 2, 9, None, None, None, "Analityczka odczytała listę zgłoszeń z danymi użytkowników"),
    (16, "2026-11-01 00:00", 3, None, 31, 5, 1, "Ustawiono 30 dni do przypomnienia"),
]

DODATKOWE = D
