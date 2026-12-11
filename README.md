# Ghost-Job Scanner – projekt bazy danych

Projekt na przedmiot **Podstawy baz danych**: system wykrywający widmowe ogłoszenia o pracę („ghost jobs”) i zjawisko CV Harvesting. Platformy z ogłoszeniami (pracuj.pl, OLX) wpinają nasz kod i przesyłają dane przez API, a kandydaci zgłaszają wynik rekrutacji. Na tej podstawie liczymy **Trust Score** pracodawcy.

Etap obecny: **model tabel** – po uwagach prowadzącego zaczynamy od źródła danych (platformy) i każdy etap rozpisujemy na osobny „organizm”: grupę powiązanych tabel relacyjnych. Wcześniejsza mapa programów i zbiorów zostaje jako opis działania systemu.

**Zacznij tutaj:** [`web/jak_to_dziala.html`](web/jak_to_dziala.html) (otwórz w przeglądarce) albo [`docs/04-jak-to-dziala.md`](docs/04-jak-to-dziala.md) (czyta się na GitHubie). To baza od strony użytkownika nakładki – osoby, która szuka pracy i przy każdym ogłoszeniu widzi kartę firmy z Trust Score: widok główny tabel (firma, platforma, konto użytkownika, aplikacja, karta firmy), skąd jest każda informacja na karcie, jak liczymy Trust Score krok po kroku i jak płyną dane w ośmiu sytuacjach.

![Cała struktura – sześć warstw](docs/img/mapa-calosc.png)

## Co jest w repozytorium

| Ścieżka | Zawartość |
|---|---|
| `docs/01-aktorzy-i-zbiory.md` | Pełny opis: zasady, ludzie i systemy zewnętrzne, 41 programów, 50 zbiorów + 2 widoki, kolejność startu, scenariusze, „a co jeśli”, decyzje do podjęcia |
| `docs/02-jak-czytac-mape.md` | Krótkie objaśnienie mapy (np. dla prowadzącego) |
| `docs/03-kontekst-dla-claude.md` | Kontekst do wklejenia w nową rozmowę z Claude + pełna mapa |
| `docs/mapa-warstw.txt` | Mapa jako czysty tekst z identyfikatorami (np. `W3-P7`) – do wspólnego pliku z poprawkami |
| `docs/img/` | Obrazy: cała struktura, każda warstwa, DFD poziomu 1, droga zgłoszenia |
| `web/index.html` | Klikalna mapa: cała struktura → warstwa → szczegóły kafelka (otwórz w przeglądarce) |
| `web/jak_to_dziala.html` | **Jak to działa** – widok główny bazy (15 najważniejszych tabel na jednym diagramie, reszta modelu w szarych blokach; organizm 1 i liczenie Trust Score najdalej), co widzi użytkownik nakładki (karta firmy i karta ogłoszenia, skąd jest każda informacja, zapytania SQL z wynikami), jak liczymy Trust Score (6 sygnałów, punkty, wagi, brakujące sygnały, pewność i próg 0,6, odznaka, wszystkie wyniki z przykładów, kalkulator) i przepływ danych w ośmiu sytuacjach: nowy portal, nowy użytkownik, karta firmy przy ogłoszeniu, aplikacja i przypomnienie po 30 dniach, comiesięczne liczenie wyniku, fala fałszywych zgłoszeń, odwołanie firmy, wniosek RODO |
| `docs/04-jak-to-dziala.md` | To samo w skrócie, z diagramem widoku głównego (Mermaid – GitHub go rysuje) |
| `web/organizmy.html` | **Model tabel**: 10 organizmów (178 tabel) – od platformy źródłowej przez Trust Score do moderacji, RODO, zaplecza i dziennika audytu – diagramy jak w Data Modeler, opisy kolumn, szacunek liczby wierszy, przykład na danych przy każdej tabeli, warianty, pytania do prowadzącego, SQL, lista zmian po uwagach prowadzącego. Widok **Przepływ** (`organizmy.html#przeplyw`): droga danych w 23 krokach – który program działa, co czyta, które tabele zapisuje (każda z zadaniem w jednym zdaniu) i co przekazuje dalej. Widok **Opisy** (`organizmy.html#opisy`): każdy organizm opisany prostym językiem i krótko dla technicznych – do czytania i druku |
| `sql/organizmy/` | Skrypty Oracle: jeden plik na organizm (`01_…` – `10_…`), połączenia między organizmami (`99_…`), `usun_wszystkie_tabele.sql`, `przyklady_danych.sql` (wiersze z przykładów na stronie) i `przyklady_do_druku.sql` (dodatkowe wiersze ze ściągawek, po `przyklady_danych.sql`); w `data_modeler/` te same tabele bez przykładowych wierszy – do importu w Data Modeler; w `dbdiagram/` ten sam model w języku DBML – do wklejenia na dbdiagram.io (`00_widok_glowny.dbml` – 15 najważniejszych tabel, `wszystkie_organizmy.dbml` – całość; kolor nagłówka = organizm) |
| `druk/` | **Ściągawki do druku**: `organizm_NN_A4.pdf` – każdy organizm na 2 stronach A4 (obustronnie; organizmy 8 i 10 – na 3), każda tabela z wszystkimi kolumnami i wieloma przykładowymi wierszami (karta firmy i karta ogłoszenia – na całą szerokość kartki), linie kluczy obcych; każdy organizm ma swój kolor (nagłówek tabeli, linie), tabela z innego organizmu to ramka w kolorze tamtego organizmu, tabela z drugiej strony – przerywana ramka, kolor wiersza = firma, której dotyczy; `wszystkie_organizmy_A4.pdf` – wszystkie naraz. Drukować w skali 100%. Generator: `python narzedzia/gen_druk.py` (`--rysuj` – tylko kartki z zapisanych planów) |
| `narzedzia/` | Źródło treści (`data.py`, `organizmy.py`, `opisy_organizmow.py`, `przyklady.py`) i generatory stron, rysunków oraz SQL |

