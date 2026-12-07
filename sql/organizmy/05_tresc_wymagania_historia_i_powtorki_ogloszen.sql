-- Organizm 5: Treść, wymagania, historia i powtórki ogłoszeń
-- Wymagania i obowiązki, wersje treści i zdarzenia ogłoszenia, podobne ogłoszenia i ich rodziny.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.

CREATE TABLE ORG05_RequirementLevel (
    RequirementLevelKey   NUMBER(1)     NOT NULL,
    RequirementLevelName  VARCHAR2(20)  NOT NULL
);

CREATE TABLE ORG05_PostingResponsibility (
    PostingResponsibilityKey  NUMBER(9)      NOT NULL,
    JobPostingKey             NUMBER(9)      NOT NULL,
    ResponsibilityText        VARCHAR2(400)  NOT NULL,
    ExtractionMethodKey       NUMBER(2)      NOT NULL
);

CREATE TABLE ORG05_ProficiencyLevel (
    ProficiencyLevelKey   NUMBER(3)     NOT NULL,
    ProficiencyLevelName  VARCHAR2(40)  NOT NULL,
    SkillCategoryKey      NUMBER(2)     NOT NULL,
    ProficiencyRank       NUMBER(2)     NOT NULL
);

CREATE TABLE ORG05_PostingRequirement (
    PostingRequirementKey  NUMBER(9)  NOT NULL,
    JobPostingKey          NUMBER(9)  NOT NULL,
    SkillKey               NUMBER(5)  NOT NULL,
    RequirementLevelKey    NUMBER(1)  NOT NULL,
    ProficiencyLevelKey    NUMBER(3),
    MinYearsExperience     NUMBER(2),
    ExtractionMethodKey    NUMBER(2)  NOT NULL
);

