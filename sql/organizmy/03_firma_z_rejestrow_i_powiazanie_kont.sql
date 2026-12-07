-- Organizm 3: Firma z rejestrów i powiązanie kont
-- Prawdziwa firma z rejestrów publicznych i to, które konta na platformach do niej należą.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.

CREATE TABLE ORG03_LegalForm (
    LegalFormKey        NUMBER(2)     NOT NULL,
    LegalFormName       VARCHAR2(60)  NOT NULL,
    LegalFormShortName  VARCHAR2(20),
    LegalFormCode       CHAR(3)
);

CREATE TABLE ORG03_PKDClassification (
    PKDClassificationKey   NUMBER(1)     NOT NULL,
    PKDClassificationName  VARCHAR2(20)  NOT NULL,
    ValidFrom              DATE          NOT NULL
);

CREATE TABLE ORG03_PKDCode (
    PKDCodeKey            NUMBER(4)      NOT NULL,
    PKDSymbol             VARCHAR2(7)    NOT NULL,
    PKDName               VARCHAR2(250)  NOT NULL,
    PKDClassificationKey  NUMBER(1)      NOT NULL
);

CREATE TABLE ORG03_EmployerIdentifier (
    EmployerIdentifierKey  NUMBER(8)     NOT NULL,
    EmployerKey            NUMBER(7)     NOT NULL,
    IdentifierTypeKey      NUMBER(2)     NOT NULL,
    IdentifierValue        VARCHAR2(30)  NOT NULL,
    IsChecksumValid        NUMBER(1)     NOT NULL
);

CREATE TABLE ORG03_Employer (
    EmployerKey        NUMBER(7)      NOT NULL,
    OfficialName       VARCHAR2(250)  NOT NULL,
    LegalFormKey       NUMBER(2)      NOT NULL,
    CountryKey         NUMBER(3)      NOT NULL,
    EmployerStatusKey  NUMBER(2)      NOT NULL,
    RegistrationDate   DATE
);

CREATE TABLE ORG03_EmployerPKD (
    EmployerPKDKey  NUMBER(8)  NOT NULL,
    EmployerKey     NUMBER(7)  NOT NULL,
    PKDCodeKey      NUMBER(4)  NOT NULL,
    IsMainActivity  NUMBER(1)  NOT NULL,
    ValidFrom       DATE,
    ValidTo         DATE,
    IsCurrent       NUMBER(1)  NOT NULL
);

CREATE TABLE ORG03_IdentifierType (
    IdentifierTypeKey   NUMBER(2)     NOT NULL,
    IdentifierTypeName  VARCHAR2(40)  NOT NULL,
    ValueFormat         VARCHAR2(60)  NOT NULL
);

CREATE TABLE ORG03_RegistryCheck (
    RegistryCheckKey   NUMBER(9)      NOT NULL,
    EmployerKey        NUMBER(7)      NOT NULL,
    PublicRegistryKey  NUMBER(2)      NOT NULL,
    CheckedAt          TIMESTAMP      NOT NULL,
    WasFound           NUMBER(1)      NOT NULL,
    ReportedStatusKey  NUMBER(2),
    ReportedName       VARCHAR2(250)
);