## Model tabel – organizmy

Strona `web/organizmy.html` (link jest też na górze mapy warstw). Każdy organizm odpowiada na dwa pytania:

1. **Co to jest w szerszym kontekście?** – np. platforma to każde źródło ofert pracy, nie tylko portal.
2. **Jakie mogą być warianty?** – każdy wariant, który się powtarza albo zmienia, dostaje własną tabelę: słownik (np. `PlatformType`), tabelę łączącą wiele do wielu (np. `PlatformMarket`) albo historię / przypisanie w czasie (np. `PartnerAgreement`, `PlatformMarket`).

Konwencja jak na schemacie z zajęć: tabele po angielsku w PascalCase (`SourcePlatform`), klucz główny `<Tabela>Key` typu `NUMBER`, klucz obcy nazywa się tak samo jak klucz, do którego prowadzi. W bazie nazwa tabeli zaczyna się od `ORG` i numeru organizmu, np. `ORG01_SourcePlatform`, `ORG04_JobPosting` – dzięki temu tabele jednego organizmu stoją na liście obok siebie, a wpisanie `ORG04_` w wyszukiwarkę tabel (Database Actions → Navigator) pokazuje tylko organizm 4. Kolumny i klucze zostają bez przedrostka (`SourcePlatformKey`); przedrostki wyłącza `PRZEDROSTEK_TABEL = False` w `narzedzia/organizmy.py`. Każdy organizm ma klucze obce między wszystkimi swoimi tabelami. Tabela z innego organizmu jest na diagramie szarą ramką, a klucze obce między organizmami są w osobnym pliku `sql/organizmy/99_polaczenia_miedzy_organizmami.sql`.