CREATE TABLE ORG05_ExtractionMethod (
    ExtractionMethodKey   NUMBER(2)     NOT NULL,
    ExtractionMethodName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG05_SkillCategory (
    SkillCategoryKey   NUMBER(2)     NOT NULL,
    SkillCategoryName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG05_Skill (
    SkillKey          NUMBER(5)     NOT NULL,
    SkillName         VARCHAR2(80)  NOT NULL,
    SkillCategoryKey  NUMBER(2)     NOT NULL
);

CREATE TABLE ORG05_SkillSynonym (
    SkillSynonymKey  NUMBER(6)     NOT NULL,
    SkillKey         NUMBER(5)     NOT NULL,
    SynonymText      VARCHAR2(80)  NOT NULL
);

CREATE TABLE ORG05_EventSource (
    EventSourceKey   NUMBER(1)     NOT NULL,
    EventSourceName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG05_PostingEventType (
    PostingEventTypeKey   NUMBER(2)     NOT NULL,
    PostingEventTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG05_PostingEvent (
    PostingEventKey      NUMBER(10)  NOT NULL,
    JobPostingKey        NUMBER(9)   NOT NULL,
    PostingEventTypeKey  NUMBER(2)   NOT NULL,
    EventSourceKey       NUMBER(1)   NOT NULL,
    OccurredAt           TIMESTAMP   NOT NULL,
    DataDeliveryKey      NUMBER(10),
    SystemUserKey        NUMBER(7)
);

CREATE TABLE ORG05_PostingVersion (
    PostingVersionKey  NUMBER(9)      NOT NULL,
    JobPostingKey      NUMBER(9)      NOT NULL,
    VersionNumber      NUMBER(3)      NOT NULL,
    VersionTitle       VARCHAR2(200)  NOT NULL,
    OriginalText       CLOB           NOT NULL,
    CleanText          CLOB,
    TextHash           VARCHAR2(64)   NOT NULL,
    ValidFrom          TIMESTAMP      NOT NULL,
    ValidTo            TIMESTAMP,
    IsCurrent          NUMBER(1)      NOT NULL
);

CREATE TABLE ORG05_BoilerplatePattern (
    BoilerplatePatternKey  NUMBER(6)       NOT NULL,
    BoilerplateTypeKey     NUMBER(2)       NOT NULL,
    PatternText            VARCHAR2(1000)  NOT NULL,
    EmployerKey            NUMBER(7)
);

CREATE TABLE ORG05_VersionBoilerplate (
    VersionBoilerplateKey  NUMBER(10)  NOT NULL,
    PostingVersionKey      NUMBER(9)   NOT NULL,
    BoilerplatePatternKey  NUMBER(6)   NOT NULL
);

CREATE TABLE ORG05_BoilerplateType (
    BoilerplateTypeKey   NUMBER(2)     NOT NULL,
    BoilerplateTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG05_SimilarityType (
    SimilarityTypeKey   NUMBER(2)     NOT NULL,
    SimilarityTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG05_SimilarityMethod (
    SimilarityMethodKey   NUMBER(2)     NOT NULL,
    SimilarityMethodName  VARCHAR2(60)  NOT NULL
);

CREATE TABLE ORG05_SimilarityMethodVersion (
    SimilarityMethodVersionKey  NUMBER(3)     NOT NULL,
    SimilarityMethodKey         NUMBER(2)     NOT NULL,
    VersionLabel                VARCHAR2(20)  NOT NULL,
    ValidFrom                   DATE          NOT NULL,
    ValidTo                     DATE,
    IsCurrent                   NUMBER(1)     NOT NULL
);

CREATE TABLE ORG05_SimilarityPair (
    SimilarityPairKey           NUMBER(10)   NOT NULL,
    FirstJobPostingKey          NUMBER(9)    NOT NULL,
    SecondJobPostingKey         NUMBER(9)    NOT NULL,
    SimilarityTypeKey           NUMBER(2)    NOT NULL,
    SimilarityMethodVersionKey  NUMBER(3)    NOT NULL,
    SimilarityScore             NUMBER(4,3)  NOT NULL,
    DetectedAt                  TIMESTAMP    NOT NULL
);

CREATE TABLE ORG05_FamilyMember (
    FamilyMemberKey   NUMBER(9)  NOT NULL,
    PostingFamilyKey  NUMBER(8)  NOT NULL,
    JobPostingKey     NUMBER(9)  NOT NULL,
    AddedAt           TIMESTAMP  NOT NULL,
    RemovedAt         TIMESTAMP,
    IsCurrent         NUMBER(1)  NOT NULL
);

CREATE TABLE ORG05_PostingFamily (
    PostingFamilyKey  NUMBER(8)      NOT NULL,
    EmployerKey       NUMBER(7)      NOT NULL,
    FamilyLabel       VARCHAR2(200)  NOT NULL,
    FirstSeenDate     DATE           NOT NULL,
    LastSeenDate      DATE           NOT NULL
);

CREATE TABLE ORG05_FamilyLifecycle (
    FamilyLifecycleKey     NUMBER(10)  NOT NULL,
    PostingFamilyKey       NUMBER(8)   NOT NULL,
    CalculatedOn           DATE        NOT NULL,
    PublicationCount       NUMBER(4)   NOT NULL,
    VisibleDays            NUMBER(5)   NOT NULL,
    GapCount               NUMBER(4)   NOT NULL,
    RefreshCount           NUMBER(5)   NOT NULL,
    PlatformCount          NUMBER(3)   NOT NULL,
    SeniorityVariantCount  NUMBER(2)   NOT NULL
);

COMMENT ON TABLE ORG05_RequirementLevel IS 'Ważność wymagania.';
COMMENT ON COLUMN ORG05_RequirementLevel.RequirementLevelKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_RequirementLevel.RequirementLevelName IS 'Nazwa ważności';

COMMENT ON TABLE ORG05_PostingResponsibility IS 'Obowiązek opisany w ogłoszeniu.';
COMMENT ON COLUMN ORG05_PostingResponsibility.PostingResponsibilityKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_PostingResponsibility.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG05_PostingResponsibility.ResponsibilityText IS 'Treść obowiązku';
COMMENT ON COLUMN ORG05_PostingResponsibility.ExtractionMethodKey IS 'Skąd wiemy';

COMMENT ON TABLE ORG05_ProficiencyLevel IS 'Poziom znajomości – każda grupa umiejętności ma własną skalę.';
COMMENT ON COLUMN ORG05_ProficiencyLevel.ProficiencyLevelKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_ProficiencyLevel.ProficiencyLevelName IS 'Nazwa poziomu, np. B2';
COMMENT ON COLUMN ORG05_ProficiencyLevel.SkillCategoryKey IS 'Dla jakiej grupy umiejętności';
COMMENT ON COLUMN ORG05_ProficiencyLevel.ProficiencyRank IS 'Kolejność w skali (1 = najniższy)';

COMMENT ON TABLE ORG05_PostingRequirement IS 'Wymaganie w ogłoszeniu.';
COMMENT ON COLUMN ORG05_PostingRequirement.PostingRequirementKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_PostingRequirement.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG05_PostingRequirement.SkillKey IS 'Umiejętność';
COMMENT ON COLUMN ORG05_PostingRequirement.RequirementLevelKey IS 'Wymagane czy mile widziane';
COMMENT ON COLUMN ORG05_PostingRequirement.ProficiencyLevelKey IS 'Poziom (bywa niepodany)';
COMMENT ON COLUMN ORG05_PostingRequirement.MinYearsExperience IS 'Minimalne doświadczenie w latach';
COMMENT ON COLUMN ORG05_PostingRequirement.ExtractionMethodKey IS 'Skąd wiemy';

COMMENT ON TABLE ORG05_ExtractionMethod IS 'Skąd pochodzi informacja.';
COMMENT ON COLUMN ORG05_ExtractionMethod.ExtractionMethodKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_ExtractionMethod.ExtractionMethodName IS 'Nazwa źródła informacji';

COMMENT ON TABLE ORG05_SkillCategory IS 'Grupa umiejętności.';
COMMENT ON COLUMN ORG05_SkillCategory.SkillCategoryKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_SkillCategory.SkillCategoryName IS 'Nazwa grupy';

COMMENT ON TABLE ORG05_Skill IS 'Umiejętność albo kwalifikacja.';
COMMENT ON COLUMN ORG05_Skill.SkillKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_Skill.SkillName IS 'Nazwa';
COMMENT ON COLUMN ORG05_Skill.SkillCategoryKey IS 'Grupa';

COMMENT ON TABLE ORG05_SkillSynonym IS 'Inny zapis tej samej umiejętności.';
COMMENT ON COLUMN ORG05_SkillSynonym.SkillSynonymKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_SkillSynonym.SkillKey IS 'Umiejętność';
COMMENT ON COLUMN ORG05_SkillSynonym.SynonymText IS 'Zapis spotykany w ogłoszeniach';

COMMENT ON TABLE ORG05_EventSource IS 'Kto powiedział nam o zdarzeniu.';
COMMENT ON COLUMN ORG05_EventSource.EventSourceKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_EventSource.EventSourceName IS 'Nazwa źródła zdarzenia';

COMMENT ON TABLE ORG05_PostingEventType IS 'Rodzaj zdarzenia w życiu ogłoszenia.';
COMMENT ON COLUMN ORG05_PostingEventType.PostingEventTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_PostingEventType.PostingEventTypeName IS 'Nazwa zdarzenia';

COMMENT ON TABLE ORG05_PostingEvent IS 'Zdarzenie w życiu ogłoszenia – tylko dopisujemy, nic nie zmieniamy.';
COMMENT ON COLUMN ORG05_PostingEvent.PostingEventKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_PostingEvent.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG05_PostingEvent.PostingEventTypeKey IS 'Co się stało';
COMMENT ON COLUMN ORG05_PostingEvent.EventSourceKey IS 'Skąd wiemy';
COMMENT ON COLUMN ORG05_PostingEvent.OccurredAt IS 'Kiedy';
COMMENT ON COLUMN ORG05_PostingEvent.DataDeliveryKey IS 'W której dostawie przyszła informacja';
COMMENT ON COLUMN ORG05_PostingEvent.SystemUserKey IS 'Kto wpisał zdarzenie ręcznie (puste = platforma albo program)';

COMMENT ON TABLE ORG05_PostingVersion IS 'Wersja treści ogłoszenia – każda edycja to nowy wiersz, aktualna jest jedna.';
COMMENT ON COLUMN ORG05_PostingVersion.PostingVersionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_PostingVersion.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG05_PostingVersion.VersionNumber IS 'Numer wersji (1, 2, 3…)';
COMMENT ON COLUMN ORG05_PostingVersion.VersionTitle IS 'Tytuł w tej wersji';
COMMENT ON COLUMN ORG05_PostingVersion.OriginalText IS 'Treść tak, jak przyszła';
COMMENT ON COLUMN ORG05_PostingVersion.CleanText IS 'Treść bez stopek i klauzul';
COMMENT ON COLUMN ORG05_PostingVersion.TextHash IS 'Skrót treści – szybkie porównanie wersji';
COMMENT ON COLUMN ORG05_PostingVersion.ValidFrom IS 'Od kiedy treść była taka';
COMMENT ON COLUMN ORG05_PostingVersion.ValidTo IS 'Do kiedy (puste = aktualna)';
COMMENT ON COLUMN ORG05_PostingVersion.IsCurrent IS '1 = wersja aktualna';

COMMENT ON TABLE ORG05_BoilerplatePattern IS 'Powtarzalny fragment tekstu do rozpoznania w ogłoszeniach.';
COMMENT ON COLUMN ORG05_BoilerplatePattern.BoilerplatePatternKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_BoilerplatePattern.BoilerplateTypeKey IS 'Rodzaj fragmentu';
COMMENT ON COLUMN ORG05_BoilerplatePattern.PatternText IS 'Treść albo wzorzec fragmentu';
COMMENT ON COLUMN ORG05_BoilerplatePattern.EmployerKey IS 'Firma, której to fragment (puste = wzorzec ogólny)';

COMMENT ON TABLE ORG05_VersionBoilerplate IS 'Fragment znaleziony w wersji ogłoszenia – tabela łącząca.';
COMMENT ON COLUMN ORG05_VersionBoilerplate.VersionBoilerplateKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_VersionBoilerplate.PostingVersionKey IS 'Wersja ogłoszenia';
COMMENT ON COLUMN ORG05_VersionBoilerplate.BoilerplatePatternKey IS 'Znaleziony fragment';

COMMENT ON TABLE ORG05_BoilerplateType IS 'Rodzaj powtarzalnego fragmentu.';
COMMENT ON COLUMN ORG05_BoilerplateType.BoilerplateTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_BoilerplateType.BoilerplateTypeName IS 'Nazwa rodzaju fragmentu';

COMMENT ON TABLE ORG05_SimilarityType IS 'Rodzaj powtórki.';
COMMENT ON COLUMN ORG05_SimilarityType.SimilarityTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_SimilarityType.SimilarityTypeName IS 'Nazwa rodzaju powtórki';

COMMENT ON TABLE ORG05_SimilarityMethod IS 'Metoda liczenia podobieństwa – nazwa wybierana z listy.';
COMMENT ON COLUMN ORG05_SimilarityMethod.SimilarityMethodKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_SimilarityMethod.SimilarityMethodName IS 'Nazwa metody';

COMMENT ON TABLE ORG05_SimilarityMethodVersion IS 'Wersja metody liczenia podobieństwa – z jednej wersji każdej metody korzystamy teraz.';
COMMENT ON COLUMN ORG05_SimilarityMethodVersion.SimilarityMethodVersionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_SimilarityMethodVersion.SimilarityMethodKey IS 'Metoda';
COMMENT ON COLUMN ORG05_SimilarityMethodVersion.VersionLabel IS 'Wersja, np. 1.0';
COMMENT ON COLUMN ORG05_SimilarityMethodVersion.ValidFrom IS 'Od kiedy używana';
COMMENT ON COLUMN ORG05_SimilarityMethodVersion.ValidTo IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG05_SimilarityMethodVersion.IsCurrent IS '1 = wersja używana teraz';

COMMENT ON TABLE ORG05_SimilarityPair IS 'Para podobnych ogłoszeń – dwa klucze obce do tej samej tabeli.';
COMMENT ON COLUMN ORG05_SimilarityPair.SimilarityPairKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_SimilarityPair.FirstJobPostingKey IS 'Pierwsze ogłoszenie (wcześniejsze)';
COMMENT ON COLUMN ORG05_SimilarityPair.SecondJobPostingKey IS 'Drugie ogłoszenie';
COMMENT ON COLUMN ORG05_SimilarityPair.SimilarityTypeKey IS 'Rodzaj powtórki';
COMMENT ON COLUMN ORG05_SimilarityPair.SimilarityMethodVersionKey IS 'Metoda w konkretnej wersji';
COMMENT ON COLUMN ORG05_SimilarityPair.SimilarityScore IS 'Podobieństwo od 0 do 1';
COMMENT ON COLUMN ORG05_SimilarityPair.DetectedAt IS 'Kiedy wykryto';

COMMENT ON TABLE ORG05_FamilyMember IS 'Ogłoszenie w rodzinie – przypisanie w czasie; w danej chwili ogłoszenie jest najwyżej w jednej rodzinie.';
COMMENT ON COLUMN ORG05_FamilyMember.FamilyMemberKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_FamilyMember.PostingFamilyKey IS 'Rodzina';
COMMENT ON COLUMN ORG05_FamilyMember.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG05_FamilyMember.AddedAt IS 'Kiedy dołączono do rodziny';
COMMENT ON COLUMN ORG05_FamilyMember.RemovedAt IS 'Kiedy przeniesiono do innej rodziny (puste = nadal)';
COMMENT ON COLUMN ORG05_FamilyMember.IsCurrent IS '1 = członkostwo aktualne';

COMMENT ON TABLE ORG05_PostingFamily IS 'Rodzina ogłoszeń – to samo stanowisko jednej firmy w czasie.';
COMMENT ON COLUMN ORG05_PostingFamily.PostingFamilyKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_PostingFamily.EmployerKey IS 'Firma';
COMMENT ON COLUMN ORG05_PostingFamily.FamilyLabel IS 'Opis stanowiska, np. „Księgowa, Kraków”';
COMMENT ON COLUMN ORG05_PostingFamily.FirstSeenDate IS 'Pierwsza publikacja';
COMMENT ON COLUMN ORG05_PostingFamily.LastSeenDate IS 'Ostatnia publikacja';

COMMENT ON TABLE ORG05_FamilyLifecycle IS 'Historia rodziny policzona na dany dzień.';
COMMENT ON COLUMN ORG05_FamilyLifecycle.FamilyLifecycleKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_FamilyLifecycle.PostingFamilyKey IS 'Rodzina';
COMMENT ON COLUMN ORG05_FamilyLifecycle.CalculatedOn IS 'Dzień obliczenia';
COMMENT ON COLUMN ORG05_FamilyLifecycle.PublicationCount IS 'Ile razy publikowano';
COMMENT ON COLUMN ORG05_FamilyLifecycle.VisibleDays IS 'Ile dni łącznie było widoczne';
COMMENT ON COLUMN ORG05_FamilyLifecycle.GapCount IS 'Ile razy znikało i wracało';
COMMENT ON COLUMN ORG05_FamilyLifecycle.RefreshCount IS 'Ile razy odświeżano';
COMMENT ON COLUMN ORG05_FamilyLifecycle.PlatformCount IS 'Na ilu platformach';
COMMENT ON COLUMN ORG05_FamilyLifecycle.SeniorityVariantCount IS 'Ile różnych poziomów stanowiska';

ALTER TABLE ORG05_RequirementLevel ADD CONSTRAINT ORG05_RequirementLevel_PK PRIMARY KEY (RequirementLevelKey);
ALTER TABLE ORG05_RequirementLevel ADD CONSTRAINT ORG05_RequirementLevel_RequirementLevelName_UN UNIQUE (RequirementLevelName);
ALTER TABLE ORG05_PostingResponsibility ADD CONSTRAINT ORG05_PostingResponsibility_PK PRIMARY KEY (PostingResponsibilityKey);
ALTER TABLE ORG05_ProficiencyLevel ADD CONSTRAINT ORG05_ProficiencyLevel_PK PRIMARY KEY (ProficiencyLevelKey);
ALTER TABLE ORG05_ProficiencyLevel ADD CONSTRAINT ORG05_ProficiencyLevel_UN UNIQUE (SkillCategoryKey, ProficiencyLevelName);
ALTER TABLE ORG05_PostingRequirement ADD CONSTRAINT ORG05_PostingRequirement_PK PRIMARY KEY (PostingRequirementKey);
ALTER TABLE ORG05_PostingRequirement ADD CONSTRAINT ORG05_PostingRequirement_UN UNIQUE (JobPostingKey, SkillKey);
ALTER TABLE ORG05_PostingRequirement ADD CONSTRAINT ORG05_PostingRequirement_CK1 CHECK (MinYearsExperience >= 0);
ALTER TABLE ORG05_ExtractionMethod ADD CONSTRAINT ORG05_ExtractionMethod_PK PRIMARY KEY (ExtractionMethodKey);
ALTER TABLE ORG05_ExtractionMethod ADD CONSTRAINT ORG05_ExtractionMethod_ExtractionMethodName_UN UNIQUE (ExtractionMethodName);
ALTER TABLE ORG05_SkillCategory ADD CONSTRAINT ORG05_SkillCategory_PK PRIMARY KEY (SkillCategoryKey);
ALTER TABLE ORG05_SkillCategory ADD CONSTRAINT ORG05_SkillCategory_SkillCategoryName_UN UNIQUE (SkillCategoryName);
ALTER TABLE ORG05_Skill ADD CONSTRAINT ORG05_Skill_PK PRIMARY KEY (SkillKey);
ALTER TABLE ORG05_Skill ADD CONSTRAINT ORG05_Skill_SkillName_UN UNIQUE (SkillName);
ALTER TABLE ORG05_SkillSynonym ADD CONSTRAINT ORG05_SkillSynonym_PK PRIMARY KEY (SkillSynonymKey);
ALTER TABLE ORG05_SkillSynonym ADD CONSTRAINT ORG05_SkillSynonym_SynonymText_UN UNIQUE (SynonymText);
ALTER TABLE ORG05_EventSource ADD CONSTRAINT ORG05_EventSource_PK PRIMARY KEY (EventSourceKey);
ALTER TABLE ORG05_EventSource ADD CONSTRAINT ORG05_EventSource_EventSourceName_UN UNIQUE (EventSourceName);
ALTER TABLE ORG05_PostingEventType ADD CONSTRAINT ORG05_PostingEventType_PK PRIMARY KEY (PostingEventTypeKey);
ALTER TABLE ORG05_PostingEventType ADD CONSTRAINT ORG05_PostingEventType_PostingEventTypeName_UN UNIQUE (PostingEventTypeName);
ALTER TABLE ORG05_PostingEvent ADD CONSTRAINT ORG05_PostingEvent_PK PRIMARY KEY (PostingEventKey);
ALTER TABLE ORG05_PostingVersion ADD CONSTRAINT ORG05_PostingVersion_PK PRIMARY KEY (PostingVersionKey);
ALTER TABLE ORG05_PostingVersion ADD CONSTRAINT ORG05_PostingVersion_UN UNIQUE (JobPostingKey, VersionNumber);
ALTER TABLE ORG05_PostingVersion ADD CONSTRAINT ORG05_PostingVersion_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG05_PostingVersion ADD CONSTRAINT ORG05_PostingVersion_CK1 CHECK (ValidTo IS NULL OR ValidTo > ValidFrom);
ALTER TABLE ORG05_PostingVersion ADD CONSTRAINT ORG05_PostingVersion_CK2 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG05_BoilerplatePattern ADD CONSTRAINT ORG05_BoilerplatePattern_PK PRIMARY KEY (BoilerplatePatternKey);
ALTER TABLE ORG05_VersionBoilerplate ADD CONSTRAINT ORG05_VersionBoilerplate_PK PRIMARY KEY (VersionBoilerplateKey);
ALTER TABLE ORG05_VersionBoilerplate ADD CONSTRAINT ORG05_VersionBoilerplate_UN UNIQUE (PostingVersionKey, BoilerplatePatternKey);
ALTER TABLE ORG05_BoilerplateType ADD CONSTRAINT ORG05_BoilerplateType_PK PRIMARY KEY (BoilerplateTypeKey);
ALTER TABLE ORG05_BoilerplateType ADD CONSTRAINT ORG05_BoilerplateType_BoilerplateTypeName_UN UNIQUE (BoilerplateTypeName);
ALTER TABLE ORG05_SimilarityType ADD CONSTRAINT ORG05_SimilarityType_PK PRIMARY KEY (SimilarityTypeKey);
ALTER TABLE ORG05_SimilarityType ADD CONSTRAINT ORG05_SimilarityType_SimilarityTypeName_UN UNIQUE (SimilarityTypeName);
ALTER TABLE ORG05_SimilarityMethod ADD CONSTRAINT ORG05_SimilarityMethod_PK PRIMARY KEY (SimilarityMethodKey);
ALTER TABLE ORG05_SimilarityMethod ADD CONSTRAINT ORG05_SimilarityMethod_SimilarityMethodName_UN UNIQUE (SimilarityMethodName);
ALTER TABLE ORG05_SimilarityMethodVersion ADD CONSTRAINT ORG05_SimilarityMethodVersion_PK PRIMARY KEY (SimilarityMethodVersionKey);
ALTER TABLE ORG05_SimilarityMethodVersion ADD CONSTRAINT ORG05_SimilarityMethodVersion_UN UNIQUE (SimilarityMethodKey, VersionLabel);
ALTER TABLE ORG05_SimilarityMethodVersion ADD CONSTRAINT ORG05_SimilarityMethodVersion_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG05_SimilarityMethodVersion ADD CONSTRAINT ORG05_SimilarityMethodVersion_CK1 CHECK (ValidTo IS NULL OR ValidTo >= ValidFrom);
ALTER TABLE ORG05_SimilarityMethodVersion ADD CONSTRAINT ORG05_SimilarityMethodVersion_CK2 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG05_SimilarityPair ADD CONSTRAINT ORG05_SimilarityPair_PK PRIMARY KEY (SimilarityPairKey);
ALTER TABLE ORG05_SimilarityPair ADD CONSTRAINT ORG05_SimilarityPair_UN UNIQUE (FirstJobPostingKey, SecondJobPostingKey, SimilarityMethodVersionKey);
ALTER TABLE ORG05_SimilarityPair ADD CONSTRAINT ORG05_SimilarityPair_CK1 CHECK (FirstJobPostingKey < SecondJobPostingKey);
ALTER TABLE ORG05_SimilarityPair ADD CONSTRAINT ORG05_SimilarityPair_CK2 CHECK (SimilarityScore BETWEEN 0 AND 1);
ALTER TABLE ORG05_FamilyMember ADD CONSTRAINT ORG05_FamilyMember_PK PRIMARY KEY (FamilyMemberKey);
ALTER TABLE ORG05_FamilyMember ADD CONSTRAINT ORG05_FamilyMember_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG05_FamilyMember ADD CONSTRAINT ORG05_FamilyMember_CK1 CHECK (RemovedAt IS NULL OR RemovedAt >= AddedAt);
ALTER TABLE ORG05_FamilyMember ADD CONSTRAINT ORG05_FamilyMember_CK2 CHECK (IsCurrent = 1 OR RemovedAt IS NOT NULL);
ALTER TABLE ORG05_PostingFamily ADD CONSTRAINT ORG05_PostingFamily_PK PRIMARY KEY (PostingFamilyKey);
ALTER TABLE ORG05_PostingFamily ADD CONSTRAINT ORG05_PostingFamily_CK1 CHECK (LastSeenDate >= FirstSeenDate);
ALTER TABLE ORG05_FamilyLifecycle ADD CONSTRAINT ORG05_FamilyLifecycle_PK PRIMARY KEY (FamilyLifecycleKey);
ALTER TABLE ORG05_FamilyLifecycle ADD CONSTRAINT ORG05_FamilyLifecycle_UN UNIQUE (PostingFamilyKey, CalculatedOn);
ALTER TABLE ORG05_FamilyLifecycle ADD CONSTRAINT ORG05_FamilyLifecycle_CK1 CHECK (PublicationCount >= 0 AND VisibleDays >= 0 AND GapCount >= 0 AND RefreshCount >= 0 AND PlatformCount >= 0 AND SeniorityVariantCount >= 0);

ALTER TABLE ORG05_PostingResponsibility ADD CONSTRAINT ORG05_PostingResponsibility_ExtractionMethod_FK FOREIGN KEY (ExtractionMethodKey) REFERENCES ORG05_ExtractionMethod (ExtractionMethodKey);
ALTER TABLE ORG05_ProficiencyLevel ADD CONSTRAINT ORG05_ProficiencyLevel_SkillCategory_FK FOREIGN KEY (SkillCategoryKey) REFERENCES ORG05_SkillCategory (SkillCategoryKey);
ALTER TABLE ORG05_PostingRequirement ADD CONSTRAINT ORG05_PostingRequirement_Skill_FK FOREIGN KEY (SkillKey) REFERENCES ORG05_Skill (SkillKey);
ALTER TABLE ORG05_PostingRequirement ADD CONSTRAINT ORG05_PostingRequirement_RequirementLevel_FK FOREIGN KEY (RequirementLevelKey) REFERENCES ORG05_RequirementLevel (RequirementLevelKey);
ALTER TABLE ORG05_PostingRequirement ADD CONSTRAINT ORG05_PostingRequirement_ProficiencyLevel_FK FOREIGN KEY (ProficiencyLevelKey) REFERENCES ORG05_ProficiencyLevel (ProficiencyLevelKey);
ALTER TABLE ORG05_PostingRequirement ADD CONSTRAINT ORG05_PostingRequirement_ExtractionMethod_FK FOREIGN KEY (ExtractionMethodKey) REFERENCES ORG05_ExtractionMethod (ExtractionMethodKey);
ALTER TABLE ORG05_Skill ADD CONSTRAINT ORG05_Skill_SkillCategory_FK FOREIGN KEY (SkillCategoryKey) REFERENCES ORG05_SkillCategory (SkillCategoryKey);
ALTER TABLE ORG05_SkillSynonym ADD CONSTRAINT ORG05_SkillSynonym_Skill_FK FOREIGN KEY (SkillKey) REFERENCES ORG05_Skill (SkillKey);
ALTER TABLE ORG05_PostingEvent ADD CONSTRAINT ORG05_PostingEvent_PostingEventType_FK FOREIGN KEY (PostingEventTypeKey) REFERENCES ORG05_PostingEventType (PostingEventTypeKey);
ALTER TABLE ORG05_PostingEvent ADD CONSTRAINT ORG05_PostingEvent_EventSource_FK FOREIGN KEY (EventSourceKey) REFERENCES ORG05_EventSource (EventSourceKey);
ALTER TABLE ORG05_BoilerplatePattern ADD CONSTRAINT ORG05_BoilerplatePattern_BoilerplateType_FK FOREIGN KEY (BoilerplateTypeKey) REFERENCES ORG05_BoilerplateType (BoilerplateTypeKey);
ALTER TABLE ORG05_VersionBoilerplate ADD CONSTRAINT ORG05_VersionBoilerplate_PostingVersion_FK FOREIGN KEY (PostingVersionKey) REFERENCES ORG05_PostingVersion (PostingVersionKey);
ALTER TABLE ORG05_VersionBoilerplate ADD CONSTRAINT ORG05_VersionBoilerplate_BoilerplatePattern_FK FOREIGN KEY (BoilerplatePatternKey) REFERENCES ORG05_BoilerplatePattern (BoilerplatePatternKey);
ALTER TABLE ORG05_SimilarityMethodVersion ADD CONSTRAINT ORG05_SimilarityMethodVersion_SimilarityMethod_FK FOREIGN KEY (SimilarityMethodKey) REFERENCES ORG05_SimilarityMethod (SimilarityMethodKey);
ALTER TABLE ORG05_SimilarityPair ADD CONSTRAINT ORG05_SimilarityPair_SimilarityType_FK FOREIGN KEY (SimilarityTypeKey) REFERENCES ORG05_SimilarityType (SimilarityTypeKey);
ALTER TABLE ORG05_SimilarityPair ADD CONSTRAINT ORG05_SimilarityPair_SimilarityMethodVersion_FK FOREIGN KEY (SimilarityMethodVersionKey) REFERENCES ORG05_SimilarityMethodVersion (SimilarityMethodVersionKey);
ALTER TABLE ORG05_FamilyMember ADD CONSTRAINT ORG05_FamilyMember_PostingFamily_FK FOREIGN KEY (PostingFamilyKey) REFERENCES ORG05_PostingFamily (PostingFamilyKey);
ALTER TABLE ORG05_FamilyLifecycle ADD CONSTRAINT ORG05_FamilyLifecycle_PostingFamily_FK FOREIGN KEY (PostingFamilyKey) REFERENCES ORG05_PostingFamily (PostingFamilyKey);

-- Unikalne tylko w części wierszy, np. jeden aktualny wiersz (unikalny indeks funkcyjny).
CREATE UNIQUE INDEX ORG05_PostingVersion_UX ON ORG05_PostingVersion (CASE WHEN IsCurrent = 1 THEN JobPostingKey END);
CREATE UNIQUE INDEX ORG05_SimilarityMethodVersion_UX ON ORG05_SimilarityMethodVersion (CASE WHEN IsCurrent = 1 THEN SimilarityMethodKey END);
CREATE UNIQUE INDEX ORG05_FamilyMember_UX ON ORG05_FamilyMember (CASE WHEN IsCurrent = 1 THEN JobPostingKey END);

-- Przykładowe wiersze: w słownikach to warianty, o które pytaliśmy („jakie mogą być warianty?”).
INSERT INTO ORG05_RequirementLevel (RequirementLevelKey, RequirementLevelName) VALUES (1, 'Wymagane');
INSERT INTO ORG05_RequirementLevel (RequirementLevelKey, RequirementLevelName) VALUES (2, 'Mile widziane');
INSERT INTO ORG05_ExtractionMethod (ExtractionMethodKey, ExtractionMethodName) VALUES (1, 'Pole z API platformy');
INSERT INTO ORG05_ExtractionMethod (ExtractionMethodKey, ExtractionMethodName) VALUES (2, 'Reguła tekstowa');
INSERT INTO ORG05_ExtractionMethod (ExtractionMethodKey, ExtractionMethodName) VALUES (3, 'Model AI');
INSERT INTO ORG05_ExtractionMethod (ExtractionMethodKey, ExtractionMethodName) VALUES (4, 'Wpisane ręcznie');
INSERT INTO ORG05_SkillCategory (SkillCategoryKey, SkillCategoryName) VALUES (1, 'Technologia lub narzędzie');
INSERT INTO ORG05_SkillCategory (SkillCategoryKey, SkillCategoryName) VALUES (2, 'Umiejętność miękka');
INSERT INTO ORG05_SkillCategory (SkillCategoryKey, SkillCategoryName) VALUES (3, 'Język obcy');
INSERT INTO ORG05_SkillCategory (SkillCategoryKey, SkillCategoryName) VALUES (4, 'Wykształcenie');
INSERT INTO ORG05_SkillCategory (SkillCategoryKey, SkillCategoryName) VALUES (5, 'Certyfikat');
INSERT INTO ORG05_SkillCategory (SkillCategoryKey, SkillCategoryName) VALUES (6, 'Uprawnienie');
INSERT INTO ORG05_ProficiencyLevel (ProficiencyLevelKey, ProficiencyLevelName, SkillCategoryKey, ProficiencyRank) VALUES (1, 'A2', 3, 2);
INSERT INTO ORG05_ProficiencyLevel (ProficiencyLevelKey, ProficiencyLevelName, SkillCategoryKey, ProficiencyRank) VALUES (2, 'B1', 3, 3);
INSERT INTO ORG05_ProficiencyLevel (ProficiencyLevelKey, ProficiencyLevelName, SkillCategoryKey, ProficiencyRank) VALUES (3, 'B2', 3, 4);
INSERT INTO ORG05_ProficiencyLevel (ProficiencyLevelKey, ProficiencyLevelName, SkillCategoryKey, ProficiencyRank) VALUES (4, 'C1', 3, 5);
INSERT INTO ORG05_ProficiencyLevel (ProficiencyLevelKey, ProficiencyLevelName, SkillCategoryKey, ProficiencyRank) VALUES (5, 'Podstawowy', 1, 1);
INSERT INTO ORG05_ProficiencyLevel (ProficiencyLevelKey, ProficiencyLevelName, SkillCategoryKey, ProficiencyRank) VALUES (6, 'Średniozaawansowany', 1, 2);
INSERT INTO ORG05_ProficiencyLevel (ProficiencyLevelKey, ProficiencyLevelName, SkillCategoryKey, ProficiencyRank) VALUES (7, 'Zaawansowany', 1, 3);
INSERT INTO ORG05_Skill (SkillKey, SkillName, SkillCategoryKey) VALUES (1, 'SQL', 1);
INSERT INTO ORG05_Skill (SkillKey, SkillName, SkillCategoryKey) VALUES (2, 'Język angielski', 3);
INSERT INTO ORG05_Skill (SkillKey, SkillName, SkillCategoryKey) VALUES (3, 'Komunikatywność', 2);
INSERT INTO ORG05_Skill (SkillKey, SkillName, SkillCategoryKey) VALUES (4, 'Wykształcenie wyższe', 4);
INSERT INTO ORG05_Skill (SkillKey, SkillName, SkillCategoryKey) VALUES (5, 'Prawo jazdy kat. B', 6);
INSERT INTO ORG05_SkillSynonym (SkillSynonymKey, SkillKey, SynonymText) VALUES (1, 2, 'angielski');
INSERT INTO ORG05_SkillSynonym (SkillSynonymKey, SkillKey, SynonymText) VALUES (2, 2, 'English');
INSERT INTO ORG05_SkillSynonym (SkillSynonymKey, SkillKey, SynonymText) VALUES (3, 1, 'język SQL');
INSERT INTO ORG05_EventSource (EventSourceKey, EventSourceName) VALUES (1, 'Zgłoszone przez platformę');
INSERT INTO ORG05_EventSource (EventSourceKey, EventSourceName) VALUES (2, 'Wykryte przez nas');
INSERT INTO ORG05_EventSource (EventSourceKey, EventSourceName) VALUES (3, 'Wpisane przez moderatora');
INSERT INTO ORG05_PostingEventType (PostingEventTypeKey, PostingEventTypeName) VALUES (1, 'Opublikowano');
INSERT INTO ORG05_PostingEventType (PostingEventTypeKey, PostingEventTypeName) VALUES (2, 'Edytowano treść');
INSERT INTO ORG05_PostingEventType (PostingEventTypeKey, PostingEventTypeName) VALUES (3, 'Odświeżono (podbito)');
INSERT INTO ORG05_PostingEventType (PostingEventTypeKey, PostingEventTypeName) VALUES (4, 'Wygasło');
INSERT INTO ORG05_PostingEventType (PostingEventTypeKey, PostingEventTypeName) VALUES (5, 'Zamknięto przed terminem');
INSERT INTO ORG05_PostingEventType (PostingEventTypeKey, PostingEventTypeName) VALUES (6, 'Opublikowano ponownie');
INSERT INTO ORG05_PostingEventType (PostingEventTypeKey, PostingEventTypeName) VALUES (7, 'Usunięto');
INSERT INTO ORG05_BoilerplateType (BoilerplateTypeKey, BoilerplateTypeName) VALUES (1, 'Stopka „O nas”');
INSERT INTO ORG05_BoilerplateType (BoilerplateTypeKey, BoilerplateTypeName) VALUES (2, 'Klauzula RODO');
INSERT INTO ORG05_BoilerplateType (BoilerplateTypeKey, BoilerplateTypeName) VALUES (3, 'Zgoda na przyszłe rekrutacje');
INSERT INTO ORG05_BoilerplateType (BoilerplateTypeKey, BoilerplateTypeName) VALUES (4, 'Formatowanie HTML');
INSERT INTO ORG05_SimilarityType (SimilarityTypeKey, SimilarityTypeName) VALUES (1, 'Dokładna kopia');
INSERT INTO ORG05_SimilarityType (SimilarityTypeKey, SimilarityTypeName) VALUES (2, 'Ta sama treść innymi słowami');
INSERT INTO ORG05_SimilarityType (SimilarityTypeKey, SimilarityTypeName) VALUES (3, 'Ten sam etat z innym poziomem');
INSERT INTO ORG05_SimilarityType (SimilarityTypeKey, SimilarityTypeName) VALUES (4, 'To samo ogłoszenie na innej platformie');
INSERT INTO ORG05_SimilarityMethod (SimilarityMethodKey, SimilarityMethodName) VALUES (1, 'Porównanie tekstu');
INSERT INTO ORG05_SimilarityMethod (SimilarityMethodKey, SimilarityMethodName) VALUES (2, 'Wektory znaczenia (model AI)');
INSERT INTO ORG05_SimilarityMethod (SimilarityMethodKey, SimilarityMethodName) VALUES (3, 'Porównanie cech ogłoszenia');
INSERT INTO ORG05_SimilarityMethodVersion (SimilarityMethodVersionKey, SimilarityMethodKey, VersionLabel, ValidFrom, ValidTo, IsCurrent) VALUES (1, 1, '1.0', DATE '2026-11-01', NULL, 1);
INSERT INTO ORG05_SimilarityMethodVersion (SimilarityMethodVersionKey, SimilarityMethodKey, VersionLabel, ValidFrom, ValidTo, IsCurrent) VALUES (2, 2, '1.0', DATE '2026-11-01', NULL, 1);
INSERT INTO ORG05_SimilarityMethodVersion (SimilarityMethodVersionKey, SimilarityMethodKey, VersionLabel, ValidFrom, ValidTo, IsCurrent) VALUES (3, 3, '1.0', DATE '2026-11-01', NULL, 1);
COMMIT;
