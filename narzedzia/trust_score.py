"""Wzór Trust Score – jedno źródło prawdy dla przykładów, sprawdzania danych i strony „Jak to działa”.

Krok 1. Dla firmy liczymy 6 sygnałów (SignalValue): wartości z ostatnich 12 miesięcy.
Krok 2. Każdą wartość zamieniamy na punkty od 0 do 100 (wzór w SignalType.PointsFormula).
Krok 3. Trust Score = suma (punkty × waga) – wagi są w ScoringWeight i sumują się do 1.
        Gdy sygnału brakuje (np. firma nie ma jeszcze aplikacji), pomijamy go, a wagi pozostałych dzielimy przez ich sumę.
Krok 4. Pewność (od 0 do 1) mówi, na ilu danych opiera się wynik.
Krok 5. Wynik pokazujemy tylko, gdy pewność ≥ 0,6 (SystemParameter „Próg pewności do publikacji wyniku”);
        inaczej użytkownik widzi „za mało danych”. Odznaka wynika z przedziału wyniku (BadgeLevel).
"""
import math

# numer sygnału (SignalTypeKey) → (nazwa, waga w metodzie 1.0, wzór na punkty – tekst, funkcja)
SYGNALY = {
    1: ("Odsetek ogłoszeń będących powtórkami", 0.25, "100 − 2 × wartość", lambda v: 100 - 2 * v),
    2: ("Średnia liczba publikacji jednego stanowiska", 0.15, "100 − 25 × (wartość − 1)", lambda v: 100 - 25 * (v - 1)),
    3: ("Zatrudnienia na 100 aplikacji", 0.20, "25 × wartość", lambda v: 25 * v),
    4: ("Zgłoszenia ciszy na 100 aplikacji", 0.20, "100 − wartość", lambda v: 100 - v),
    5: ("Odsetek ogłoszeń z widełkami", 0.10, "wartość", lambda v: v),
    6: ("Wiek firmy w rejestrze (dni)", 0.10, "wartość / 3650 × 100", lambda v: v / 3650 * 100),
}
WAGI = {k: w for k, (_, w, _, _) in SYGNALY.items()}
PROG_PUBLIKACJI = 0.6
# pewność = 0,5 × min(1, aplikacje / 600) + 0,3 × min(1, ogłoszenia / 40) + 0,2 × (sygnały / 6)
PEWNOSC_APLIKACJE, PEWNOSC_OGLOSZENIA = 600, 40
ODZNAKI = [(1, "Wysokie zaufanie", 70, 100), (2, "Średnie zaufanie", 40, 69), (3, "Niskie zaufanie", 0, 39)]
ZA_MALO_DANYCH = 4


def zaokr(x, n=0):
    """Zaokrąglenie „szkolne” (0,5 w górę) – takie, jak liczy Oracle ROUND."""
    m = 10 ** n
    return math.floor(x * m + 0.5) / m if n else int(math.floor(x + 0.5))


def punkty(sygnal, wartosc):
    """Punkty od 0 do 100 dla jednej wartości sygnału."""
    return zaokr(min(100.0, max(0.0, SYGNALY[sygnal][3](wartosc))), 2)


def wynik(wartosci):
    """wartosci: {numer sygnału: wartość albo None}. Zwraca (Trust Score, [(sygnał, wartość, punkty, waga, wkład)])."""
    dostepne = {s: v for s, v in wartosci.items() if v is not None}
    suma_wag = sum(WAGI[s] for s in dostepne)
    rozpis = []
    for s in sorted(dostepne):
        p = punkty(s, dostepne[s])
        waga = WAGI[s] / suma_wag
        rozpis.append((s, dostepne[s], p, round(waga, 4), p * waga))
    return zaokr(sum(r[4] for r in rozpis)), rozpis


def pewnosc(aplikacje, ogloszenia, sygnaly):
    return zaokr(0.5 * min(1, aplikacje / PEWNOSC_APLIKACJE) + 0.3 * min(1, ogloszenia / PEWNOSC_OGLOSZENIA)
                 + 0.2 * sygnaly / 6, 2)


def odznaka(wynik_, pewnosc_):
    """Poziom odznaki (BadgeLevelKey): wysoki / średni / niski albo „za mało danych”."""
    if wynik_ is None or pewnosc_ < PROG_PUBLIKACJI:
        return ZA_MALO_DANYCH
    return next(k for k, _, lo, hi in ODZNAKI if lo <= wynik_ <= hi)