| Etap | Organizmy |
|---|---|
| A. Źródło danych | 1 Źródło danych: platforma, API i endpointy · 2 Odbiór danych i konto firmy |
| B. Firma | 3 Firma z rejestrów i powiązanie kont |
| C. Ogłoszenie | 4 Ogłoszenie i warunki pracy · 5 Treść, wymagania, historia i powtórki ogłoszeń |
| D. Użytkownik nakładki i zgłoszenia | 6 Użytkownik nakładki, aplikacje i odpowiedzi firm · 7 Weryfikacja zgłoszeń i nadużycia |
| E. Ocena firmy | 8 Trust Score, karta firmy i publikacja |
| F. Obsługa i zaplecze systemu | 9 Role, moderacja i RODO · 10 Zaplecze: programy, AI i audyt |

Cała mapa warstw jest rozpisana: zbiory warstw 5 i 6 (odwołania i decyzje moderatorów, wnioski RODO, odznaka i raporty, parametry, harmonogram i kolejka zleceń, pamięć i koszty AI, dziennik audytu) mają tabele w organizmach 8–10. Nowe pojęcie w tych organizmach to **łuk**: kilka kluczy obcych, z których wypełniony jest dokładnie jeden (np. sprawa moderatora dotyczy odwołania albo alertu) – pilnuje tego CHECK.

### Zmiany po uwagach prowadzącego (omówienie projektu przychodni)

Pełna lista z tabelami, których dotyczy: `web/organizmy.html#opisy/wnioski`.

1. **Klucz bez znaczenia, kod urzędowy osobno** – kluczem jest zawsze numer `<Tabela>Key`; kody (forma prawna z REGON, np. `099`, województwo i miejscowość z TERYT, kraj, waluta, PKD, kod HTTP) są osobnymi kolumnami tekstowymi z warunkiem na format, bo mogą zaczynać się od zera.
2. **Rozmiar klucza z szacunku liczby wierszy** – przy każdej tabeli jest szacunek, a z niego `NUMBER(n)` (np. do 20 wariantów → `NUMBER(2)`, do miliarda dostaw → `NUMBER(10)`).
3. **Relacje jak w życiu** – platforma bywa kilku rodzajów naraz, ogłoszenie ma kilka poziomów i trybów pracy: tabele łączące zamiast jednej kolumny (`PlatformClassification`, `PostingSeniority`, `PostingWorkMode`).
4. **Przypisanie w czasie zamiast usuwania** – `ValidFrom`, `ValidTo` i flaga `IsCurrent`; „jeden aktualny wiersz” pilnuje unikalny indeks warunkowy (`…_UX`).
5. **Flagi 0/1** – `NUMBER(1)` z warunkiem `IN (0, 1)`.
6. **Wybór z listy zamiast wpisywania** – nowe słowniki: `Region`, `PKDClassification`, `SimilarityMethod`, `VerdictRuleSet`, `MeasureUnit`.
7. **Użytkownicy i role** – organizm 9: konta, role z listy, role przypisane w czasie, przedstawiciele firm; decyzje moderatorów mają autora.
8. **Spójne nazwy** – po angielsku, w liczbie pojedynczej.

### Druga runda uwag: czytelność

Prowadzący: baza jest nieczytelna – nie widać, co dostaje osoba korzystająca z nakładki, gdzie są firmy i jak łączą się z platformami, a do wielu informacji trzeba iść długo po kluczach obcych. Zmiany:

