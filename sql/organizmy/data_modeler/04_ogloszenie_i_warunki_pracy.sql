-- Organizm 4: Ogłoszenie i warunki pracy
-- Ogłoszenie z poziomami, trybami i miejscami pracy oraz widełki wynagrodzenia i benefity.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Wersja do Oracle SQL Developer Data Modeler (File → Import → DDL File): bez przykładowych wierszy
-- i bez indeksów warunkowych (nie są potrzebne do diagramu).
-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.

CREATE TABLE ORG04_PostingStatus (
    PostingStatusKey   NUMBER(2)     NOT NULL,
    PostingStatusName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG04_SeniorityLevel (
    SeniorityLevelKey   NUMBER(2)     NOT NULL,
    SeniorityLevelName  VARCHAR2(40)  NOT NULL,
    SeniorityRank       NUMBER(2)     NOT NULL
);

CREATE TABLE ORG04_JobPosting (
    JobPostingKey       NUMBER(9)      NOT NULL,
    EmployerAccountKey  NUMBER(7)      NOT NULL,
    ExternalPostingId   VARCHAR2(50)   NOT NULL,
    PostingTitle        VARCHAR2(200)  NOT NULL,
    PostingStatusKey    NUMBER(2)      NOT NULL,
    VacancyCount        NUMBER(3),
    PublishedDate       DATE           NOT NULL,
    ExpiryDate          DATE,
    RawRecordKey        NUMBER(12)
);

CREATE TABLE ORG04_PostingSeniority (
    PostingSeniorityKey  NUMBER(9)  NOT NULL,
    JobPostingKey        NUMBER(9)  NOT NULL,
    SeniorityLevelKey    NUMBER(2)  NOT NULL
);

CREATE TABLE ORG04_WorkMode (
    WorkModeKey   NUMBER(2)     NOT NULL,
    WorkModeName  VARCHAR2(30)  NOT NULL
);

CREATE TABLE ORG04_PostingWorkMode (
    PostingWorkModeKey  NUMBER(9)  NOT NULL,
    JobPostingKey       NUMBER(9)  NOT NULL,
    WorkModeKey         NUMBER(2)  NOT NULL
);

CREATE TABLE ORG04_PostingLocation (
    PostingLocationKey  NUMBER(9)  NOT NULL,
    JobPostingKey       NUMBER(9)  NOT NULL,
    LocationKey         NUMBER(6)  NOT NULL,
    IsMainLocation      NUMBER(1)  NOT NULL
);

CREATE TABLE ORG04_Location (
    LocationKey  NUMBER(6)     NOT NULL,
    CityName     VARCHAR2(80)  NOT NULL,
    SIMCCode     CHAR(7),
    RegionKey    NUMBER(3),
    CountryKey   NUMBER(3)     NOT NULL
);

CREATE TABLE ORG04_Region (
    RegionKey   NUMBER(3)     NOT NULL,
    RegionName  VARCHAR2(80)  NOT NULL,
    RegionCode  CHAR(2),
    CountryKey  NUMBER(3)     NOT NULL
);

CREATE TABLE ORG04_Currency (
    CurrencyKey   NUMBER(3)     NOT NULL,
    CurrencyCode  CHAR(3)       NOT NULL,
    CurrencyName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG04_ContractType (
    ContractTypeKey   NUMBER(2)     NOT NULL,
    ContractTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG04_SalaryPeriod (
    SalaryPeriodKey   NUMBER(2)     NOT NULL,
    SalaryPeriodName  VARCHAR2(20)  NOT NULL
);

CREATE TABLE ORG04_PostingSalary (
    PostingSalaryKey  NUMBER(9)     NOT NULL,
    JobPostingKey     NUMBER(9)     NOT NULL,
    ContractTypeKey   NUMBER(2)     NOT NULL,
    SalaryFrom        NUMBER(10,2),
    SalaryTo          NUMBER(10,2),
    CurrencyKey       NUMBER(3),
    SalaryPeriodKey   NUMBER(2),
    IsGross           NUMBER(1),
    ValidFrom         TIMESTAMP     NOT NULL,
    ValidTo           TIMESTAMP,
    IsCurrent         NUMBER(1)     NOT NULL
);

CREATE TABLE ORG04_PostingBenefit (
    PostingBenefitKey  NUMBER(9)  NOT NULL,
    JobPostingKey      NUMBER(9)  NOT NULL,
    BenefitKey         NUMBER(4)  NOT NULL
);

CREATE TABLE ORG04_Benefit (
    BenefitKey          NUMBER(4)     NOT NULL,
    BenefitName         VARCHAR2(80)  NOT NULL,
    BenefitCategoryKey  NUMBER(2)     NOT NULL
);

CREATE TABLE ORG04_BenefitCategory (
    BenefitCategoryKey   NUMBER(2)     NOT NULL,
    BenefitCategoryName  VARCHAR2(30)  NOT NULL
);

COMMENT ON TABLE ORG04_PostingStatus IS 'Stan ogłoszenia.';
COMMENT ON COLUMN ORG04_PostingStatus.PostingStatusKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_PostingStatus.PostingStatusName IS 'Nazwa stanu';

COMMENT ON TABLE ORG04_SeniorityLevel IS 'Poziom stanowiska.';
COMMENT ON COLUMN ORG04_SeniorityLevel.SeniorityLevelKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_SeniorityLevel.SeniorityLevelName IS 'Nazwa poziomu';
COMMENT ON COLUMN ORG04_SeniorityLevel.SeniorityRank IS 'Kolejność poziomów (1 = najniższy)';

COMMENT ON TABLE ORG04_JobPosting IS 'Ogłoszenie o pracę opublikowane przez konto na platformie.';
COMMENT ON COLUMN ORG04_JobPosting.JobPostingKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_JobPosting.EmployerAccountKey IS 'Konto, które opublikowało ogłoszenie';
COMMENT ON COLUMN ORG04_JobPosting.ExternalPostingId IS 'Numer ogłoszenia w serwisie';
COMMENT ON COLUMN ORG04_JobPosting.PostingTitle IS 'Tytuł (aktualny)';
COMMENT ON COLUMN ORG04_JobPosting.PostingStatusKey IS 'Stan ogłoszenia';
COMMENT ON COLUMN ORG04_JobPosting.VacancyCount IS 'Ilu osób szuka';
COMMENT ON COLUMN ORG04_JobPosting.PublishedDate IS 'Data pierwszej publikacji';
COMMENT ON COLUMN ORG04_JobPosting.ExpiryDate IS 'Planowana data końca';
COMMENT ON COLUMN ORG04_JobPosting.RawRecordKey IS 'Rekord, z którego powstało ogłoszenie';

COMMENT ON TABLE ORG04_PostingSeniority IS 'Poziom stanowiska w ogłoszeniu – tabela łącząca, bo ogłoszenie bywa dla kilku poziomów naraz.';
COMMENT ON COLUMN ORG04_PostingSeniority.PostingSeniorityKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_PostingSeniority.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG04_PostingSeniority.SeniorityLevelKey IS 'Poziom';

COMMENT ON TABLE ORG04_WorkMode IS 'Tryb pracy.';
COMMENT ON COLUMN ORG04_WorkMode.WorkModeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_WorkMode.WorkModeName IS 'Nazwa trybu pracy';

COMMENT ON TABLE ORG04_PostingWorkMode IS 'Tryb pracy w ogłoszeniu – tabela łącząca, bo ogłoszenie daje kilka trybów do wyboru.';
COMMENT ON COLUMN ORG04_PostingWorkMode.PostingWorkModeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_PostingWorkMode.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG04_PostingWorkMode.WorkModeKey IS 'Tryb pracy';

COMMENT ON TABLE ORG04_PostingLocation IS 'Miejsce pracy w ogłoszeniu – tabela łącząca ogłoszenia z miejscowościami.';
COMMENT ON COLUMN ORG04_PostingLocation.PostingLocationKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_PostingLocation.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG04_PostingLocation.LocationKey IS 'Miejscowość';
COMMENT ON COLUMN ORG04_PostingLocation.IsMainLocation IS '1 = główne miejsce pracy';

COMMENT ON TABLE ORG04_Location IS 'Miejscowość – z urzędowym kodem TERYT, gdy leży w Polsce.';
COMMENT ON COLUMN ORG04_Location.LocationKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_Location.CityName IS 'Nazwa miejscowości';
COMMENT ON COLUMN ORG04_Location.SIMCCode IS 'Identyfikator miejscowości z rejestru TERYT (SIMC), np. 0950463 – Kraków (puste za granicą)';
COMMENT ON COLUMN ORG04_Location.RegionKey IS 'Województwo albo region (puste, gdy nie wiemy)';
COMMENT ON COLUMN ORG04_Location.CountryKey IS 'Kraj';

COMMENT ON TABLE ORG04_Region IS 'Województwo albo region – wybierane z listy, a nie wpisywane.';
COMMENT ON COLUMN ORG04_Region.RegionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_Region.RegionName IS 'Nazwa, np. małopolskie';
COMMENT ON COLUMN ORG04_Region.RegionCode IS 'Kod województwa z rejestru TERYT, np. 12 (puste za granicą)';
COMMENT ON COLUMN ORG04_Region.CountryKey IS 'Kraj';

COMMENT ON TABLE ORG04_Currency IS 'Waluta.';
COMMENT ON COLUMN ORG04_Currency.CurrencyKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_Currency.CurrencyCode IS 'Kod waluty ISO 4217, np. PLN';
COMMENT ON COLUMN ORG04_Currency.CurrencyName IS 'Nazwa waluty';

COMMENT ON TABLE ORG04_ContractType IS 'Rodzaj umowy.';
COMMENT ON COLUMN ORG04_ContractType.ContractTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_ContractType.ContractTypeName IS 'Nazwa rodzaju umowy';

COMMENT ON TABLE ORG04_SalaryPeriod IS 'Okres, za który podano kwotę.';
COMMENT ON COLUMN ORG04_SalaryPeriod.SalaryPeriodKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_SalaryPeriod.SalaryPeriodName IS 'Nazwa okresu';

COMMENT ON TABLE ORG04_PostingSalary IS 'Umowa z widełkami w ogłoszeniu – kilka umów na ogłoszenie, z historią zmian.';
COMMENT ON COLUMN ORG04_PostingSalary.PostingSalaryKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_PostingSalary.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG04_PostingSalary.ContractTypeKey IS 'Rodzaj umowy';
COMMENT ON COLUMN ORG04_PostingSalary.SalaryFrom IS 'Widełki od (puste = nie podano)';
COMMENT ON COLUMN ORG04_PostingSalary.SalaryTo IS 'Widełki do';
COMMENT ON COLUMN ORG04_PostingSalary.CurrencyKey IS 'Waluta (puste, gdy brak kwoty)';
COMMENT ON COLUMN ORG04_PostingSalary.SalaryPeriodKey IS 'Za jaki okres (puste, gdy brak kwoty)';
COMMENT ON COLUMN ORG04_PostingSalary.IsGross IS '1 = kwota brutto, 0 = netto';
COMMENT ON COLUMN ORG04_PostingSalary.ValidFrom IS 'Od kiedy ogłoszenie podawało te warunki';
COMMENT ON COLUMN ORG04_PostingSalary.ValidTo IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG04_PostingSalary.IsCurrent IS '1 = warunki aktualne';

COMMENT ON TABLE ORG04_PostingBenefit IS 'Benefit w ogłoszeniu – tabela łącząca ogłoszenia z benefitami.';
COMMENT ON COLUMN ORG04_PostingBenefit.PostingBenefitKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_PostingBenefit.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG04_PostingBenefit.BenefitKey IS 'Benefit';

COMMENT ON TABLE ORG04_Benefit IS 'Dodatek do pracy, np. prywatna opieka medyczna.';
COMMENT ON COLUMN ORG04_Benefit.BenefitKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_Benefit.BenefitName IS 'Nazwa benefitu';
COMMENT ON COLUMN ORG04_Benefit.BenefitCategoryKey IS 'Grupa benefitu';

COMMENT ON TABLE ORG04_BenefitCategory IS 'Grupa benefitów.';
COMMENT ON COLUMN ORG04_BenefitCategory.BenefitCategoryKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_BenefitCategory.BenefitCategoryName IS 'Nazwa grupy';

ALTER TABLE ORG04_PostingStatus ADD CONSTRAINT ORG04_PostingStatus_PK PRIMARY KEY (PostingStatusKey);
ALTER TABLE ORG04_PostingStatus ADD CONSTRAINT ORG04_PostingStatus_PostingStatusName_UN UNIQUE (PostingStatusName);
ALTER TABLE ORG04_SeniorityLevel ADD CONSTRAINT ORG04_SeniorityLevel_PK PRIMARY KEY (SeniorityLevelKey);
ALTER TABLE ORG04_SeniorityLevel ADD CONSTRAINT ORG04_SeniorityLevel_SeniorityLevelName_UN UNIQUE (SeniorityLevelName);
ALTER TABLE ORG04_JobPosting ADD CONSTRAINT ORG04_JobPosting_PK PRIMARY KEY (JobPostingKey);
ALTER TABLE ORG04_JobPosting ADD CONSTRAINT ORG04_JobPosting_UN UNIQUE (EmployerAccountKey, ExternalPostingId);
ALTER TABLE ORG04_JobPosting ADD CONSTRAINT ORG04_JobPosting_CK1 CHECK (ExpiryDate IS NULL OR ExpiryDate >= PublishedDate);
ALTER TABLE ORG04_JobPosting ADD CONSTRAINT ORG04_JobPosting_CK2 CHECK (VacancyCount > 0);
ALTER TABLE ORG04_PostingSeniority ADD CONSTRAINT ORG04_PostingSeniority_PK PRIMARY KEY (PostingSeniorityKey);
ALTER TABLE ORG04_PostingSeniority ADD CONSTRAINT ORG04_PostingSeniority_UN UNIQUE (JobPostingKey, SeniorityLevelKey);
ALTER TABLE ORG04_WorkMode ADD CONSTRAINT ORG04_WorkMode_PK PRIMARY KEY (WorkModeKey);
ALTER TABLE ORG04_WorkMode ADD CONSTRAINT ORG04_WorkMode_WorkModeName_UN UNIQUE (WorkModeName);
ALTER TABLE ORG04_PostingWorkMode ADD CONSTRAINT ORG04_PostingWorkMode_PK PRIMARY KEY (PostingWorkModeKey);
ALTER TABLE ORG04_PostingWorkMode ADD CONSTRAINT ORG04_PostingWorkMode_UN UNIQUE (JobPostingKey, WorkModeKey);
ALTER TABLE ORG04_PostingLocation ADD CONSTRAINT ORG04_PostingLocation_PK PRIMARY KEY (PostingLocationKey);
ALTER TABLE ORG04_PostingLocation ADD CONSTRAINT ORG04_PostingLocation_UN UNIQUE (JobPostingKey, LocationKey);
ALTER TABLE ORG04_PostingLocation ADD CONSTRAINT ORG04_PostingLocation_IsMainLocation_CK CHECK (IsMainLocation IN (0, 1));
ALTER TABLE ORG04_Location ADD CONSTRAINT ORG04_Location_PK PRIMARY KEY (LocationKey);
ALTER TABLE ORG04_Location ADD CONSTRAINT ORG04_Location_SIMCCode_UN UNIQUE (SIMCCode);
ALTER TABLE ORG04_Location ADD CONSTRAINT ORG04_Location_CK1 CHECK (REGEXP_LIKE(SIMCCode, '^[0-9]{7}$'));
ALTER TABLE ORG04_Region ADD CONSTRAINT ORG04_Region_PK PRIMARY KEY (RegionKey);
ALTER TABLE ORG04_Region ADD CONSTRAINT ORG04_Region_UN1 UNIQUE (CountryKey, RegionName);
ALTER TABLE ORG04_Region ADD CONSTRAINT ORG04_Region_UN2 UNIQUE (CountryKey, RegionCode);
ALTER TABLE ORG04_Region ADD CONSTRAINT ORG04_Region_CK1 CHECK (REGEXP_LIKE(RegionCode, '^[0-9]{2}$'));
ALTER TABLE ORG04_Currency ADD CONSTRAINT ORG04_Currency_PK PRIMARY KEY (CurrencyKey);
ALTER TABLE ORG04_Currency ADD CONSTRAINT ORG04_Currency_CurrencyCode_UN UNIQUE (CurrencyCode);
ALTER TABLE ORG04_Currency ADD CONSTRAINT ORG04_Currency_CK1 CHECK (REGEXP_LIKE(CurrencyCode, '^[A-Z]{3}$'));
ALTER TABLE ORG04_ContractType ADD CONSTRAINT ORG04_ContractType_PK PRIMARY KEY (ContractTypeKey);
ALTER TABLE ORG04_ContractType ADD CONSTRAINT ORG04_ContractType_ContractTypeName_UN UNIQUE (ContractTypeName);
ALTER TABLE ORG04_SalaryPeriod ADD CONSTRAINT ORG04_SalaryPeriod_PK PRIMARY KEY (SalaryPeriodKey);
ALTER TABLE ORG04_SalaryPeriod ADD CONSTRAINT ORG04_SalaryPeriod_SalaryPeriodName_UN UNIQUE (SalaryPeriodName);
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_PK PRIMARY KEY (PostingSalaryKey);
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_IsGross_CK CHECK (IsGross IN (0, 1));
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_CK1 CHECK (SalaryFrom IS NULL OR SalaryTo IS NULL OR SalaryFrom <= SalaryTo);
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_CK2 CHECK (SalaryFrom >= 0 AND SalaryTo >= 0);
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_CK3 CHECK ((SalaryFrom IS NULL AND SalaryTo IS NULL) OR (CurrencyKey IS NOT NULL AND SalaryPeriodKey IS NOT NULL));
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_CK4 CHECK (ValidTo IS NULL OR ValidTo > ValidFrom);
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_CK5 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG04_PostingBenefit ADD CONSTRAINT ORG04_PostingBenefit_PK PRIMARY KEY (PostingBenefitKey);
ALTER TABLE ORG04_PostingBenefit ADD CONSTRAINT ORG04_PostingBenefit_UN UNIQUE (JobPostingKey, BenefitKey);
ALTER TABLE ORG04_Benefit ADD CONSTRAINT ORG04_Benefit_PK PRIMARY KEY (BenefitKey);
ALTER TABLE ORG04_Benefit ADD CONSTRAINT ORG04_Benefit_BenefitName_UN UNIQUE (BenefitName);
ALTER TABLE ORG04_BenefitCategory ADD CONSTRAINT ORG04_BenefitCategory_PK PRIMARY KEY (BenefitCategoryKey);
ALTER TABLE ORG04_BenefitCategory ADD CONSTRAINT ORG04_BenefitCategory_BenefitCategoryName_UN UNIQUE (BenefitCategoryName);

ALTER TABLE ORG04_JobPosting ADD CONSTRAINT ORG04_JobPosting_PostingStatus_FK FOREIGN KEY (PostingStatusKey) REFERENCES ORG04_PostingStatus (PostingStatusKey);
ALTER TABLE ORG04_PostingSeniority ADD CONSTRAINT ORG04_PostingSeniority_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG04_PostingSeniority ADD CONSTRAINT ORG04_PostingSeniority_SeniorityLevel_FK FOREIGN KEY (SeniorityLevelKey) REFERENCES ORG04_SeniorityLevel (SeniorityLevelKey);
ALTER TABLE ORG04_PostingWorkMode ADD CONSTRAINT ORG04_PostingWorkMode_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG04_PostingWorkMode ADD CONSTRAINT ORG04_PostingWorkMode_WorkMode_FK FOREIGN KEY (WorkModeKey) REFERENCES ORG04_WorkMode (WorkModeKey);
ALTER TABLE ORG04_PostingLocation ADD CONSTRAINT ORG04_PostingLocation_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG04_PostingLocation ADD CONSTRAINT ORG04_PostingLocation_Location_FK FOREIGN KEY (LocationKey) REFERENCES ORG04_Location (LocationKey);
ALTER TABLE ORG04_Location ADD CONSTRAINT ORG04_Location_Region_FK FOREIGN KEY (RegionKey) REFERENCES ORG04_Region (RegionKey);
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_ContractType_FK FOREIGN KEY (ContractTypeKey) REFERENCES ORG04_ContractType (ContractTypeKey);
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_Currency_FK FOREIGN KEY (CurrencyKey) REFERENCES ORG04_Currency (CurrencyKey);
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_SalaryPeriod_FK FOREIGN KEY (SalaryPeriodKey) REFERENCES ORG04_SalaryPeriod (SalaryPeriodKey);
ALTER TABLE ORG04_PostingBenefit ADD CONSTRAINT ORG04_PostingBenefit_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG04_PostingBenefit ADD CONSTRAINT ORG04_PostingBenefit_Benefit_FK FOREIGN KEY (BenefitKey) REFERENCES ORG04_Benefit (BenefitKey);
ALTER TABLE ORG04_Benefit ADD CONSTRAINT ORG04_Benefit_BenefitCategory_FK FOREIGN KEY (BenefitCategoryKey) REFERENCES ORG04_BenefitCategory (BenefitCategoryKey);
