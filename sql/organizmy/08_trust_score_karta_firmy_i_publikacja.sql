-- Organizm 8: Trust Score, karta firmy i publikacja
-- Sygnały o firmie z punktami, Trust Score z powodami, publikacja wyniku, karta firmy i karta ogłoszenia (to widzi użytkownik nakładki), odznaka przy ofercie i raporty publiczne.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.

CREATE TABLE ORG08_SignalGroup (
    SignalGroupKey   NUMBER(2)     NOT NULL,
    SignalGroupName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG08_SignalSnapshot (
    SignalSnapshotKey  NUMBER(10)  NOT NULL,
    EmployerKey        NUMBER(7)   NOT NULL,
    SnapshotDate       DATE        NOT NULL
);

CREATE TABLE ORG08_SignalValue (
    SignalValueKey      NUMBER(11)    NOT NULL,
    SignalSnapshotKey   NUMBER(10)    NOT NULL,
    SignalTypeKey       NUMBER(3)     NOT NULL,
    SignalNumericValue  NUMBER(12,4)  NOT NULL,
    BasedOnCount        NUMBER(7),
    PointsValue         NUMBER(5,2)   NOT NULL
);

CREATE TABLE ORG08_SignalType (
    SignalTypeKey      NUMBER(3)      NOT NULL,
    SignalTypeName     VARCHAR2(80)   NOT NULL,
    SignalGroupKey     NUMBER(2)      NOT NULL,
    MeasureUnitKey     NUMBER(2)      NOT NULL,
    HigherIsBetter     NUMBER(1)      NOT NULL,
    SignalDescription  VARCHAR2(300),
    PointsFormula      VARCHAR2(120)  NOT NULL
);

CREATE TABLE ORG08_MeasureUnit (
    MeasureUnitKey     NUMBER(2)     NOT NULL,
    MeasureUnitName    VARCHAR2(40)  NOT NULL,
    MeasureUnitSymbol  VARCHAR2(10)
);

CREATE TABLE ORG08_ScoringMethodType (
    ScoringMethodTypeKey   NUMBER(1)     NOT NULL,
    ScoringMethodTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG08_ScoringMethod (
    ScoringMethodKey      NUMBER(3)     NOT NULL,
    ScoringMethodTypeKey  NUMBER(1)     NOT NULL,
    MethodVersion         VARCHAR2(20)  NOT NULL,
    ValidFrom             DATE          NOT NULL,
    ValidTo               DATE,
    IsCurrent             NUMBER(1)     NOT NULL
);

CREATE TABLE ORG08_ScoringWeight (
    ScoringWeightKey  NUMBER(5)    NOT NULL,
    ScoringMethodKey  NUMBER(3)    NOT NULL,
    SignalTypeKey     NUMBER(3)    NOT NULL,
    WeightValue       NUMBER(5,3)  NOT NULL
);

CREATE TABLE ORG08_TrustScore (
    TrustScoreKey         NUMBER(10)   NOT NULL,
    SignalSnapshotKey     NUMBER(10)   NOT NULL,
    ScoringMethodKey      NUMBER(3)    NOT NULL,
    ScoreValue            NUMBER(3)    NOT NULL,
    ScoreConfidence       NUMBER(3,2)  NOT NULL,
    ApplicationCountUsed  NUMBER(8)    NOT NULL,
    PostingCountUsed      NUMBER(7)    NOT NULL,
    SignalCountUsed       NUMBER(2)    NOT NULL,
    CalculatedAt          TIMESTAMP    NOT NULL
);

CREATE TABLE ORG08_ScoreReason (
    ScoreReasonKey  NUMBER(10)     NOT NULL,
    TrustScoreKey   NUMBER(10)     NOT NULL,
    SignalTypeKey   NUMBER(3)      NOT NULL,
    ReasonRank      NUMBER(1)      NOT NULL,
    ReasonText      VARCHAR2(300)  NOT NULL
);

CREATE TABLE ORG08_PublishedScore (
    PublishedScoreKey     NUMBER(9)   NOT NULL,
    EmployerKey           NUMBER(7)   NOT NULL,
    TrustScoreKey         NUMBER(10)  NOT NULL,
    PublicationStatusKey  NUMBER(2)   NOT NULL,
    PublishedFrom         TIMESTAMP   NOT NULL,
    PublishedTo           TIMESTAMP,
    IsCurrent             NUMBER(1)   NOT NULL
);

CREATE TABLE ORG08_PublicationStatus (
    PublicationStatusKey   NUMBER(2)     NOT NULL,
    PublicationStatusName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG08_EmployerScoreCard (
    EmployerScoreCardKey     NUMBER(7)      NOT NULL,
    EmployerKey              NUMBER(7)      NOT NULL,
    DisplayName              VARCHAR2(250)  NOT NULL,
    NIP                      VARCHAR2(10),
    RegistryStatusKey        NUMBER(2)      NOT NULL,
    PublishedScoreKey        NUMBER(9),
    TrustScoreValue          NUMBER(3),
    ScoreConfidence          NUMBER(3,2),
    BadgeLevelKey            NUMBER(1)      NOT NULL,
    PlatformCount            NUMBER(3)      NOT NULL,
    ActivePostingCount       NUMBER(6)      NOT NULL,
    PostingCount12M          NUMBER(7)      NOT NULL,
    RepostPercent            NUMBER(5,2)    NOT NULL,
    SalaryRangePercent       NUMBER(5,2)    NOT NULL,
    TrackedApplicationCount  NUMBER(8)      NOT NULL,
    ResponseCount            NUMBER(8)      NOT NULL,
    ResponseRatePercent      NUMBER(5,2),
    MedianDaysToResponse     NUMBER(4),
    SilenceCount             NUMBER(8)      NOT NULL,
    RejectionCount           NUMBER(8)      NOT NULL,
    HireCount                NUMBER(8)      NOT NULL,
    LastReportAt             TIMESTAMP,
    CardUpdatedAt            TIMESTAMP      NOT NULL
);

CREATE TABLE ORG08_PostingCard (
    PostingCardKey           NUMBER(9)  NOT NULL,
    JobPostingKey            NUMBER(9)  NOT NULL,
    EmployerKey              NUMBER(7),
    SourcePlatformKey        NUMBER(4)  NOT NULL,
    PostingFamilyKey         NUMBER(8),
    PublicationCount         NUMBER(4)  NOT NULL,
    FirstPublishedDate       DATE       NOT NULL,
    DaysVisible              NUMBER(5)  NOT NULL,
    HasSalaryRange           NUMBER(1)  NOT NULL,
    TrackedApplicationCount  NUMBER(7)  NOT NULL,
    ResponseCount            NUMBER(7)  NOT NULL,
    SilenceCount             NUMBER(7)  NOT NULL,
    BadgeLevelKey            NUMBER(1)  NOT NULL,
    CardUpdatedAt            TIMESTAMP  NOT NULL
);

CREATE TABLE ORG08_BadgeLevel (
    BadgeLevelKey   NUMBER(1)     NOT NULL,
    BadgeLevelName  VARCHAR2(40)  NOT NULL,
    MinScore        NUMBER(3),
    MaxScore        NUMBER(3)
);

CREATE TABLE ORG08_BadgeViewDaily (
    BadgeViewDailyKey  NUMBER(11)  NOT NULL,
    JobPostingKey      NUMBER(9)   NOT NULL,
    BadgeLevelKey      NUMBER(1)   NOT NULL,
    ViewDate           DATE        NOT NULL,
    ViewCount          NUMBER(9)   NOT NULL,
    DetailsClickCount  NUMBER(9)   NOT NULL
);

CREATE TABLE ORG08_PublicReportType (
    PublicReportTypeKey   NUMBER(2)     NOT NULL,
    PublicReportTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG08_PublicReport (
    PublicReportKey      NUMBER(5)      NOT NULL,
    PublicReportTypeKey  NUMBER(2)      NOT NULL,
    ReportTitle          VARCHAR2(200)  NOT NULL,
    PeriodFrom           DATE           NOT NULL,
    PeriodTo             DATE           NOT NULL,
    PKDCodeKey           NUMBER(4),
    RegionKey            NUMBER(3)
);

CREATE TABLE ORG08_PublicReportVersion (
    PublicReportVersionKey  NUMBER(5)      NOT NULL,
    PublicReportKey         NUMBER(5)      NOT NULL,
    VersionNumber           NUMBER(2)      NOT NULL,
    PublishedAt             TIMESTAMP      NOT NULL,
    DocumentURL             VARCHAR2(300)  NOT NULL,
    AppUserKey              NUMBER(8)      NOT NULL,
    IsCurrent               NUMBER(1)      NOT NULL
);

CREATE TABLE ORG08_ReportFigure (
    ReportFigureKey         NUMBER(7)     NOT NULL,
    PublicReportVersionKey  NUMBER(5)     NOT NULL,
    SignalTypeKey           NUMBER(3)     NOT NULL,
    FigureValue             NUMBER(12,4)  NOT NULL,
    EmployerCount           NUMBER(7)     NOT NULL
);

COMMENT ON TABLE ORG08_SignalGroup IS 'Grupa sygnałów.';
COMMENT ON COLUMN ORG08_SignalGroup.SignalGroupKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_SignalGroup.SignalGroupName IS 'Nazwa grupy';

COMMENT ON TABLE ORG08_SignalSnapshot IS 'Stan sygnałów jednej firmy na dany dzień.';
COMMENT ON COLUMN ORG08_SignalSnapshot.SignalSnapshotKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_SignalSnapshot.EmployerKey IS 'Firma';
COMMENT ON COLUMN ORG08_SignalSnapshot.SnapshotDate IS 'Na jaki dzień';

COMMENT ON TABLE ORG08_SignalValue IS 'Wartość jednego sygnału w jednym stanie.';
COMMENT ON COLUMN ORG08_SignalValue.SignalValueKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_SignalValue.SignalSnapshotKey IS 'Stan na dany dzień';
COMMENT ON COLUMN ORG08_SignalValue.SignalTypeKey IS 'Rodzaj sygnału';
COMMENT ON COLUMN ORG08_SignalValue.SignalNumericValue IS 'Wartość';
COMMENT ON COLUMN ORG08_SignalValue.BasedOnCount IS 'Na ilu danych opiera się wartość';
COMMENT ON COLUMN ORG08_SignalValue.PointsValue IS 'Punkty od 0 do 100 – wartość przeliczona wzorem z SignalType';

COMMENT ON TABLE ORG08_SignalType IS 'Rodzaj sygnału z jednostką i kierunkiem.';
COMMENT ON COLUMN ORG08_SignalType.SignalTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_SignalType.SignalTypeName IS 'Nazwa sygnału';
COMMENT ON COLUMN ORG08_SignalType.SignalGroupKey IS 'Grupa';
COMMENT ON COLUMN ORG08_SignalType.MeasureUnitKey IS 'Jednostka';
COMMENT ON COLUMN ORG08_SignalType.HigherIsBetter IS '1 = im więcej, tym lepiej dla firmy';
COMMENT ON COLUMN ORG08_SignalType.SignalDescription IS 'Jak liczymy wartość';
COMMENT ON COLUMN ORG08_SignalType.PointsFormula IS 'Jak zamieniamy wartość na punkty od 0 do 100';

COMMENT ON TABLE ORG08_MeasureUnit IS 'Jednostka sygnału – wybierana z listy, a nie wpisywana.';
COMMENT ON COLUMN ORG08_MeasureUnit.MeasureUnitKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_MeasureUnit.MeasureUnitName IS 'Nazwa jednostki';
COMMENT ON COLUMN ORG08_MeasureUnit.MeasureUnitSymbol IS 'Skrót pokazywany przy wartości, np. %';

COMMENT ON TABLE ORG08_ScoringMethodType IS 'Rodzaj metody liczenia wyniku.';
COMMENT ON COLUMN ORG08_ScoringMethodType.ScoringMethodTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_ScoringMethodType.ScoringMethodTypeName IS 'Nazwa rodzaju metody';

COMMENT ON TABLE ORG08_ScoringMethod IS 'Metoda liczenia wyniku w konkretnej wersji; używana teraz jest jedna.';
COMMENT ON COLUMN ORG08_ScoringMethod.ScoringMethodKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_ScoringMethod.ScoringMethodTypeKey IS 'Rodzaj metody';
COMMENT ON COLUMN ORG08_ScoringMethod.MethodVersion IS 'Wersja';
COMMENT ON COLUMN ORG08_ScoringMethod.ValidFrom IS 'Od kiedy używana';
COMMENT ON COLUMN ORG08_ScoringMethod.ValidTo IS 'Do kiedy (puste = obecna)';
COMMENT ON COLUMN ORG08_ScoringMethod.IsCurrent IS '1 = metoda używana teraz';

COMMENT ON TABLE ORG08_ScoringWeight IS 'Waga sygnału w danej metodzie – tabela łącząca z wartością.';
COMMENT ON COLUMN ORG08_ScoringWeight.ScoringWeightKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_ScoringWeight.ScoringMethodKey IS 'Metoda';
COMMENT ON COLUMN ORG08_ScoringWeight.SignalTypeKey IS 'Sygnał';
COMMENT ON COLUMN ORG08_ScoringWeight.WeightValue IS 'Waga';

COMMENT ON TABLE ORG08_TrustScore IS 'Wynik roboczy – każde przeliczenie to nowy wiersz.';
COMMENT ON COLUMN ORG08_TrustScore.TrustScoreKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_TrustScore.SignalSnapshotKey IS 'Na jakich danych liczono';
COMMENT ON COLUMN ORG08_TrustScore.ScoringMethodKey IS 'Jaką metodą';
COMMENT ON COLUMN ORG08_TrustScore.ScoreValue IS 'Wynik od 0 do 100 – suma: punkty sygnału × waga';
COMMENT ON COLUMN ORG08_TrustScore.ScoreConfidence IS 'Pewność od 0 do 1 – z liczby aplikacji, ogłoszeń i sygnałów';
COMMENT ON COLUMN ORG08_TrustScore.ApplicationCountUsed IS 'Z ilu aplikacji użytkowników liczono';
COMMENT ON COLUMN ORG08_TrustScore.PostingCountUsed IS 'Z ilu ogłoszeń liczono';
COMMENT ON COLUMN ORG08_TrustScore.SignalCountUsed IS 'Ile sygnałów miało wartość';
COMMENT ON COLUMN ORG08_TrustScore.CalculatedAt IS 'Kiedy policzono';

COMMENT ON TABLE ORG08_ScoreReason IS 'Powód wyniku pokazywany kandydatowi i firmie.';
COMMENT ON COLUMN ORG08_ScoreReason.ScoreReasonKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_ScoreReason.TrustScoreKey IS 'Wynik';
COMMENT ON COLUMN ORG08_ScoreReason.SignalTypeKey IS 'Którego sygnału dotyczy';
COMMENT ON COLUMN ORG08_ScoreReason.ReasonRank IS 'Kolejność ważności';
COMMENT ON COLUMN ORG08_ScoreReason.ReasonText IS 'Tekst, np. „to samo ogłoszenie 7 razy w 9 miesięcy”';

COMMENT ON TABLE ORG08_PublishedScore IS 'Wynik pokazany publicznie – osobno od wyniku roboczego; dla firmy aktualna jest jedna publikacja.';
COMMENT ON COLUMN ORG08_PublishedScore.PublishedScoreKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_PublishedScore.EmployerKey IS 'Której firmy dotyczy';
COMMENT ON COLUMN ORG08_PublishedScore.TrustScoreKey IS 'Który wynik pokazujemy';
COMMENT ON COLUMN ORG08_PublishedScore.PublicationStatusKey IS 'Stan publikacji';
COMMENT ON COLUMN ORG08_PublishedScore.PublishedFrom IS 'Od kiedy';
COMMENT ON COLUMN ORG08_PublishedScore.PublishedTo IS 'Do kiedy (puste = widoczny teraz)';
COMMENT ON COLUMN ORG08_PublishedScore.IsCurrent IS '1 = publikacja aktualna';

COMMENT ON TABLE ORG08_PublicationStatus IS 'Stan publikacji wyniku.';
COMMENT ON COLUMN ORG08_PublicationStatus.PublicationStatusKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_PublicationStatus.PublicationStatusName IS 'Nazwa stanu publikacji';

COMMENT ON TABLE ORG08_EmployerScoreCard IS 'Karta firmy – jeden wiersz na firmę ze wszystkim, co nakładka pokazuje użytkownikowi. Tabela zbiorcza: program przelicza ją co noc z tabel szczegółowych.';
COMMENT ON COLUMN ORG08_EmployerScoreCard.EmployerScoreCardKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_EmployerScoreCard.EmployerKey IS 'Firma';
COMMENT ON COLUMN ORG08_EmployerScoreCard.DisplayName IS 'Nazwa pokazywana w nakładce (z rejestru)';
COMMENT ON COLUMN ORG08_EmployerScoreCard.NIP IS 'NIP firmy (z EmployerIdentifier)';
COMMENT ON COLUMN ORG08_EmployerScoreCard.RegistryStatusKey IS 'Status firmy w rejestrze, np. w likwidacji';
COMMENT ON COLUMN ORG08_EmployerScoreCard.PublishedScoreKey IS 'Aktualna publikacja wyniku (puste = jeszcze nie liczono)';
COMMENT ON COLUMN ORG08_EmployerScoreCard.TrustScoreValue IS 'Trust Score pokazywany użytkownikom (puste = za mało danych)';
COMMENT ON COLUMN ORG08_EmployerScoreCard.ScoreConfidence IS 'Pewność wyniku od 0 do 1';
COMMENT ON COLUMN ORG08_EmployerScoreCard.BadgeLevelKey IS 'Odznaka pokazywana przy ofertach firmy';
COMMENT ON COLUMN ORG08_EmployerScoreCard.PlatformCount IS 'Na ilu platformach firma ma konta';
COMMENT ON COLUMN ORG08_EmployerScoreCard.ActivePostingCount IS 'Aktywne ogłoszenia teraz';
COMMENT ON COLUMN ORG08_EmployerScoreCard.PostingCount12M IS 'Ogłoszenia z ostatnich 12 miesięcy';
COMMENT ON COLUMN ORG08_EmployerScoreCard.RepostPercent IS 'Odsetek ogłoszeń będących powtórkami';
COMMENT ON COLUMN ORG08_EmployerScoreCard.SalaryRangePercent IS 'Odsetek ogłoszeń z widełkami';
COMMENT ON COLUMN ORG08_EmployerScoreCard.TrackedApplicationCount IS 'Aplikacje użytkowników nakładki do tej firmy';
COMMENT ON COLUMN ORG08_EmployerScoreCard.ResponseCount IS 'Ile z nich dostało odpowiedź firmy';
COMMENT ON COLUMN ORG08_EmployerScoreCard.ResponseRatePercent IS 'Odsetek aplikacji z odpowiedzią (puste = brak aplikacji)';
COMMENT ON COLUMN ORG08_EmployerScoreCard.MedianDaysToResponse IS 'Mediana dni od aplikacji do odpowiedzi';
COMMENT ON COLUMN ORG08_EmployerScoreCard.SilenceCount IS 'Zgłoszenia „brak odpowiedzi (cisza)”';
COMMENT ON COLUMN ORG08_EmployerScoreCard.RejectionCount IS 'Zgłoszenia odmowy (automatycznej i po rozmowie)';
COMMENT ON COLUMN ORG08_EmployerScoreCard.HireCount IS 'Zgłoszenia „zatrudnienie”';
COMMENT ON COLUMN ORG08_EmployerScoreCard.LastReportAt IS 'Ostatnie przyjęte zgłoszenie';
COMMENT ON COLUMN ORG08_EmployerScoreCard.CardUpdatedAt IS 'Kiedy przeliczono kartę';

COMMENT ON TABLE ORG08_PostingCard IS 'Karta ogłoszenia – jeden wiersz na ogłoszenie z tym, co nakładka pokazuje przy ofercie. Tabela zbiorcza: program przelicza ją co noc.';
COMMENT ON COLUMN ORG08_PostingCard.PostingCardKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_PostingCard.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG08_PostingCard.EmployerKey IS 'Firma, do której należy ogłoszenie (przez konto)';
COMMENT ON COLUMN ORG08_PostingCard.SourcePlatformKey IS 'Platforma, na której jest ogłoszenie';
COMMENT ON COLUMN ORG08_PostingCard.PostingFamilyKey IS 'Rodzina ogłoszeń – to samo stanowisko';
COMMENT ON COLUMN ORG08_PostingCard.PublicationCount IS 'Ile razy publikowano to stanowisko';
COMMENT ON COLUMN ORG08_PostingCard.FirstPublishedDate IS 'Pierwsza publikacja stanowiska';
COMMENT ON COLUMN ORG08_PostingCard.DaysVisible IS 'Ile dni łącznie stanowisko było widoczne';
COMMENT ON COLUMN ORG08_PostingCard.HasSalaryRange IS '1 = ogłoszenie podaje widełki';
COMMENT ON COLUMN ORG08_PostingCard.TrackedApplicationCount IS 'Aplikacje użytkowników nakładki na to ogłoszenie';
COMMENT ON COLUMN ORG08_PostingCard.ResponseCount IS 'Ile z nich dostało odpowiedź firmy';
COMMENT ON COLUMN ORG08_PostingCard.SilenceCount IS 'Ile zgłosiło brak odpowiedzi';
COMMENT ON COLUMN ORG08_PostingCard.BadgeLevelKey IS 'Odznaka pokazywana przy ogłoszeniu';
COMMENT ON COLUMN ORG08_PostingCard.CardUpdatedAt IS 'Kiedy przeliczono kartę';

COMMENT ON TABLE ORG08_BadgeLevel IS 'Poziom odznaki zaufania – przedział wyniku, który mu odpowiada.';
COMMENT ON COLUMN ORG08_BadgeLevel.BadgeLevelKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_BadgeLevel.BadgeLevelName IS 'Nazwa poziomu';
COMMENT ON COLUMN ORG08_BadgeLevel.MinScore IS 'Najniższy wynik dla tego poziomu';
COMMENT ON COLUMN ORG08_BadgeLevel.MaxScore IS 'Najwyższy wynik dla tego poziomu';

COMMENT ON TABLE ORG08_BadgeViewDaily IS 'Ile razy jednego dnia pokazano odznakę przy jednej ofercie – bez danych osób.';
COMMENT ON COLUMN ORG08_BadgeViewDaily.BadgeViewDailyKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_BadgeViewDaily.JobPostingKey IS 'Oferta, przy której była odznaka';
COMMENT ON COLUMN ORG08_BadgeViewDaily.BadgeLevelKey IS 'Jaki poziom odznaki pokazano';
COMMENT ON COLUMN ORG08_BadgeViewDaily.ViewDate IS 'Dzień';
COMMENT ON COLUMN ORG08_BadgeViewDaily.ViewCount IS 'Ile razy pokazano odznakę';
COMMENT ON COLUMN ORG08_BadgeViewDaily.DetailsClickCount IS 'Ile razy ktoś kliknął, żeby zobaczyć powody';

COMMENT ON TABLE ORG08_PublicReportType IS 'Rodzaj raportu publicznego.';
COMMENT ON COLUMN ORG08_PublicReportType.PublicReportTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_PublicReportType.PublicReportTypeName IS 'Nazwa rodzaju raportu';

COMMENT ON TABLE ORG08_PublicReport IS 'Raport publiczny: rodzaj, okres i – gdy trzeba – branża albo województwo.';
COMMENT ON COLUMN ORG08_PublicReport.PublicReportKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_PublicReport.PublicReportTypeKey IS 'Rodzaj raportu';
COMMENT ON COLUMN ORG08_PublicReport.ReportTitle IS 'Tytuł';
COMMENT ON COLUMN ORG08_PublicReport.PeriodFrom IS 'Początek okresu';
COMMENT ON COLUMN ORG08_PublicReport.PeriodTo IS 'Koniec okresu';
COMMENT ON COLUMN ORG08_PublicReport.PKDCodeKey IS 'Branża – w raporcie branżowym';
COMMENT ON COLUMN ORG08_PublicReport.RegionKey IS 'Województwo – w raporcie regionalnym';

COMMENT ON TABLE ORG08_PublicReportVersion IS 'Wersja raportu – poprawka po publikacji to nowa wersja, aktualna jest jedna.';
COMMENT ON COLUMN ORG08_PublicReportVersion.PublicReportVersionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_PublicReportVersion.PublicReportKey IS 'Raport';
COMMENT ON COLUMN ORG08_PublicReportVersion.VersionNumber IS 'Numer wersji (1, 2…)';
COMMENT ON COLUMN ORG08_PublicReportVersion.PublishedAt IS 'Kiedy opublikowano';
COMMENT ON COLUMN ORG08_PublicReportVersion.DocumentURL IS 'Adres pliku z raportem';
COMMENT ON COLUMN ORG08_PublicReportVersion.AppUserKey IS 'Kto zatwierdził publikację';
COMMENT ON COLUMN ORG08_PublicReportVersion.IsCurrent IS '1 = wersja aktualna';

COMMENT ON TABLE ORG08_ReportFigure IS 'Liczba zbiorcza w raporcie – jeden sygnał w jednej wersji raportu.';
COMMENT ON COLUMN ORG08_ReportFigure.ReportFigureKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_ReportFigure.PublicReportVersionKey IS 'Wersja raportu';
COMMENT ON COLUMN ORG08_ReportFigure.SignalTypeKey IS 'Jaki sygnał, np. odsetek powtórek';
COMMENT ON COLUMN ORG08_ReportFigure.FigureValue IS 'Wartość zbiorcza, np. średnia dla branży';
COMMENT ON COLUMN ORG08_ReportFigure.EmployerCount IS 'Z ilu firm policzono';

ALTER TABLE ORG08_SignalGroup ADD CONSTRAINT ORG08_SignalGroup_PK PRIMARY KEY (SignalGroupKey);
ALTER TABLE ORG08_SignalGroup ADD CONSTRAINT ORG08_SignalGroup_SignalGroupName_UN UNIQUE (SignalGroupName);
ALTER TABLE ORG08_SignalSnapshot ADD CONSTRAINT ORG08_SignalSnapshot_PK PRIMARY KEY (SignalSnapshotKey);
ALTER TABLE ORG08_SignalSnapshot ADD CONSTRAINT ORG08_SignalSnapshot_UN UNIQUE (EmployerKey, SnapshotDate);
ALTER TABLE ORG08_SignalValue ADD CONSTRAINT ORG08_SignalValue_PK PRIMARY KEY (SignalValueKey);
ALTER TABLE ORG08_SignalValue ADD CONSTRAINT ORG08_SignalValue_UN UNIQUE (SignalSnapshotKey, SignalTypeKey);
ALTER TABLE ORG08_SignalValue ADD CONSTRAINT ORG08_SignalValue_CK1 CHECK (PointsValue BETWEEN 0 AND 100);
ALTER TABLE ORG08_SignalType ADD CONSTRAINT ORG08_SignalType_PK PRIMARY KEY (SignalTypeKey);
ALTER TABLE ORG08_SignalType ADD CONSTRAINT ORG08_SignalType_SignalTypeName_UN UNIQUE (SignalTypeName);
ALTER TABLE ORG08_SignalType ADD CONSTRAINT ORG08_SignalType_HigherIsBetter_CK CHECK (HigherIsBetter IN (0, 1));
ALTER TABLE ORG08_MeasureUnit ADD CONSTRAINT ORG08_MeasureUnit_PK PRIMARY KEY (MeasureUnitKey);
ALTER TABLE ORG08_MeasureUnit ADD CONSTRAINT ORG08_MeasureUnit_MeasureUnitName_UN UNIQUE (MeasureUnitName);
ALTER TABLE ORG08_ScoringMethodType ADD CONSTRAINT ORG08_ScoringMethodType_PK PRIMARY KEY (ScoringMethodTypeKey);
ALTER TABLE ORG08_ScoringMethodType ADD CONSTRAINT ORG08_ScoringMethodType_ScoringMethodTypeName_UN UNIQUE (ScoringMethodTypeName);
ALTER TABLE ORG08_ScoringMethod ADD CONSTRAINT ORG08_ScoringMethod_PK PRIMARY KEY (ScoringMethodKey);
ALTER TABLE ORG08_ScoringMethod ADD CONSTRAINT ORG08_ScoringMethod_UN UNIQUE (ScoringMethodTypeKey, MethodVersion);
ALTER TABLE ORG08_ScoringMethod ADD CONSTRAINT ORG08_ScoringMethod_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG08_ScoringMethod ADD CONSTRAINT ORG08_ScoringMethod_CK1 CHECK (ValidTo IS NULL OR ValidTo >= ValidFrom);
ALTER TABLE ORG08_ScoringMethod ADD CONSTRAINT ORG08_ScoringMethod_CK2 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG08_ScoringWeight ADD CONSTRAINT ORG08_ScoringWeight_PK PRIMARY KEY (ScoringWeightKey);
ALTER TABLE ORG08_ScoringWeight ADD CONSTRAINT ORG08_ScoringWeight_UN UNIQUE (ScoringMethodKey, SignalTypeKey);
ALTER TABLE ORG08_TrustScore ADD CONSTRAINT ORG08_TrustScore_PK PRIMARY KEY (TrustScoreKey);
ALTER TABLE ORG08_TrustScore ADD CONSTRAINT ORG08_TrustScore_CK1 CHECK (ScoreValue BETWEEN 0 AND 100);
ALTER TABLE ORG08_TrustScore ADD CONSTRAINT ORG08_TrustScore_CK2 CHECK (ScoreConfidence BETWEEN 0 AND 1);
ALTER TABLE ORG08_TrustScore ADD CONSTRAINT ORG08_TrustScore_CK3 CHECK (ApplicationCountUsed >= 0 AND PostingCountUsed >= 0);
ALTER TABLE ORG08_TrustScore ADD CONSTRAINT ORG08_TrustScore_CK4 CHECK (SignalCountUsed BETWEEN 0 AND 99);
ALTER TABLE ORG08_ScoreReason ADD CONSTRAINT ORG08_ScoreReason_PK PRIMARY KEY (ScoreReasonKey);
ALTER TABLE ORG08_ScoreReason ADD CONSTRAINT ORG08_ScoreReason_UN UNIQUE (TrustScoreKey, ReasonRank);
ALTER TABLE ORG08_PublishedScore ADD CONSTRAINT ORG08_PublishedScore_PK PRIMARY KEY (PublishedScoreKey);
ALTER TABLE ORG08_PublishedScore ADD CONSTRAINT ORG08_PublishedScore_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG08_PublishedScore ADD CONSTRAINT ORG08_PublishedScore_CK1 CHECK (PublishedTo IS NULL OR PublishedTo >= PublishedFrom);
ALTER TABLE ORG08_PublishedScore ADD CONSTRAINT ORG08_PublishedScore_CK2 CHECK (IsCurrent = 1 OR PublishedTo IS NOT NULL);
ALTER TABLE ORG08_PublicationStatus ADD CONSTRAINT ORG08_PublicationStatus_PK PRIMARY KEY (PublicationStatusKey);
ALTER TABLE ORG08_PublicationStatus ADD CONSTRAINT ORG08_PublicationStatus_PublicationStatusName_UN UNIQUE (PublicationStatusName);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_PK PRIMARY KEY (EmployerScoreCardKey);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_EmployerKey_UN UNIQUE (EmployerKey);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_CK1 CHECK (TrustScoreValue BETWEEN 0 AND 100);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_CK2 CHECK (ScoreConfidence BETWEEN 0 AND 1);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_CK3 CHECK (RepostPercent BETWEEN 0 AND 100 AND SalaryRangePercent BETWEEN 0 AND 100);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_CK4 CHECK (ResponseRatePercent BETWEEN 0 AND 100);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_CK5 CHECK (ResponseCount <= TrackedApplicationCount);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_CK6 CHECK (PlatformCount >= 0 AND ActivePostingCount >= 0 AND PostingCount12M >= 0);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_CK7 CHECK (SilenceCount >= 0 AND RejectionCount >= 0 AND HireCount >= 0);
ALTER TABLE ORG08_PostingCard ADD CONSTRAINT ORG08_PostingCard_PK PRIMARY KEY (PostingCardKey);
ALTER TABLE ORG08_PostingCard ADD CONSTRAINT ORG08_PostingCard_JobPostingKey_UN UNIQUE (JobPostingKey);
ALTER TABLE ORG08_PostingCard ADD CONSTRAINT ORG08_PostingCard_HasSalaryRange_CK CHECK (HasSalaryRange IN (0, 1));
ALTER TABLE ORG08_PostingCard ADD CONSTRAINT ORG08_PostingCard_CK1 CHECK (PublicationCount >= 1);
ALTER TABLE ORG08_PostingCard ADD CONSTRAINT ORG08_PostingCard_CK2 CHECK (DaysVisible >= 0);
ALTER TABLE ORG08_PostingCard ADD CONSTRAINT ORG08_PostingCard_CK3 CHECK (ResponseCount <= TrackedApplicationCount);
ALTER TABLE ORG08_PostingCard ADD CONSTRAINT ORG08_PostingCard_CK4 CHECK (SilenceCount <= TrackedApplicationCount);
ALTER TABLE ORG08_BadgeLevel ADD CONSTRAINT ORG08_BadgeLevel_PK PRIMARY KEY (BadgeLevelKey);
ALTER TABLE ORG08_BadgeLevel ADD CONSTRAINT ORG08_BadgeLevel_BadgeLevelName_UN UNIQUE (BadgeLevelName);
ALTER TABLE ORG08_BadgeLevel ADD CONSTRAINT ORG08_BadgeLevel_CK1 CHECK (MinScore <= MaxScore);
ALTER TABLE ORG08_BadgeLevel ADD CONSTRAINT ORG08_BadgeLevel_CK2 CHECK ((MinScore IS NULL AND MaxScore IS NULL) OR (MinScore IS NOT NULL AND MaxScore IS NOT NULL));
ALTER TABLE ORG08_BadgeViewDaily ADD CONSTRAINT ORG08_BadgeViewDaily_PK PRIMARY KEY (BadgeViewDailyKey);
ALTER TABLE ORG08_BadgeViewDaily ADD CONSTRAINT ORG08_BadgeViewDaily_UN UNIQUE (JobPostingKey, ViewDate, BadgeLevelKey);
ALTER TABLE ORG08_BadgeViewDaily ADD CONSTRAINT ORG08_BadgeViewDaily_CK1 CHECK (ViewCount >= 0 AND DetailsClickCount >= 0);
ALTER TABLE ORG08_BadgeViewDaily ADD CONSTRAINT ORG08_BadgeViewDaily_CK2 CHECK (DetailsClickCount <= ViewCount);
ALTER TABLE ORG08_PublicReportType ADD CONSTRAINT ORG08_PublicReportType_PK PRIMARY KEY (PublicReportTypeKey);
ALTER TABLE ORG08_PublicReportType ADD CONSTRAINT ORG08_PublicReportType_PublicReportTypeName_UN UNIQUE (PublicReportTypeName);
ALTER TABLE ORG08_PublicReport ADD CONSTRAINT ORG08_PublicReport_PK PRIMARY KEY (PublicReportKey);
ALTER TABLE ORG08_PublicReport ADD CONSTRAINT ORG08_PublicReport_CK1 CHECK (PeriodTo >= PeriodFrom);
ALTER TABLE ORG08_PublicReportVersion ADD CONSTRAINT ORG08_PublicReportVersion_PK PRIMARY KEY (PublicReportVersionKey);
ALTER TABLE ORG08_PublicReportVersion ADD CONSTRAINT ORG08_PublicReportVersion_UN UNIQUE (PublicReportKey, VersionNumber);
ALTER TABLE ORG08_PublicReportVersion ADD CONSTRAINT ORG08_PublicReportVersion_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG08_PublicReportVersion ADD CONSTRAINT ORG08_PublicReportVersion_CK1 CHECK (VersionNumber >= 1);
ALTER TABLE ORG08_ReportFigure ADD CONSTRAINT ORG08_ReportFigure_PK PRIMARY KEY (ReportFigureKey);
ALTER TABLE ORG08_ReportFigure ADD CONSTRAINT ORG08_ReportFigure_UN UNIQUE (PublicReportVersionKey, SignalTypeKey);
ALTER TABLE ORG08_ReportFigure ADD CONSTRAINT ORG08_ReportFigure_CK1 CHECK (EmployerCount >= 5);

ALTER TABLE ORG08_SignalValue ADD CONSTRAINT ORG08_SignalValue_SignalSnapshot_FK FOREIGN KEY (SignalSnapshotKey) REFERENCES ORG08_SignalSnapshot (SignalSnapshotKey);
ALTER TABLE ORG08_SignalValue ADD CONSTRAINT ORG08_SignalValue_SignalType_FK FOREIGN KEY (SignalTypeKey) REFERENCES ORG08_SignalType (SignalTypeKey);
ALTER TABLE ORG08_SignalType ADD CONSTRAINT ORG08_SignalType_SignalGroup_FK FOREIGN KEY (SignalGroupKey) REFERENCES ORG08_SignalGroup (SignalGroupKey);
ALTER TABLE ORG08_SignalType ADD CONSTRAINT ORG08_SignalType_MeasureUnit_FK FOREIGN KEY (MeasureUnitKey) REFERENCES ORG08_MeasureUnit (MeasureUnitKey);
ALTER TABLE ORG08_ScoringMethod ADD CONSTRAINT ORG08_ScoringMethod_ScoringMethodType_FK FOREIGN KEY (ScoringMethodTypeKey) REFERENCES ORG08_ScoringMethodType (ScoringMethodTypeKey);
ALTER TABLE ORG08_ScoringWeight ADD CONSTRAINT ORG08_ScoringWeight_ScoringMethod_FK FOREIGN KEY (ScoringMethodKey) REFERENCES ORG08_ScoringMethod (ScoringMethodKey);
ALTER TABLE ORG08_ScoringWeight ADD CONSTRAINT ORG08_ScoringWeight_SignalType_FK FOREIGN KEY (SignalTypeKey) REFERENCES ORG08_SignalType (SignalTypeKey);
ALTER TABLE ORG08_TrustScore ADD CONSTRAINT ORG08_TrustScore_SignalSnapshot_FK FOREIGN KEY (SignalSnapshotKey) REFERENCES ORG08_SignalSnapshot (SignalSnapshotKey);
ALTER TABLE ORG08_TrustScore ADD CONSTRAINT ORG08_TrustScore_ScoringMethod_FK FOREIGN KEY (ScoringMethodKey) REFERENCES ORG08_ScoringMethod (ScoringMethodKey);
ALTER TABLE ORG08_ScoreReason ADD CONSTRAINT ORG08_ScoreReason_TrustScore_FK FOREIGN KEY (TrustScoreKey) REFERENCES ORG08_TrustScore (TrustScoreKey);
ALTER TABLE ORG08_ScoreReason ADD CONSTRAINT ORG08_ScoreReason_SignalType_FK FOREIGN KEY (SignalTypeKey) REFERENCES ORG08_SignalType (SignalTypeKey);
ALTER TABLE ORG08_PublishedScore ADD CONSTRAINT ORG08_PublishedScore_TrustScore_FK FOREIGN KEY (TrustScoreKey) REFERENCES ORG08_TrustScore (TrustScoreKey);
ALTER TABLE ORG08_PublishedScore ADD CONSTRAINT ORG08_PublishedScore_PublicationStatus_FK FOREIGN KEY (PublicationStatusKey) REFERENCES ORG08_PublicationStatus (PublicationStatusKey);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_PublishedScore_FK FOREIGN KEY (PublishedScoreKey) REFERENCES ORG08_PublishedScore (PublishedScoreKey);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_BadgeLevel_FK FOREIGN KEY (BadgeLevelKey) REFERENCES ORG08_BadgeLevel (BadgeLevelKey);
ALTER TABLE ORG08_PostingCard ADD CONSTRAINT ORG08_PostingCard_BadgeLevel_FK FOREIGN KEY (BadgeLevelKey) REFERENCES ORG08_BadgeLevel (BadgeLevelKey);
ALTER TABLE ORG08_BadgeViewDaily ADD CONSTRAINT ORG08_BadgeViewDaily_BadgeLevel_FK FOREIGN KEY (BadgeLevelKey) REFERENCES ORG08_BadgeLevel (BadgeLevelKey);
ALTER TABLE ORG08_PublicReport ADD CONSTRAINT ORG08_PublicReport_PublicReportType_FK FOREIGN KEY (PublicReportTypeKey) REFERENCES ORG08_PublicReportType (PublicReportTypeKey);
ALTER TABLE ORG08_PublicReportVersion ADD CONSTRAINT ORG08_PublicReportVersion_PublicReport_FK FOREIGN KEY (PublicReportKey) REFERENCES ORG08_PublicReport (PublicReportKey);
ALTER TABLE ORG08_ReportFigure ADD CONSTRAINT ORG08_ReportFigure_PublicReportVersion_FK FOREIGN KEY (PublicReportVersionKey) REFERENCES ORG08_PublicReportVersion (PublicReportVersionKey);
ALTER TABLE ORG08_ReportFigure ADD CONSTRAINT ORG08_ReportFigure_SignalType_FK FOREIGN KEY (SignalTypeKey) REFERENCES ORG08_SignalType (SignalTypeKey);

-- Unikalne tylko w części wierszy, np. jeden aktualny wiersz (unikalny indeks funkcyjny).
CREATE UNIQUE INDEX ORG08_ScoringMethod_UX ON ORG08_ScoringMethod (CASE WHEN IsCurrent = 1 THEN 1 END);
CREATE UNIQUE INDEX ORG08_PublishedScore_UX ON ORG08_PublishedScore (CASE WHEN IsCurrent = 1 THEN EmployerKey END);
CREATE UNIQUE INDEX ORG08_PublicReportVersion_UX ON ORG08_PublicReportVersion (CASE WHEN IsCurrent = 1 THEN PublicReportKey END);

-- Przykładowe wiersze: w słownikach to warianty, o które pytaliśmy („jakie mogą być warianty?”).
INSERT INTO ORG08_SignalGroup (SignalGroupKey, SignalGroupName) VALUES (1, 'Powtórki ogłoszeń');
INSERT INTO ORG08_SignalGroup (SignalGroupKey, SignalGroupName) VALUES (2, 'Odpowiedzi firmy na aplikacje');
INSERT INTO ORG08_SignalGroup (SignalGroupKey, SignalGroupName) VALUES (3, 'Przejrzystość ogłoszeń');
INSERT INTO ORG08_SignalGroup (SignalGroupKey, SignalGroupName) VALUES (4, 'Dane z rejestrów');
INSERT INTO ORG08_MeasureUnit (MeasureUnitKey, MeasureUnitName, MeasureUnitSymbol) VALUES (1, 'procent', '%');
INSERT INTO ORG08_MeasureUnit (MeasureUnitKey, MeasureUnitName, MeasureUnitSymbol) VALUES (2, 'dzień', 'dni');
INSERT INTO ORG08_MeasureUnit (MeasureUnitKey, MeasureUnitName, MeasureUnitSymbol) VALUES (3, 'liczba', NULL);
INSERT INTO ORG08_MeasureUnit (MeasureUnitKey, MeasureUnitName, MeasureUnitSymbol) VALUES (4, 'liczba na 100 aplikacji', '/100');
INSERT INTO ORG08_MeasureUnit (MeasureUnitKey, MeasureUnitName, MeasureUnitSymbol) VALUES (5, 'godzina', 'h');
INSERT INTO ORG08_SignalType (SignalTypeKey, SignalTypeName, SignalGroupKey, MeasureUnitKey, HigherIsBetter, SignalDescription, PointsFormula) VALUES (1, 'Odsetek ogłoszeń będących powtórkami', 1, 1, 0, 'Ogłoszenia z ostatnich 12 miesięcy, które wróciły po przerwie (to samo stanowisko wystawione znowu po wygaśnięciu poprzedniego ogłoszenia), przez wszystkie ogłoszenia firmy z tego okresu, razy 100', '100 − 2 × wartość');
INSERT INTO ORG08_SignalType (SignalTypeKey, SignalTypeName, SignalGroupKey, MeasureUnitKey, HigherIsBetter, SignalDescription, PointsFormula) VALUES (2, 'Średnia liczba publikacji jednego stanowiska', 1, 3, 0, 'Ogłoszenia firmy z ostatnich 12 miesięcy (ze wszystkich platform) przez liczbę różnych stanowisk, czyli rodzin ogłoszeń; ogłoszenie bez rodziny to osobne stanowisko', '100 − 25 × (wartość − 1)');
INSERT INTO ORG08_SignalType (SignalTypeKey, SignalTypeName, SignalGroupKey, MeasureUnitKey, HigherIsBetter, SignalDescription, PointsFormula) VALUES (3, 'Zatrudnienia na 100 aplikacji', 2, 4, 1, 'Suma wag przyjętych zgłoszeń „zatrudnienie” (waga z oceny zgłoszenia, od 0 do 1) przez liczbę aplikacji użytkowników nakładki, razy 100', '25 × wartość');
INSERT INTO ORG08_SignalType (SignalTypeKey, SignalTypeName, SignalGroupKey, MeasureUnitKey, HigherIsBetter, SignalDescription, PointsFormula) VALUES (4, 'Zgłoszenia ciszy na 100 aplikacji', 2, 4, 0, 'Suma wag przyjętych zgłoszeń „brak odpowiedzi” (waga z oceny zgłoszenia, od 0 do 1) przez liczbę aplikacji użytkowników nakładki, razy 100', '100 − wartość');
INSERT INTO ORG08_SignalType (SignalTypeKey, SignalTypeName, SignalGroupKey, MeasureUnitKey, HigherIsBetter, SignalDescription, PointsFormula) VALUES (5, 'Odsetek ogłoszeń z widełkami', 3, 1, 1, 'Ogłoszenia z kwotą od–do przez wszystkie ogłoszenia firmy z ostatnich 12 miesięcy, razy 100', 'wartość');
INSERT INTO ORG08_SignalType (SignalTypeKey, SignalTypeName, SignalGroupKey, MeasureUnitKey, HigherIsBetter, SignalDescription, PointsFormula) VALUES (6, 'Wiek firmy w rejestrze', 4, 2, 1, 'Dni od wpisu do rejestru do dnia liczenia', 'wartość / 3650 × 100');
INSERT INTO ORG08_ScoringMethodType (ScoringMethodTypeKey, ScoringMethodTypeName) VALUES (1, 'Wagi ustalone przez zespół');
INSERT INTO ORG08_ScoringMethodType (ScoringMethodTypeKey, ScoringMethodTypeName) VALUES (2, 'Wytrenowany model');
INSERT INTO ORG08_ScoringMethod (ScoringMethodKey, ScoringMethodTypeKey, MethodVersion, ValidFrom, ValidTo, IsCurrent) VALUES (1, 1, '1.0', DATE '2026-11-01', NULL, 1);
INSERT INTO ORG08_PublicationStatus (PublicationStatusKey, PublicationStatusName) VALUES (1, 'Opublikowany');
INSERT INTO ORG08_PublicationStatus (PublicationStatusKey, PublicationStatusName) VALUES (2, 'Za mało danych');
INSERT INTO ORG08_PublicationStatus (PublicationStatusKey, PublicationStatusName) VALUES (3, 'Wstrzymany do decyzji moderatora');
INSERT INTO ORG08_PublicationStatus (PublicationStatusKey, PublicationStatusName) VALUES (4, 'Wycofany po odwołaniu');
INSERT INTO ORG08_BadgeLevel (BadgeLevelKey, BadgeLevelName, MinScore, MaxScore) VALUES (1, 'Wysokie zaufanie', 70, 100);
INSERT INTO ORG08_BadgeLevel (BadgeLevelKey, BadgeLevelName, MinScore, MaxScore) VALUES (2, 'Średnie zaufanie', 40, 69);
INSERT INTO ORG08_BadgeLevel (BadgeLevelKey, BadgeLevelName, MinScore, MaxScore) VALUES (3, 'Niskie zaufanie', 0, 39);
INSERT INTO ORG08_BadgeLevel (BadgeLevelKey, BadgeLevelName, MinScore, MaxScore) VALUES (4, 'Za mało danych', NULL, NULL);
INSERT INTO ORG08_PublicReportType (PublicReportTypeKey, PublicReportTypeName) VALUES (1, 'Raport miesięczny rynku pracy');
INSERT INTO ORG08_PublicReportType (PublicReportTypeKey, PublicReportTypeName) VALUES (2, 'Raport branżowy (PKD)');
INSERT INTO ORG08_PublicReportType (PublicReportTypeKey, PublicReportTypeName) VALUES (3, 'Raport regionalny (województwo)');
COMMIT;
