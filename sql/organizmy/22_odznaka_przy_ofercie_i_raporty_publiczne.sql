-- Organizm 22: Odznaka przy ofercie i raporty publiczne
-- Co widzi świat: odznaka zaufania przy ofercie z dzienną liczbą wyświetleń i raporty z liczbami zbiorczymi.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.

CREATE TABLE ORG22_BadgeLevel (
    BadgeLevelKey   NUMBER(1)     NOT NULL,
    BadgeLevelName  VARCHAR2(40)  NOT NULL,
    MinScore        NUMBER(3),
    MaxScore        NUMBER(3)
);

CREATE TABLE ORG22_BadgeViewDaily (
    BadgeViewDailyKey  NUMBER(11)  NOT NULL,
    JobPostingKey      NUMBER(9)   NOT NULL,
    BadgeLevelKey      NUMBER(1)   NOT NULL,
    ViewDate           DATE        NOT NULL,
    ViewCount          NUMBER(9)   NOT NULL,
    DetailsClickCount  NUMBER(9)   NOT NULL
);

CREATE TABLE ORG22_PublicReportType (
    PublicReportTypeKey   NUMBER(2)     NOT NULL,
    PublicReportTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG22_PublicReport (
    PublicReportKey      NUMBER(5)      NOT NULL,
    PublicReportTypeKey  NUMBER(2)      NOT NULL,
    ReportTitle          VARCHAR2(200)  NOT NULL,
    PeriodFrom           DATE           NOT NULL,
    PeriodTo             DATE           NOT NULL,
    PKDCodeKey           NUMBER(4),
    RegionKey            NUMBER(3)
);

CREATE TABLE ORG22_PublicReportVersion (
    PublicReportVersionKey  NUMBER(5)      NOT NULL,
    PublicReportKey         NUMBER(5)      NOT NULL,
    VersionNumber           NUMBER(2)      NOT NULL,
    PublishedAt             TIMESTAMP      NOT NULL,
    DocumentURL             VARCHAR2(300)  NOT NULL,
    SystemUserKey           NUMBER(7)      NOT NULL,
    IsCurrent               NUMBER(1)      NOT NULL
);

CREATE TABLE ORG22_ReportFigure (
    ReportFigureKey         NUMBER(7)     NOT NULL,
    PublicReportVersionKey  NUMBER(5)     NOT NULL,
    SignalTypeKey           NUMBER(3)     NOT NULL,
    FigureValue             NUMBER(12,4)  NOT NULL,
    EmployerCount           NUMBER(7)     NOT NULL
);

COMMENT ON TABLE ORG22_BadgeLevel IS 'Poziom odznaki zaufania – przedział wyniku, który mu odpowiada.';
COMMENT ON COLUMN ORG22_BadgeLevel.BadgeLevelKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG22_BadgeLevel.BadgeLevelName IS 'Nazwa poziomu';
COMMENT ON COLUMN ORG22_BadgeLevel.MinScore IS 'Najniższy wynik dla tego poziomu';
COMMENT ON COLUMN ORG22_BadgeLevel.MaxScore IS 'Najwyższy wynik dla tego poziomu';

COMMENT ON TABLE ORG22_BadgeViewDaily IS 'Ile razy jednego dnia pokazano odznakę przy jednej ofercie – bez danych osób.';
COMMENT ON COLUMN ORG22_BadgeViewDaily.BadgeViewDailyKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG22_BadgeViewDaily.JobPostingKey IS 'Oferta, przy której była odznaka';
COMMENT ON COLUMN ORG22_BadgeViewDaily.BadgeLevelKey IS 'Jaki poziom odznaki pokazano';
COMMENT ON COLUMN ORG22_BadgeViewDaily.ViewDate IS 'Dzień';
COMMENT ON COLUMN ORG22_BadgeViewDaily.ViewCount IS 'Ile razy pokazano odznakę';
COMMENT ON COLUMN ORG22_BadgeViewDaily.DetailsClickCount IS 'Ile razy ktoś kliknął, żeby zobaczyć powody';

COMMENT ON TABLE ORG22_PublicReportType IS 'Rodzaj raportu publicznego.';
COMMENT ON COLUMN ORG22_PublicReportType.PublicReportTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG22_PublicReportType.PublicReportTypeName IS 'Nazwa rodzaju raportu';

COMMENT ON TABLE ORG22_PublicReport IS 'Raport publiczny: rodzaj, okres i – gdy trzeba – branża albo województwo.';
COMMENT ON COLUMN ORG22_PublicReport.PublicReportKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG22_PublicReport.PublicReportTypeKey IS 'Rodzaj raportu';
COMMENT ON COLUMN ORG22_PublicReport.ReportTitle IS 'Tytuł';
COMMENT ON COLUMN ORG22_PublicReport.PeriodFrom IS 'Początek okresu';
COMMENT ON COLUMN ORG22_PublicReport.PeriodTo IS 'Koniec okresu';
COMMENT ON COLUMN ORG22_PublicReport.PKDCodeKey IS 'Branża – w raporcie branżowym';
COMMENT ON COLUMN ORG22_PublicReport.RegionKey IS 'Województwo – w raporcie regionalnym';

COMMENT ON TABLE ORG22_PublicReportVersion IS 'Wersja raportu – poprawka po publikacji to nowa wersja, aktualna jest jedna.';
COMMENT ON COLUMN ORG22_PublicReportVersion.PublicReportVersionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG22_PublicReportVersion.PublicReportKey IS 'Raport';
COMMENT ON COLUMN ORG22_PublicReportVersion.VersionNumber IS 'Numer wersji (1, 2…)';
COMMENT ON COLUMN ORG22_PublicReportVersion.PublishedAt IS 'Kiedy opublikowano';
COMMENT ON COLUMN ORG22_PublicReportVersion.DocumentURL IS 'Adres pliku z raportem';
COMMENT ON COLUMN ORG22_PublicReportVersion.SystemUserKey IS 'Kto zatwierdził publikację';
COMMENT ON COLUMN ORG22_PublicReportVersion.IsCurrent IS '1 = wersja aktualna';

COMMENT ON TABLE ORG22_ReportFigure IS 'Liczba zbiorcza w raporcie – jeden sygnał w jednej wersji raportu.';
COMMENT ON COLUMN ORG22_ReportFigure.ReportFigureKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG22_ReportFigure.PublicReportVersionKey IS 'Wersja raportu';
COMMENT ON COLUMN ORG22_ReportFigure.SignalTypeKey IS 'Jaki sygnał, np. odsetek powtórek';
COMMENT ON COLUMN ORG22_ReportFigure.FigureValue IS 'Wartość zbiorcza, np. średnia dla branży';
COMMENT ON COLUMN ORG22_ReportFigure.EmployerCount IS 'Z ilu firm policzono';

ALTER TABLE ORG22_BadgeLevel ADD CONSTRAINT ORG22_BadgeLevel_PK PRIMARY KEY (BadgeLevelKey);
ALTER TABLE ORG22_BadgeLevel ADD CONSTRAINT ORG22_BadgeLevel_BadgeLevelName_UN UNIQUE (BadgeLevelName);
ALTER TABLE ORG22_BadgeLevel ADD CONSTRAINT ORG22_BadgeLevel_CK1 CHECK (MinScore <= MaxScore);
ALTER TABLE ORG22_BadgeLevel ADD CONSTRAINT ORG22_BadgeLevel_CK2 CHECK ((MinScore IS NULL AND MaxScore IS NULL) OR (MinScore IS NOT NULL AND MaxScore IS NOT NULL));
ALTER TABLE ORG22_BadgeViewDaily ADD CONSTRAINT ORG22_BadgeViewDaily_PK PRIMARY KEY (BadgeViewDailyKey);
ALTER TABLE ORG22_BadgeViewDaily ADD CONSTRAINT ORG22_BadgeViewDaily_UN UNIQUE (JobPostingKey, ViewDate, BadgeLevelKey);
ALTER TABLE ORG22_BadgeViewDaily ADD CONSTRAINT ORG22_BadgeViewDaily_CK1 CHECK (ViewCount >= 0 AND DetailsClickCount >= 0);
ALTER TABLE ORG22_BadgeViewDaily ADD CONSTRAINT ORG22_BadgeViewDaily_CK2 CHECK (DetailsClickCount <= ViewCount);
ALTER TABLE ORG22_PublicReportType ADD CONSTRAINT ORG22_PublicReportType_PK PRIMARY KEY (PublicReportTypeKey);
ALTER TABLE ORG22_PublicReportType ADD CONSTRAINT ORG22_PublicReportType_PublicReportTypeName_UN UNIQUE (PublicReportTypeName);
ALTER TABLE ORG22_PublicReport ADD CONSTRAINT ORG22_PublicReport_PK PRIMARY KEY (PublicReportKey);
ALTER TABLE ORG22_PublicReport ADD CONSTRAINT ORG22_PublicReport_CK1 CHECK (PeriodTo >= PeriodFrom);
ALTER TABLE ORG22_PublicReportVersion ADD CONSTRAINT ORG22_PublicReportVersion_PK PRIMARY KEY (PublicReportVersionKey);
ALTER TABLE ORG22_PublicReportVersion ADD CONSTRAINT ORG22_PublicReportVersion_UN UNIQUE (PublicReportKey, VersionNumber);
ALTER TABLE ORG22_PublicReportVersion ADD CONSTRAINT ORG22_PublicReportVersion_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG22_PublicReportVersion ADD CONSTRAINT ORG22_PublicReportVersion_CK1 CHECK (VersionNumber >= 1);
ALTER TABLE ORG22_ReportFigure ADD CONSTRAINT ORG22_ReportFigure_PK PRIMARY KEY (ReportFigureKey);
ALTER TABLE ORG22_ReportFigure ADD CONSTRAINT ORG22_ReportFigure_UN UNIQUE (PublicReportVersionKey, SignalTypeKey);
ALTER TABLE ORG22_ReportFigure ADD CONSTRAINT ORG22_ReportFigure_CK1 CHECK (EmployerCount >= 5);

ALTER TABLE ORG22_BadgeViewDaily ADD CONSTRAINT ORG22_BadgeViewDaily_BadgeLevel_FK FOREIGN KEY (BadgeLevelKey) REFERENCES ORG22_BadgeLevel (BadgeLevelKey);
ALTER TABLE ORG22_PublicReport ADD CONSTRAINT ORG22_PublicReport_PublicReportType_FK FOREIGN KEY (PublicReportTypeKey) REFERENCES ORG22_PublicReportType (PublicReportTypeKey);
ALTER TABLE ORG22_PublicReportVersion ADD CONSTRAINT ORG22_PublicReportVersion_PublicReport_FK FOREIGN KEY (PublicReportKey) REFERENCES ORG22_PublicReport (PublicReportKey);
ALTER TABLE ORG22_ReportFigure ADD CONSTRAINT ORG22_ReportFigure_PublicReportVersion_FK FOREIGN KEY (PublicReportVersionKey) REFERENCES ORG22_PublicReportVersion (PublicReportVersionKey);

-- Unikalne tylko w części wierszy, np. jeden aktualny wiersz (unikalny indeks funkcyjny).
CREATE UNIQUE INDEX ORG22_PublicReportVersion_UX ON ORG22_PublicReportVersion (CASE WHEN IsCurrent = 1 THEN PublicReportKey END);

-- Przykładowe wiersze: w słownikach to warianty, o które pytaliśmy („jakie mogą być warianty?”).
INSERT INTO ORG22_BadgeLevel (BadgeLevelKey, BadgeLevelName, MinScore, MaxScore) VALUES (1, 'Wysokie zaufanie', 70, 100);
INSERT INTO ORG22_BadgeLevel (BadgeLevelKey, BadgeLevelName, MinScore, MaxScore) VALUES (2, 'Średnie zaufanie', 40, 69);
INSERT INTO ORG22_BadgeLevel (BadgeLevelKey, BadgeLevelName, MinScore, MaxScore) VALUES (3, 'Niskie zaufanie', 0, 39);
INSERT INTO ORG22_BadgeLevel (BadgeLevelKey, BadgeLevelName, MinScore, MaxScore) VALUES (4, 'Za mało danych', NULL, NULL);
INSERT INTO ORG22_PublicReportType (PublicReportTypeKey, PublicReportTypeName) VALUES (1, 'Raport miesięczny rynku pracy');
INSERT INTO ORG22_PublicReportType (PublicReportTypeKey, PublicReportTypeName) VALUES (2, 'Raport branżowy (PKD)');
INSERT INTO ORG22_PublicReportType (PublicReportTypeKey, PublicReportTypeName) VALUES (3, 'Raport regionalny (województwo)');
COMMIT;