1. **Widok główny** – 15 tabel z perspektywy użytkownika nakładki na jednym diagramie: konto, zgody, logowania, aplikacja, przypomnienie, zgłoszenie, ogłoszenie, konto firmy na platformie, firma, platforma, karty i Trust Score. Reszta modelu to szare bloki; technika API (organizm 1) i liczenie Trust Score są najdalej, na dole (`web/jak_to_dziala.html`, `sql/organizmy/dbdiagram/00_widok_glowny.dbml`).
2. **Firma ↔ platforma wprost** – konto firmy na platformie (`EmployerAccount`) ma kolumnę `EmployerKey`: firma ← konto → platforma to dwa kroki. Historia i dowody powiązań zostają w `AccountEmployerLink` (organizm 3).
3. **Tabele zbiorcze** – `EmployerScoreCard` (karta firmy: 23 kolumny – wynik, odznaka, pewność, status w rejestrze, liczba platform, ogłoszeń, aplikacji, odpowiedzi, ciszy, zatrudnień…) i `PostingCard` (karta ogłoszenia). Nakładka czyta jeden wiersz zamiast kilkunastu tabel; program przelicza karty co noc z tabel szczegółowych.
4. **Użytkownik nakładki z danymi zamiast pseudonimu** – konto `AppUser` (imię, nazwisko, e-mail jako login, skrót hasła), logowania `UserSession`, zgody `Consent`. Platforma potwierdza aplikację skrótem e-maila (`candidate_email_hash`), a nie danymi osoby. Ta sama tabela kont obsługuje personel i przedstawicieli firm – różnią się rolą (organizm 9).
5. **Przypomnienie po 30 dniach** – `Reminder.PlannedAt` = dzień aplikacji + 30 dni (ustawienie w organizmie 10), `SentAt`, `AnsweredAt`; odpowiedź użytkownika to `RecruitmentReport` z liczbą dni od aplikacji.
6. **Trust Score wyjaśniony** – wzór na punkty w `SignalType.PointsFormula`, punkty w `SignalValue.PointsValue`, w `TrustScore` liczba aplikacji, ogłoszeń i sygnałów, z których wyszła pewność. Każdy wynik z przykładów da się przeliczyć jednym zapytaniem SQL – jest na stronie, razem z kalkulatorem. Wzór w kodzie: `narzedzia/trust_score.py`.
7. **Nowe nazwy organizmów** 6, 8 i 9 (tabela wyżej).

### Diagram na dbdiagram.io

Wklej zawartość `sql/organizmy/dbdiagram/00_widok_glowny.dbml` (najważniejsze tabele) albo `wszystkie_organizmy.dbml` (cały model) na https://dbdiagram.io. Kolor nagłówka tabeli = organizm. DBML nie ma zapisu położenia tabel – dbdiagram układa je sam, a przesunięte ręcznie zapamiętuje. W pełnym pliku technika API (organizm 1) i liczenie Trust Score są na końcu i mają szare nagłówki, więc łatwo je odsunąć na bok.

**Opisy organizmów** – widok „Opisy” na stronie (`web/organizmy.html#opisy`) i blok „Opis organizmu” w każdym organizmie. Każdy organizm jest opisany dwa razy: *dla każdego* (o czym jest, przykład, każda tabela prostym językiem; przez wszystkie organizmy idzie jeden zmyślony przykład firmy „Przykład Logistyka”) i *dla technicznych* (relacje, decyzje projektowe i ich skutki, czego baza jeszcze nie pilnuje, zależności między organizmami). Teksty są w `narzedzia/opisy_organizmow.py`; relacje i liczby generator wylicza sam. Pod opisem każdej tabeli jest **przykład na danych**: mała tabelka z wierszami i wyjaśnienie, co z nich wynika. Wszystkie przykłady to jeden spójny zestaw (`narzedzia/przyklady.py`) – ta sama firma, ogłoszenie i kandydat we wszystkich organizmach, a numer klucza obcego ma obok podpis, np. `1 (pracuj.pl)`. Zestaw jest też w `sql/organizmy/przyklady_danych.sql` i został wstawiony do testowej bazy Oracle razem ze wszystkimi kluczami i warunkami (bez błędów).

