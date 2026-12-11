"""Podział na 10 organizmów: każdy nowy organizm łączy kolejne dawne organizmy (z czasu, gdy było ich 23).

Po dwa organizmy na osobę w pięcioosobowym zespole. Dawne organizmy zostają w organizmy.py jako części – z nich
generator składa nowe (tabele, diagram, warianty, pytania), a opisy_organizmow.py – ich opisy.
(nowy numer, tytuł, krótki opis, dawne organizmy, układ diagramu: "poziomo" albo "pionowo")
"""

GRUPY = [
    (1, "Źródło danych: platforma, API i endpointy",
     "Skąd i jak przychodzą dane: platforma, jej kanały API, wersje i endpointy – aż do pojedynczego pola w odpowiedzi.",
     (1,), "poziomo"),
    (2, "Odbiór danych i konto firmy",
     "Każda dostawa danych z surowymi rekordami i błędami oraz konto firmy na platformie z historią jego danych.",
     (4, 5), "poziomo"),
    (3, "Firma z rejestrów i powiązanie kont",
     "Prawdziwa firma z rejestrów publicznych i to, które konta na platformach do niej należą.",
     (6, 7), "poziomo"),
    (4, "Ogłoszenie i warunki pracy",
     "Ogłoszenie z poziomami, trybami i miejscami pracy oraz widełki wynagrodzenia i benefity.",
     (8, 9), "poziomo"),
    (5, "Treść, wymagania, historia i powtórki ogłoszeń",
     "Wymagania i obowiązki, wersje treści i zdarzenia ogłoszenia, podobne ogłoszenia i ich rodziny.",
     (10, 11, 12), "poziomo"),
    (6, "Użytkownik nakładki, aplikacje i odpowiedzi firm",
     "Konto osoby szukającej pracy (imię, nazwisko, e-mail), logowania i zgody, jej aplikacje, przypomnienia e-mailem "
     "i zgłoszenia, czy firma odpowiedziała.",
     (13, 14), "poziomo"),
    (7, "Weryfikacja zgłoszeń i nadużycia",
     "Cztery sprawdzenia każdego zgłoszenia, ocena z wagą i wykrywanie fal fałszywych zgłoszeń.",
     (15, 16), "poziomo"),
    (8, "Trust Score, karta firmy i publikacja",
     "Sygnały o firmie z punktami, Trust Score z powodami, publikacja wyniku, karta firmy i karta ogłoszenia (to widzi "
     "użytkownik nakładki), odznaka przy ofercie i raporty publiczne.",
     (17, 18, 22), "poziomo"),
    (9, "Role, moderacja i RODO",
     "Role kont i przedstawiciele firm, odwołania firm z decyzjami moderatorów oraz wnioski RODO użytkowników.",
     (19, 20, 21), "poziomo"),
    (10, "Zaplecze: programy, AI i audyt",
     "Programy z ustawieniami, harmonogramem i kolejką zleceń, zapytania do AI z kosztami i dziennik audytu.",
     (23, 24, 25), "poziomo"),
]

# dawny numer organizmu → nowy
NOWY_NUMER = {stary: nr for nr, _, _, stare, _ in GRUPY for stary in stare}