CREATE TABLE ORG03_EmployerStatus (
    EmployerStatusKey   NUMBER(2)     NOT NULL,
    EmployerStatusName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG03_PublicRegistry (
    PublicRegistryKey   NUMBER(2)     NOT NULL,
    PublicRegistryName  VARCHAR2(60)  NOT NULL,
    IdentifierTypeKey   NUMBER(2)     NOT NULL,
    DailyQueryLimit     NUMBER(7)
);

CREATE TABLE ORG03_MatchMethod (
    MatchMethodKey   NUMBER(2)     NOT NULL,
    MatchMethodName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG03_LinkEvidence (
    LinkEvidenceKey         NUMBER(8)      NOT NULL,
    AccountEmployerLinkKey  NUMBER(8)      NOT NULL,
    EvidenceTypeKey         NUMBER(2)      NOT NULL,
    EvidenceValue           VARCHAR2(250)  NOT NULL
);

CREATE TABLE ORG03_AccountEmployerLink (
    AccountEmployerLinkKey  NUMBER(8)    NOT NULL,
    EmployerAccountKey      NUMBER(7)    NOT NULL,
    EmployerKey             NUMBER(7)    NOT NULL,
    MatchMethodKey          NUMBER(2)    NOT NULL,
    MatchConfidence         NUMBER(3,2)  NOT NULL,
    LinkedAt                TIMESTAMP    NOT NULL,
    UnlinkedAt              TIMESTAMP,
    IsActive                NUMBER(1)    NOT NULL
);

CREATE TABLE ORG03_AgencyClient (
    AgencyClientKey    NUMBER(6)  NOT NULL,
    AgencyEmployerKey  NUMBER(7)  NOT NULL,
    ClientEmployerKey  NUMBER(7)  NOT NULL,
    ValidFrom          DATE       NOT NULL,
    ValidTo            DATE,
    IsActive           NUMBER(1)  NOT NULL
);

CREATE TABLE ORG03_EvidenceType (
    EvidenceTypeKey   NUMBER(2)     NOT NULL,
    EvidenceTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG03_LinkChange (
    LinkChangeKey           NUMBER(8)      NOT NULL,
    AccountEmployerLinkKey  NUMBER(8)      NOT NULL,
    LinkChangeTypeKey       NUMBER(2)      NOT NULL,
    ChangedAt               TIMESTAMP      NOT NULL,
    ChangeReason            VARCHAR2(300),
    SystemUserKey           NUMBER(7)
);

CREATE TABLE ORG03_LinkChangeType (
    LinkChangeTypeKey   NUMBER(2)     NOT NULL,
    LinkChangeTypeName  VARCHAR2(40)  NOT NULL
);

COMMENT ON TABLE ORG03_LegalForm IS 'Forma prawna podmiotu.';
COMMENT ON COLUMN ORG03_LegalForm.LegalFormKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_LegalForm.LegalFormName IS 'Pełna nazwa formy prawnej';
COMMENT ON COLUMN ORG03_LegalForm.LegalFormShortName IS 'Skrót, np. sp. z o.o.';
COMMENT ON COLUMN ORG03_LegalForm.LegalFormCode IS 'Kod szczególnej formy prawnej z rejestru REGON, np. 117 – tekst, bo kody zaczynają się od zera (019, 048, 099)';

COMMENT ON TABLE ORG03_PKDClassification IS 'Wersja klasyfikacji PKD – wybierana z listy, a nie wpisywana.';
COMMENT ON COLUMN ORG03_PKDClassification.PKDClassificationKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_PKDClassification.PKDClassificationName IS 'Nazwa klasyfikacji';
COMMENT ON COLUMN ORG03_PKDClassification.ValidFrom IS 'Od kiedy obowiązuje';

COMMENT ON TABLE ORG03_PKDCode IS 'Rodzaj działalności z klasyfikacji PKD.';
COMMENT ON COLUMN ORG03_PKDCode.PKDCodeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_PKDCode.PKDSymbol IS 'Symbol, np. 52.10.B';
COMMENT ON COLUMN ORG03_PKDCode.PKDName IS 'Nazwa działalności';
COMMENT ON COLUMN ORG03_PKDCode.PKDClassificationKey IS 'Wersja klasyfikacji';

COMMENT ON TABLE ORG03_EmployerIdentifier IS 'Numer identyfikacyjny firmy – NIP, REGON, KRS albo numer zagraniczny.';
COMMENT ON COLUMN ORG03_EmployerIdentifier.EmployerIdentifierKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_EmployerIdentifier.EmployerKey IS 'Firma';
COMMENT ON COLUMN ORG03_EmployerIdentifier.IdentifierTypeKey IS 'Rodzaj numeru';
COMMENT ON COLUMN ORG03_EmployerIdentifier.IdentifierValue IS 'Numer – tekst, bo może zaczynać się od zera';
COMMENT ON COLUMN ORG03_EmployerIdentifier.IsChecksumValid IS '1 = numer przeszedł kontrolę sumy kontrolnej';

COMMENT ON TABLE ORG03_Employer IS 'Podmiot prawny – jeden wiersz to jedna prawdziwa firma. Dla niego liczymy Trust Score.';
COMMENT ON COLUMN ORG03_Employer.EmployerKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_Employer.OfficialName IS 'Nazwa urzędowa';
COMMENT ON COLUMN ORG03_Employer.LegalFormKey IS 'Forma prawna';
COMMENT ON COLUMN ORG03_Employer.CountryKey IS 'Kraj rejestracji';
COMMENT ON COLUMN ORG03_Employer.EmployerStatusKey IS 'Aktualny status';
COMMENT ON COLUMN ORG03_Employer.RegistrationDate IS 'Data wpisu do rejestru';

COMMENT ON TABLE ORG03_EmployerPKD IS 'Rodzaj działalności firmy – przypisanie w czasie firmy do kodu PKD.';
COMMENT ON COLUMN ORG03_EmployerPKD.EmployerPKDKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_EmployerPKD.EmployerKey IS 'Firma';
COMMENT ON COLUMN ORG03_EmployerPKD.PKDCodeKey IS 'Kod PKD';
COMMENT ON COLUMN ORG03_EmployerPKD.IsMainActivity IS '1 = działalność główna';
COMMENT ON COLUMN ORG03_EmployerPKD.ValidFrom IS 'Od kiedy firma prowadzi tę działalność (puste = nie wiemy)';
COMMENT ON COLUMN ORG03_EmployerPKD.ValidTo IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG03_EmployerPKD.IsCurrent IS '1 = działalność prowadzona teraz';

COMMENT ON TABLE ORG03_IdentifierType IS 'Rodzaj numeru identyfikacyjnego.';
COMMENT ON COLUMN ORG03_IdentifierType.IdentifierTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_IdentifierType.IdentifierTypeName IS 'Nazwa rodzaju numeru';
COMMENT ON COLUMN ORG03_IdentifierType.ValueFormat IS 'Jak wygląda poprawny numer';

COMMENT ON TABLE ORG03_RegistryCheck IS 'Jedno sprawdzenie firmy w jednym rejestrze. Nowe sprawdzenie to nowy wiersz.';
COMMENT ON COLUMN ORG03_RegistryCheck.RegistryCheckKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_RegistryCheck.EmployerKey IS 'Firma';
COMMENT ON COLUMN ORG03_RegistryCheck.PublicRegistryKey IS 'Rejestr';
COMMENT ON COLUMN ORG03_RegistryCheck.CheckedAt IS 'Kiedy sprawdzono';
COMMENT ON COLUMN ORG03_RegistryCheck.WasFound IS '1 = rejestr znalazł firmę';
COMMENT ON COLUMN ORG03_RegistryCheck.ReportedStatusKey IS 'Status podany przez rejestr';
COMMENT ON COLUMN ORG03_RegistryCheck.ReportedName IS 'Nazwa podana przez rejestr';

COMMENT ON TABLE ORG03_EmployerStatus IS 'Status firmy w rejestrze.';
COMMENT ON COLUMN ORG03_EmployerStatus.EmployerStatusKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_EmployerStatus.EmployerStatusName IS 'Nazwa statusu';

COMMENT ON TABLE ORG03_PublicRegistry IS 'Rejestr państwowy, w którym sprawdzamy firmy.';
COMMENT ON COLUMN ORG03_PublicRegistry.PublicRegistryKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_PublicRegistry.PublicRegistryName IS 'Nazwa rejestru';
COMMENT ON COLUMN ORG03_PublicRegistry.IdentifierTypeKey IS 'Po jakim numerze pytamy rejestr';
COMMENT ON COLUMN ORG03_PublicRegistry.DailyQueryLimit IS 'Ile zapytań dziennie pozwala rejestr';

COMMENT ON TABLE ORG03_MatchMethod IS 'Sposób, w jaki dopasowaliśmy konto do firmy.';
COMMENT ON COLUMN ORG03_MatchMethod.MatchMethodKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_MatchMethod.MatchMethodName IS 'Nazwa sposobu dopasowania';

COMMENT ON TABLE ORG03_LinkEvidence IS 'Dowód, na którym opiera się powiązanie.';
COMMENT ON COLUMN ORG03_LinkEvidence.LinkEvidenceKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_LinkEvidence.AccountEmployerLinkKey IS 'Powiązanie';
COMMENT ON COLUMN ORG03_LinkEvidence.EvidenceTypeKey IS 'Rodzaj dowodu';
COMMENT ON COLUMN ORG03_LinkEvidence.EvidenceValue IS 'Treść dowodu, np. „ten sam NIP w koncie i w KRS”';

COMMENT ON TABLE ORG03_AccountEmployerLink IS 'Powiązanie konta na platformie z firmą z rejestru – przypisanie w czasie; aktywne jest najwyżej jedno na konto.';
COMMENT ON COLUMN ORG03_AccountEmployerLink.AccountEmployerLinkKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_AccountEmployerLink.EmployerAccountKey IS 'Konto';
COMMENT ON COLUMN ORG03_AccountEmployerLink.EmployerKey IS 'Firma';
COMMENT ON COLUMN ORG03_AccountEmployerLink.MatchMethodKey IS 'Sposób dopasowania';
COMMENT ON COLUMN ORG03_AccountEmployerLink.MatchConfidence IS 'Pewność od 0 do 1';
COMMENT ON COLUMN ORG03_AccountEmployerLink.LinkedAt IS 'Kiedy połączono';
COMMENT ON COLUMN ORG03_AccountEmployerLink.UnlinkedAt IS 'Kiedy cofnięto (puste = obowiązuje)';
COMMENT ON COLUMN ORG03_AccountEmployerLink.IsActive IS '1 = powiązanie obowiązuje';

COMMENT ON TABLE ORG03_AgencyClient IS 'Agencja rekrutacyjna i firma, dla której rekrutuje – dwa klucze do tej samej tabeli, przypisanie w czasie.';
COMMENT ON COLUMN ORG03_AgencyClient.AgencyClientKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_AgencyClient.AgencyEmployerKey IS 'Agencja rekrutacyjna';
COMMENT ON COLUMN ORG03_AgencyClient.ClientEmployerKey IS 'Firma, dla której agencja rekrutuje';
COMMENT ON COLUMN ORG03_AgencyClient.ValidFrom IS 'Od kiedy';
COMMENT ON COLUMN ORG03_AgencyClient.ValidTo IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG03_AgencyClient.IsActive IS '1 = współpraca trwa';

COMMENT ON TABLE ORG03_EvidenceType IS 'Rodzaj dowodu powiązania.';
COMMENT ON COLUMN ORG03_EvidenceType.EvidenceTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_EvidenceType.EvidenceTypeName IS 'Nazwa rodzaju dowodu';

COMMENT ON TABLE ORG03_LinkChange IS 'Zmiana powiązania – historia połączeń i rozłączeń, z autorem.';
COMMENT ON COLUMN ORG03_LinkChange.LinkChangeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_LinkChange.AccountEmployerLinkKey IS 'Powiązanie';
COMMENT ON COLUMN ORG03_LinkChange.LinkChangeTypeKey IS 'Co zmieniono';
COMMENT ON COLUMN ORG03_LinkChange.ChangedAt IS 'Kiedy';
COMMENT ON COLUMN ORG03_LinkChange.ChangeReason IS 'Dlaczego';
COMMENT ON COLUMN ORG03_LinkChange.SystemUserKey IS 'Kto zmienił (puste = program)';

COMMENT ON TABLE ORG03_LinkChangeType IS 'Rodzaj zmiany powiązania.';
COMMENT ON COLUMN ORG03_LinkChangeType.LinkChangeTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_LinkChangeType.LinkChangeTypeName IS 'Nazwa rodzaju zmiany';

ALTER TABLE ORG03_LegalForm ADD CONSTRAINT ORG03_LegalForm_PK PRIMARY KEY (LegalFormKey);
ALTER TABLE ORG03_LegalForm ADD CONSTRAINT ORG03_LegalForm_LegalFormName_UN UNIQUE (LegalFormName);
ALTER TABLE ORG03_LegalForm ADD CONSTRAINT ORG03_LegalForm_LegalFormCode_UN UNIQUE (LegalFormCode);
ALTER TABLE ORG03_LegalForm ADD CONSTRAINT ORG03_LegalForm_CK1 CHECK (REGEXP_LIKE(LegalFormCode, '^[0-9]{3}$'));
ALTER TABLE ORG03_PKDClassification ADD CONSTRAINT ORG03_PKDClassification_PK PRIMARY KEY (PKDClassificationKey);
ALTER TABLE ORG03_PKDClassification ADD CONSTRAINT ORG03_PKDClassification_PKDClassificationName_UN UNIQUE (PKDClassificationName);
ALTER TABLE ORG03_PKDCode ADD CONSTRAINT ORG03_PKDCode_PK PRIMARY KEY (PKDCodeKey);
ALTER TABLE ORG03_PKDCode ADD CONSTRAINT ORG03_PKDCode_UN UNIQUE (PKDSymbol, PKDClassificationKey);
ALTER TABLE ORG03_PKDCode ADD CONSTRAINT ORG03_PKDCode_CK1 CHECK (REGEXP_LIKE(PKDSymbol, '^[0-9]{2}\.[0-9]{2}\.[A-Z]$'));
ALTER TABLE ORG03_EmployerIdentifier ADD CONSTRAINT ORG03_EmployerIdentifier_PK PRIMARY KEY (EmployerIdentifierKey);
ALTER TABLE ORG03_EmployerIdentifier ADD CONSTRAINT ORG03_EmployerIdentifier_UN UNIQUE (IdentifierTypeKey, IdentifierValue);
ALTER TABLE ORG03_EmployerIdentifier ADD CONSTRAINT ORG03_EmployerIdentifier_IsChecksumValid_CK CHECK (IsChecksumValid IN (0, 1));
ALTER TABLE ORG03_Employer ADD CONSTRAINT ORG03_Employer_PK PRIMARY KEY (EmployerKey);
ALTER TABLE ORG03_EmployerPKD ADD CONSTRAINT ORG03_EmployerPKD_PK PRIMARY KEY (EmployerPKDKey);
ALTER TABLE ORG03_EmployerPKD ADD CONSTRAINT ORG03_EmployerPKD_IsMainActivity_CK CHECK (IsMainActivity IN (0, 1));
ALTER TABLE ORG03_EmployerPKD ADD CONSTRAINT ORG03_EmployerPKD_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG03_EmployerPKD ADD CONSTRAINT ORG03_EmployerPKD_CK1 CHECK (ValidTo IS NULL OR ValidTo >= ValidFrom);
ALTER TABLE ORG03_EmployerPKD ADD CONSTRAINT ORG03_EmployerPKD_CK2 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG03_IdentifierType ADD CONSTRAINT ORG03_IdentifierType_PK PRIMARY KEY (IdentifierTypeKey);
ALTER TABLE ORG03_IdentifierType ADD CONSTRAINT ORG03_IdentifierType_IdentifierTypeName_UN UNIQUE (IdentifierTypeName);
ALTER TABLE ORG03_RegistryCheck ADD CONSTRAINT ORG03_RegistryCheck_PK PRIMARY KEY (RegistryCheckKey);
ALTER TABLE ORG03_RegistryCheck ADD CONSTRAINT ORG03_RegistryCheck_WasFound_CK CHECK (WasFound IN (0, 1));
ALTER TABLE ORG03_EmployerStatus ADD CONSTRAINT ORG03_EmployerStatus_PK PRIMARY KEY (EmployerStatusKey);
ALTER TABLE ORG03_EmployerStatus ADD CONSTRAINT ORG03_EmployerStatus_EmployerStatusName_UN UNIQUE (EmployerStatusName);
ALTER TABLE ORG03_PublicRegistry ADD CONSTRAINT ORG03_PublicRegistry_PK PRIMARY KEY (PublicRegistryKey);
ALTER TABLE ORG03_PublicRegistry ADD CONSTRAINT ORG03_PublicRegistry_PublicRegistryName_UN UNIQUE (PublicRegistryName);
ALTER TABLE ORG03_MatchMethod ADD CONSTRAINT ORG03_MatchMethod_PK PRIMARY KEY (MatchMethodKey);
ALTER TABLE ORG03_MatchMethod ADD CONSTRAINT ORG03_MatchMethod_MatchMethodName_UN UNIQUE (MatchMethodName);
ALTER TABLE ORG03_LinkEvidence ADD CONSTRAINT ORG03_LinkEvidence_PK PRIMARY KEY (LinkEvidenceKey);
ALTER TABLE ORG03_AccountEmployerLink ADD CONSTRAINT ORG03_AccountEmployerLink_PK PRIMARY KEY (AccountEmployerLinkKey);
ALTER TABLE ORG03_AccountEmployerLink ADD CONSTRAINT ORG03_AccountEmployerLink_IsActive_CK CHECK (IsActive IN (0, 1));
ALTER TABLE ORG03_AccountEmployerLink ADD CONSTRAINT ORG03_AccountEmployerLink_CK1 CHECK (MatchConfidence BETWEEN 0 AND 1);
ALTER TABLE ORG03_AccountEmployerLink ADD CONSTRAINT ORG03_AccountEmployerLink_CK2 CHECK (UnlinkedAt IS NULL OR UnlinkedAt >= LinkedAt);
ALTER TABLE ORG03_AccountEmployerLink ADD CONSTRAINT ORG03_AccountEmployerLink_CK3 CHECK (IsActive = 1 OR UnlinkedAt IS NOT NULL);
ALTER TABLE ORG03_AgencyClient ADD CONSTRAINT ORG03_AgencyClient_PK PRIMARY KEY (AgencyClientKey);
ALTER TABLE ORG03_AgencyClient ADD CONSTRAINT ORG03_AgencyClient_UN UNIQUE (AgencyEmployerKey, ClientEmployerKey, ValidFrom);
ALTER TABLE ORG03_AgencyClient ADD CONSTRAINT ORG03_AgencyClient_IsActive_CK CHECK (IsActive IN (0, 1));
ALTER TABLE ORG03_AgencyClient ADD CONSTRAINT ORG03_AgencyClient_CK1 CHECK (AgencyEmployerKey <> ClientEmployerKey);
ALTER TABLE ORG03_AgencyClient ADD CONSTRAINT ORG03_AgencyClient_CK2 CHECK (ValidTo IS NULL OR ValidTo >= ValidFrom);
ALTER TABLE ORG03_AgencyClient ADD CONSTRAINT ORG03_AgencyClient_CK3 CHECK (IsActive = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG03_EvidenceType ADD CONSTRAINT ORG03_EvidenceType_PK PRIMARY KEY (EvidenceTypeKey);
ALTER TABLE ORG03_EvidenceType ADD CONSTRAINT ORG03_EvidenceType_EvidenceTypeName_UN UNIQUE (EvidenceTypeName);
ALTER TABLE ORG03_LinkChange ADD CONSTRAINT ORG03_LinkChange_PK PRIMARY KEY (LinkChangeKey);
ALTER TABLE ORG03_LinkChangeType ADD CONSTRAINT ORG03_LinkChangeType_PK PRIMARY KEY (LinkChangeTypeKey);
ALTER TABLE ORG03_LinkChangeType ADD CONSTRAINT ORG03_LinkChangeType_LinkChangeTypeName_UN UNIQUE (LinkChangeTypeName);

ALTER TABLE ORG03_PKDCode ADD CONSTRAINT ORG03_PKDCode_PKDClassification_FK FOREIGN KEY (PKDClassificationKey) REFERENCES ORG03_PKDClassification (PKDClassificationKey);
ALTER TABLE ORG03_EmployerIdentifier ADD CONSTRAINT ORG03_EmployerIdentifier_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG03_EmployerIdentifier ADD CONSTRAINT ORG03_EmployerIdentifier_IdentifierType_FK FOREIGN KEY (IdentifierTypeKey) REFERENCES ORG03_IdentifierType (IdentifierTypeKey);
ALTER TABLE ORG03_Employer ADD CONSTRAINT ORG03_Employer_LegalForm_FK FOREIGN KEY (LegalFormKey) REFERENCES ORG03_LegalForm (LegalFormKey);
ALTER TABLE ORG03_Employer ADD CONSTRAINT ORG03_Employer_EmployerStatus_FK FOREIGN KEY (EmployerStatusKey) REFERENCES ORG03_EmployerStatus (EmployerStatusKey);
ALTER TABLE ORG03_EmployerPKD ADD CONSTRAINT ORG03_EmployerPKD_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG03_EmployerPKD ADD CONSTRAINT ORG03_EmployerPKD_PKDCode_FK FOREIGN KEY (PKDCodeKey) REFERENCES ORG03_PKDCode (PKDCodeKey);
ALTER TABLE ORG03_RegistryCheck ADD CONSTRAINT ORG03_RegistryCheck_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG03_RegistryCheck ADD CONSTRAINT ORG03_RegistryCheck_PublicRegistry_FK FOREIGN KEY (PublicRegistryKey) REFERENCES ORG03_PublicRegistry (PublicRegistryKey);
ALTER TABLE ORG03_RegistryCheck ADD CONSTRAINT ORG03_RegistryCheck_EmployerStatus_FK FOREIGN KEY (ReportedStatusKey) REFERENCES ORG03_EmployerStatus (EmployerStatusKey);
ALTER TABLE ORG03_PublicRegistry ADD CONSTRAINT ORG03_PublicRegistry_IdentifierType_FK FOREIGN KEY (IdentifierTypeKey) REFERENCES ORG03_IdentifierType (IdentifierTypeKey);
ALTER TABLE ORG03_LinkEvidence ADD CONSTRAINT ORG03_LinkEvidence_AccountEmployerLink_FK FOREIGN KEY (AccountEmployerLinkKey) REFERENCES ORG03_AccountEmployerLink (AccountEmployerLinkKey);
ALTER TABLE ORG03_LinkEvidence ADD CONSTRAINT ORG03_LinkEvidence_EvidenceType_FK FOREIGN KEY (EvidenceTypeKey) REFERENCES ORG03_EvidenceType (EvidenceTypeKey);
ALTER TABLE ORG03_AccountEmployerLink ADD CONSTRAINT ORG03_AccountEmployerLink_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG03_AccountEmployerLink ADD CONSTRAINT ORG03_AccountEmployerLink_MatchMethod_FK FOREIGN KEY (MatchMethodKey) REFERENCES ORG03_MatchMethod (MatchMethodKey);
ALTER TABLE ORG03_AgencyClient ADD CONSTRAINT ORG03_AgencyClient_AgencyEmployerKey_FK FOREIGN KEY (AgencyEmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG03_AgencyClient ADD CONSTRAINT ORG03_AgencyClient_ClientEmployerKey_FK FOREIGN KEY (ClientEmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG03_LinkChange ADD CONSTRAINT ORG03_LinkChange_AccountEmployerLink_FK FOREIGN KEY (AccountEmployerLinkKey) REFERENCES ORG03_AccountEmployerLink (AccountEmployerLinkKey);
ALTER TABLE ORG03_LinkChange ADD CONSTRAINT ORG03_LinkChange_LinkChangeType_FK FOREIGN KEY (LinkChangeTypeKey) REFERENCES ORG03_LinkChangeType (LinkChangeTypeKey);

-- Unikalne tylko w części wierszy, np. jeden aktualny wiersz (unikalny indeks funkcyjny).
CREATE UNIQUE INDEX ORG03_EmployerPKD_UX1 ON ORG03_EmployerPKD (CASE WHEN IsCurrent = 1 THEN EmployerKey END, CASE WHEN IsCurrent = 1 THEN PKDCodeKey END);
CREATE UNIQUE INDEX ORG03_EmployerPKD_UX2 ON ORG03_EmployerPKD (CASE WHEN IsCurrent = 1 AND IsMainActivity = 1 THEN EmployerKey END);
CREATE UNIQUE INDEX ORG03_AccountEmployerLink_UX ON ORG03_AccountEmployerLink (CASE WHEN IsActive = 1 THEN EmployerAccountKey END);
CREATE UNIQUE INDEX ORG03_AgencyClient_UX ON ORG03_AgencyClient (CASE WHEN IsActive = 1 THEN AgencyEmployerKey END, CASE WHEN IsActive = 1 THEN ClientEmployerKey END);

-- Przykładowe wiersze: w słownikach to warianty, o które pytaliśmy („jakie mogą być warianty?”).
INSERT INTO ORG03_LegalForm (LegalFormKey, LegalFormName, LegalFormShortName, LegalFormCode) VALUES (1, 'Spółka z ograniczoną odpowiedzialnością', 'sp. z o.o.', '117');
INSERT INTO ORG03_LegalForm (LegalFormKey, LegalFormName, LegalFormShortName, LegalFormCode) VALUES (2, 'Spółka akcyjna', 'S.A.', '116');
INSERT INTO ORG03_LegalForm (LegalFormKey, LegalFormName, LegalFormShortName, LegalFormCode) VALUES (3, 'Jednoosobowa działalność gospodarcza', 'JDG', '099');
INSERT INTO ORG03_LegalForm (LegalFormKey, LegalFormName, LegalFormShortName, LegalFormCode) VALUES (4, 'Spółka cywilna', 's.c.', '019');
INSERT INTO ORG03_LegalForm (LegalFormKey, LegalFormName, LegalFormShortName, LegalFormCode) VALUES (5, 'Spółka jawna', 'sp.j.', '118');
INSERT INTO ORG03_LegalForm (LegalFormKey, LegalFormName, LegalFormShortName, LegalFormCode) VALUES (6, 'Fundacja', NULL, '048');
INSERT INTO ORG03_LegalForm (LegalFormKey, LegalFormName, LegalFormShortName, LegalFormCode) VALUES (7, 'Stowarzyszenie', NULL, '155');
INSERT INTO ORG03_LegalForm (LegalFormKey, LegalFormName, LegalFormShortName, LegalFormCode) VALUES (8, 'Jednostka sektora publicznego', NULL, NULL);
INSERT INTO ORG03_LegalForm (LegalFormKey, LegalFormName, LegalFormShortName, LegalFormCode) VALUES (9, 'Firma zagraniczna', NULL, NULL);
INSERT INTO ORG03_PKDClassification (PKDClassificationKey, PKDClassificationName, ValidFrom) VALUES (1, 'PKD 2007', DATE '2008-01-01');
INSERT INTO ORG03_PKDClassification (PKDClassificationKey, PKDClassificationName, ValidFrom) VALUES (2, 'PKD 2025', DATE '2025-01-01');
INSERT INTO ORG03_EmployerStatus (EmployerStatusKey, EmployerStatusName) VALUES (1, 'Aktywna');
INSERT INTO ORG03_EmployerStatus (EmployerStatusKey, EmployerStatusName) VALUES (2, 'Zawieszona');
INSERT INTO ORG03_EmployerStatus (EmployerStatusKey, EmployerStatusName) VALUES (3, 'W likwidacji');
INSERT INTO ORG03_EmployerStatus (EmployerStatusKey, EmployerStatusName) VALUES (4, 'W upadłości');
INSERT INTO ORG03_EmployerStatus (EmployerStatusKey, EmployerStatusName) VALUES (5, 'Wykreślona');
INSERT INTO ORG03_EmployerStatus (EmployerStatusKey, EmployerStatusName) VALUES (6, 'Nieznaleziona w rejestrze');
INSERT INTO ORG03_IdentifierType (IdentifierTypeKey, IdentifierTypeName, ValueFormat) VALUES (1, 'NIP', '10 cyfr, ostatnia to suma kontrolna');
INSERT INTO ORG03_IdentifierType (IdentifierTypeKey, IdentifierTypeName, ValueFormat) VALUES (2, 'REGON', '9 albo 14 cyfr');
INSERT INTO ORG03_IdentifierType (IdentifierTypeKey, IdentifierTypeName, ValueFormat) VALUES (3, 'KRS', '10 cyfr');
INSERT INTO ORG03_IdentifierType (IdentifierTypeKey, IdentifierTypeName, ValueFormat) VALUES (4, 'Numer VAT UE', 'kod kraju i numer');
INSERT INTO ORG03_IdentifierType (IdentifierTypeKey, IdentifierTypeName, ValueFormat) VALUES (5, 'Zagraniczny numer rejestrowy', 'dowolny');
INSERT INTO ORG03_PublicRegistry (PublicRegistryKey, PublicRegistryName, IdentifierTypeKey, DailyQueryLimit) VALUES (1, 'Krajowy Rejestr Sądowy (KRS)', 3, NULL);
INSERT INTO ORG03_PublicRegistry (PublicRegistryKey, PublicRegistryName, IdentifierTypeKey, DailyQueryLimit) VALUES (2, 'CEIDG', 1, NULL);
INSERT INTO ORG03_PublicRegistry (PublicRegistryKey, PublicRegistryName, IdentifierTypeKey, DailyQueryLimit) VALUES (3, 'Rejestr REGON (GUS)', 2, NULL);
INSERT INTO ORG03_PublicRegistry (PublicRegistryKey, PublicRegistryName, IdentifierTypeKey, DailyQueryLimit) VALUES (4, 'Biała lista podatników VAT', 1, NULL);
INSERT INTO ORG03_PublicRegistry (PublicRegistryKey, PublicRegistryName, IdentifierTypeKey, DailyQueryLimit) VALUES (5, 'VIES – rejestr VAT UE', 4, NULL);
INSERT INTO ORG03_MatchMethod (MatchMethodKey, MatchMethodName) VALUES (1, 'Ten sam NIP');
INSERT INTO ORG03_MatchMethod (MatchMethodKey, MatchMethodName) VALUES (2, 'Podobna nazwa i ta sama strona www');
INSERT INTO ORG03_MatchMethod (MatchMethodKey, MatchMethodName) VALUES (3, 'Decyzja moderatora');
INSERT INTO ORG03_MatchMethod (MatchMethodKey, MatchMethodName) VALUES (4, 'Potwierdzenie przez firmę');
INSERT INTO ORG03_EvidenceType (EvidenceTypeKey, EvidenceTypeName) VALUES (1, 'Zgodny NIP');
INSERT INTO ORG03_EvidenceType (EvidenceTypeKey, EvidenceTypeName) VALUES (2, 'Podobna nazwa');
INSERT INTO ORG03_EvidenceType (EvidenceTypeKey, EvidenceTypeName) VALUES (3, 'Ta sama domena strony www');
INSERT INTO ORG03_EvidenceType (EvidenceTypeKey, EvidenceTypeName) VALUES (4, 'Ten sam adres');
INSERT INTO ORG03_EvidenceType (EvidenceTypeKey, EvidenceTypeName) VALUES (5, 'Dokument przesłany przez firmę');
INSERT INTO ORG03_LinkChangeType (LinkChangeTypeKey, LinkChangeTypeName) VALUES (1, 'Połączono');
INSERT INTO ORG03_LinkChangeType (LinkChangeTypeKey, LinkChangeTypeName) VALUES (2, 'Rozłączono');
INSERT INTO ORG03_LinkChangeType (LinkChangeTypeKey, LinkChangeTypeName) VALUES (3, 'Przeniesiono do innej firmy');
INSERT INTO ORG03_LinkChangeType (LinkChangeTypeKey, LinkChangeTypeName) VALUES (4, 'Zmieniono pewność');
COMMIT;