Wszystkie skrypty z `sql/organizmy/` zostały uruchomione w testowej bazie Oracle AI Database 26ai: 178 tabel, 237 kluczy obcych razem z plikiem 99 (żaden nie prowadzi do tej samej tabeli), 175 warunków CHECK, 33 indeksy „jeden aktualny” i 1606 wierszy (432 startowe, 387 z przykładów na stronie, 787 ze ściągawek), bez błędów; 122 testy sprawdzają, że baza odrzuca złe dane, np. drugi aktualny etap umowy, flagę 2, e-mail bez małpy, przypomnienie wysłane przed terminem albo sprawę moderatora bez obiektu. Zapytania SQL ze strony „Jak to działa” dają w bazie te same wyniki co na stronie, a każdy zapisany Trust Score zgadza się z punktami i wagami. Kolejność wgrywania: pliki 01–10, potem 99 (klucze między organizmami), potem `przyklady_danych.sql`, a na końcu – jeśli chcesz dane ze ściągawek – `przyklady_do_druku.sql`. Można je uruchomić w SQL Developer (VS Code albo przeglądarka).

### Diagram w Oracle Data Modeler (jak na zajęciach)

- **W przeglądarce, bez instalowania:** Database Actions → Launchpad → zakładka *Development* → *Data Modeler* → w zakładce *Diagrams* kliknij *New Diagram* → w zakładce *Navigator* wybierz tabele i wpisz `ORG01_` → przeciągnij tabele na diagram albo prawy klik → *Add Object with dependencies to Diagram*. Linie między tabelami pojawią się same, bo klucze obce są w bazie. Diagramy zapisują się w bazie (przy pierwszym użyciu Data Modeler zakłada tabelę `OSDDMW_DIAGRAMS`), więc cały zespół widzi te same.
- **W programie Oracle SQL Developer Data Modeler:** *File → Import → DDL File* → `+` → plik z `sql/organizmy/data_modeler/` (np. `01_zrodlo_danych_platforma_api_i_endpointy.sql`) → OK. Jeśli tabele nachodzą na siebie: prawy klik na tle diagramu → *Auto Layout*. `wszystkie_organizmy.sql` daje cały model naraz, razem z kluczami między organizmami. Pliki w `data_modeler/` nie mają przykładowych wierszy ani indeksów „jeden aktualny”.

Kroki według dokumentacji Oracle – w samym programie ich jeszcze nie sprawdziliśmy.

## Warstwy

| Warstwa | Dział | Obraz |
|---|---|---|
| 1 | Dział Firm – z kont na platformach powstaje sprawdzona lista firm | [warstwa-1.png](docs/img/warstwa-1.png) |
| 2 | Dział Ogłoszeń – porównywanie ogłoszeń z poprzednimi | [warstwa-2.png](docs/img/warstwa-2.png) |
| 3 | Dział Zgłoszeń – zgłoszenie liczy się po czterech sprawdzeniach | [warstwa-3.png](docs/img/warstwa-3.png) |
| 4 | Dział Analiz – Trust Score | [warstwa-4.png](docs/img/warstwa-4.png) |
| 5 | Biuro Obsługi – kontakt z kandydatem, firmą, moderatorem, IOD | [warstwa-5.png](docs/img/warstwa-5.png) |
| 6 | Zaplecze – parametry, czas, koszty AI, audyt | [warstwa-6.png](docs/img/warstwa-6.png) |

## Nazwy programów

Każdy program ma nazwę, która mówi, co robi (wzór: *kto + co*). Taki sam jest jego klucz w kodzie i w adresie strony, np. `laczyciel-kont`, `trener-ai`, `uruchamiacz-zadan`. Dawne nazwy (metafory zawodów) i ich odpowiedniki:

| Dawna nazwa | Obecna nazwa |
|---|---|
| Rejestrator kont firm | Importer kont firm |
| Urzędnik rejestrowy | Weryfikator firm w rejestrach |
| Porządkowy | Łączyciel kont z platform |
| Przyjmujący ogłoszenia | Importer ogłoszeń |
| Redaktor | Czyściciel treści ogłoszeń |
| Analityk wymagań | Ekstraktor wymagań z ogłoszeń |
| Wektoryzator | Zamieniacz ogłoszeń na wektory |
| Detektyw podobieństw | Wyszukiwacz podobnych ogłoszeń |
| Kronikarz | Grupowacz ogłoszeń w rodziny |
| Kancelaria | Przyjmowacz zgłoszeń kandydatów |
| Bramkarz | Odsiewacz botów |
| Rejestrator aplikacji | Importer logu aplikacji |
| Sprawdzacz aplikacji | Weryfikator złożenia aplikacji |
| Daktyloskop | Porównywacz odcisków urządzeń |
| Analityk nadużyć | Wykrywacz kampanii zgłoszeń |
| Kierownik zgłoszeń | Oceniacz wiarygodności zgłoszeń |
| Sekretarka | Wysyłacz przypomnień |
| Notariusz zgód | Rejestrator zgód kandydatów |
| Statystyk | Wyliczacz sygnałów o firmach |
| Sędzia | Wystawiacz Trust Score |
| Asystent śledczy | Kompletowacz teczek spraw |
| Rzecznik | Publikator Trust Score |
| Bibliotekarz | Zbieracz danych treningowych |
| Trener | Trener sztucznej inteligencji |
| Informator | Wyświetlacz odznak zaufania |
| Okienko dla firm | Przyjmowacz odwołań firm |
| Biurko moderatora | Zapisywacz decyzji moderatora |
| Urzędnik RODO | Realizator wniosków RODO |
| Rzecznik prasowy | Generator raportów publicznych |
| Portier (Brama API) | Kontroler kluczy API (Brama API) |
| Biuro administratora | Edytor ustawień systemu |
| Zegar | Uruchamiacz zadań cyklicznych |
| Strażnik | Obserwator stanu systemu |
| Łącznik z AI | Pośrednik zapytań do AI |
| Protokolant | Zapisywacz dziennika audytu |
| Sprzątacz | Usuwacz przeterminowanych danych |
| Archiwista | Twórca kopii zapasowych |

## Najważniejsze zasady

1. Program = osoba = konto w bazie z uprawnieniami.
2. Jeden zbiór – jeden właściciel (jedyny wyjątek: `task_queue`).
3. Zbiory wyliczane to widoki albo zapisy z wersją algorytmu, nie kopie.
4. Każdy zbiór da się prześledzić do korzenia: system zewnętrzny, człowiek, personel albo zegar.
5. Nie przechowujemy CV. Użytkownik nakładki ma konto z imieniem, nazwiskiem i e-mailem (organizm 6), więc obsługujemy wnioski RODO (organizm 9); hasło zapisujemy tylko jako skrót, a zamiast adresu IP – skrót przeglądarki i adresu. (Mapa warstw i `docs/01`–`03` opisują wcześniejszą wersję, w której znaliśmy tylko pseudonim od platformy.)

## Jak zmieniać treść

Treść kafelków jest w `narzedzia/data.py`, długie opisy „Rola” źródeł i programów w `narzedzia/roles.py` (powiązania czyta/zapisuje w `narzedzia/gen_html.py`). Organizmy tabel są w `narzedzia/organizmy.py` – tam nanosimy poprawki prowadzącego (tabela, kolumna, typ, klucz obcy, miejsce na diagramie). Generator sam pilnuje spójności: klucz obcy musi wskazywać istniejącą tabelę, a jego typ jest brany z klucza głównego tej tabeli. Po zmianie:

```bash
python narzedzia/build_web.py      # odświeża web/index.html, web/organizmy.html, web/jak_to_dziala.html, docs/04 i sql/organizmy/
python narzedzia/gen_diagramy.py   # DFD poziomu 1 i droga zgłoszenia (narzedzia/diagramy.html)
node narzedzia/render_img.js       # zapisuje obrazy w docs/img/ (wymaga playwright)
```

`narzedzia/gen_layer.py` generował rysunki warstw do dokumentu w Claude Docs (ma w sobie identyfikatory tamtego dokumentu).

## Poprawki od prowadzącego

Zapisujcie je z identyfikatorem elementu z `docs/mapa-warstw.txt`, np. `W3-Z2: dodać pole X`.

- [ ] …
