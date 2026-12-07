-- Organizm 20: Moderacja i odwołania firm
-- Sprawy, które rozstrzyga człowiek: odwołania firm od wyniku, alerty o nadużyciach i wstrzymane publikacje.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.

CREATE TABLE ORG20_AppealReason (
    AppealReasonKey   NUMBER(2)     NOT NULL,
    AppealReasonName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG20_Appeal (
    AppealKey                  NUMBER(6)       NOT NULL,
    PublishedScoreKey          NUMBER(9)       NOT NULL,
    EmployerRepresentativeKey  NUMBER(7)       NOT NULL,
    AppealReasonKey            NUMBER(2)       NOT NULL,
    AppealText                 VARCHAR2(2000)  NOT NULL,
    SubmittedAt                TIMESTAMP       NOT NULL
);

CREATE TABLE ORG20_AppealAttachment (
    AppealAttachmentKey  NUMBER(6)      NOT NULL,
    AppealKey            NUMBER(6)      NOT NULL,
    FileName             VARCHAR2(200)  NOT NULL,
    FileSizeKB           NUMBER(6)      NOT NULL,
    FileHash             VARCHAR2(64)   NOT NULL,
    StoragePath          VARCHAR2(300)  NOT NULL,
    UploadedAt           TIMESTAMP      NOT NULL
);

CREATE TABLE ORG20_ModerationCase (
    ModerationCaseKey     NUMBER(7)  NOT NULL,
    AppealKey             NUMBER(6),
    AbuseAlertKey         NUMBER(7),
    RecruitmentReportKey  NUMBER(9),
    PublishedScoreKey     NUMBER(9),
    OpenedAt              TIMESTAMP  NOT NULL,
    DueDate               DATE       NOT NULL
);

CREATE TABLE ORG20_CaseFile (
    CaseFileKey        NUMBER(7)       NOT NULL,
    ModerationCaseKey  NUMBER(7)       NOT NULL,
    PreparedAt         TIMESTAMP       NOT NULL,
    CaseSummary        VARCHAR2(4000)  NOT NULL,
    IsCurrent          NUMBER(1)       NOT NULL
);

CREATE TABLE ORG20_CaseAssignment (
    CaseAssignmentKey  NUMBER(7)  NOT NULL,
    ModerationCaseKey  NUMBER(7)  NOT NULL,
    SystemUserKey      NUMBER(7)  NOT NULL,
    AssignedAt         TIMESTAMP  NOT NULL,
    UnassignedAt       TIMESTAMP,
    IsCurrent          NUMBER(1)  NOT NULL
);

CREATE TABLE ORG20_ModeratorDecision (
    ModeratorDecisionKey  NUMBER(7)       NOT NULL,
    ModerationCaseKey     NUMBER(7)       NOT NULL,
    DecisionTypeKey       NUMBER(2)       NOT NULL,
    SystemUserKey         NUMBER(7)       NOT NULL,
    Justification         VARCHAR2(2000)  NOT NULL,
    DecidedAt             TIMESTAMP       NOT NULL,
    IsCurrent             NUMBER(1)       NOT NULL
);

CREATE TABLE ORG20_DecisionType (
    DecisionTypeKey   NUMBER(2)     NOT NULL,
    DecisionTypeName  VARCHAR2(40)  NOT NULL
);

COMMENT ON TABLE ORG20_AppealReason IS 'Powód odwołania wybierany przez firmę.';
COMMENT ON COLUMN ORG20_AppealReason.AppealReasonKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG20_AppealReason.AppealReasonName IS 'Nazwa powodu';

COMMENT ON TABLE ORG20_Appeal IS 'Odwołanie firmy od opublikowanego wyniku.';
COMMENT ON COLUMN ORG20_Appeal.AppealKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG20_Appeal.PublishedScoreKey IS 'Publikacja wyniku, od której firma się odwołuje';
COMMENT ON COLUMN ORG20_Appeal.EmployerRepresentativeKey IS 'Kto się odwołuje – przedstawiciel firmy';
COMMENT ON COLUMN ORG20_Appeal.AppealReasonKey IS 'Powód odwołania';
COMMENT ON COLUMN ORG20_Appeal.AppealText IS 'Treść odwołania';
COMMENT ON COLUMN ORG20_Appeal.SubmittedAt IS 'Kiedy złożono';

COMMENT ON TABLE ORG20_AppealAttachment IS 'Plik dołączony do odwołania – w bazie tylko opis i skrót, plik leży poza bazą.';
COMMENT ON COLUMN ORG20_AppealAttachment.AppealAttachmentKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG20_AppealAttachment.AppealKey IS 'Odwołanie';
COMMENT ON COLUMN ORG20_AppealAttachment.FileName IS 'Nazwa pliku, np. lista_magazynow.pdf';
COMMENT ON COLUMN ORG20_AppealAttachment.FileSizeKB IS 'Rozmiar w KB';
COMMENT ON COLUMN ORG20_AppealAttachment.FileHash IS 'Skrót SHA-256 pliku – dowód, że plik się nie zmienił';
COMMENT ON COLUMN ORG20_AppealAttachment.StoragePath IS 'Gdzie leży plik';
COMMENT ON COLUMN ORG20_AppealAttachment.UploadedAt IS 'Kiedy dołączono';

COMMENT ON TABLE ORG20_ModerationCase IS 'Sprawa w kolejce moderatora. Dotyczy dokładnie jednej rzeczy – wypełniony jest jeden z czterech kluczy obcych (łuk).';
COMMENT ON COLUMN ORG20_ModerationCase.ModerationCaseKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG20_ModerationCase.AppealKey IS 'Odwołanie firmy';
COMMENT ON COLUMN ORG20_ModerationCase.AbuseAlertKey IS 'Alert o fali zgłoszeń';
COMMENT ON COLUMN ORG20_ModerationCase.RecruitmentReportKey IS 'Zgłoszenie z oceną „Do moderacji”';
COMMENT ON COLUMN ORG20_ModerationCase.PublishedScoreKey IS 'Publikacja wstrzymana do decyzji moderatora';
COMMENT ON COLUMN ORG20_ModerationCase.OpenedAt IS 'Kiedy sprawa trafiła do kolejki';
COMMENT ON COLUMN ORG20_ModerationCase.DueDate IS 'Termin rozpatrzenia';

COMMENT ON TABLE ORG20_CaseFile IS 'Teczka sprawy: oś czasu i liczby, które moderator ma przed oczami. Nowa teczka zastępuje starszą.';
COMMENT ON COLUMN ORG20_CaseFile.CaseFileKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG20_CaseFile.ModerationCaseKey IS 'Sprawa';
COMMENT ON COLUMN ORG20_CaseFile.PreparedAt IS 'Kiedy przygotowano';
COMMENT ON COLUMN ORG20_CaseFile.CaseSummary IS 'Fakty: publikacje, podobne ogłoszenia, zgłoszenia';
COMMENT ON COLUMN ORG20_CaseFile.IsCurrent IS '1 = teczka aktualna';

COMMENT ON TABLE ORG20_CaseAssignment IS 'Który moderator prowadzi sprawę – przypisanie w czasie.';
COMMENT ON COLUMN ORG20_CaseAssignment.CaseAssignmentKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG20_CaseAssignment.ModerationCaseKey IS 'Sprawa';
COMMENT ON COLUMN ORG20_CaseAssignment.SystemUserKey IS 'Moderator';
COMMENT ON COLUMN ORG20_CaseAssignment.AssignedAt IS 'Od kiedy prowadzi';
COMMENT ON COLUMN ORG20_CaseAssignment.UnassignedAt IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG20_CaseAssignment.IsCurrent IS '1 = prowadzi teraz';

COMMENT ON TABLE ORG20_ModeratorDecision IS 'Decyzja moderatora z uzasadnieniem. Po ponownym rozpatrzeniu nowa decyzja zastępuje starą.';
COMMENT ON COLUMN ORG20_ModeratorDecision.ModeratorDecisionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG20_ModeratorDecision.ModerationCaseKey IS 'Sprawa';
COMMENT ON COLUMN ORG20_ModeratorDecision.DecisionTypeKey IS 'Rodzaj decyzji';
COMMENT ON COLUMN ORG20_ModeratorDecision.SystemUserKey IS 'Moderator, który zdecydował';
COMMENT ON COLUMN ORG20_ModeratorDecision.Justification IS 'Uzasadnienie – widzi je też firma';
COMMENT ON COLUMN ORG20_ModeratorDecision.DecidedAt IS 'Kiedy zdecydowano';
COMMENT ON COLUMN ORG20_ModeratorDecision.IsCurrent IS '1 = decyzja obowiązująca';

COMMENT ON TABLE ORG20_DecisionType IS 'Rodzaj decyzji moderatora – ten sam dla każdej sprawy.';
COMMENT ON COLUMN ORG20_DecisionType.DecisionTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG20_DecisionType.DecisionTypeName IS 'Nazwa rodzaju decyzji';

ALTER TABLE ORG20_AppealReason ADD CONSTRAINT ORG20_AppealReason_PK PRIMARY KEY (AppealReasonKey);
ALTER TABLE ORG20_AppealReason ADD CONSTRAINT ORG20_AppealReason_AppealReasonName_UN UNIQUE (AppealReasonName);
ALTER TABLE ORG20_Appeal ADD CONSTRAINT ORG20_Appeal_PK PRIMARY KEY (AppealKey);
ALTER TABLE ORG20_AppealAttachment ADD CONSTRAINT ORG20_AppealAttachment_PK PRIMARY KEY (AppealAttachmentKey);
ALTER TABLE ORG20_AppealAttachment ADD CONSTRAINT ORG20_AppealAttachment_CK1 CHECK (FileSizeKB > 0);
ALTER TABLE ORG20_ModerationCase ADD CONSTRAINT ORG20_ModerationCase_PK PRIMARY KEY (ModerationCaseKey);
ALTER TABLE ORG20_ModerationCase ADD CONSTRAINT ORG20_ModerationCase_AppealKey_UN UNIQUE (AppealKey);
ALTER TABLE ORG20_ModerationCase ADD CONSTRAINT ORG20_ModerationCase_AbuseAlertKey_UN UNIQUE (AbuseAlertKey);
ALTER TABLE ORG20_ModerationCase ADD CONSTRAINT ORG20_ModerationCase_RecruitmentReportKey_UN UNIQUE (RecruitmentReportKey);
ALTER TABLE ORG20_ModerationCase ADD CONSTRAINT ORG20_ModerationCase_PublishedScoreKey_UN UNIQUE (PublishedScoreKey);
ALTER TABLE ORG20_ModerationCase ADD CONSTRAINT ORG20_ModerationCase_CK1 CHECK (NVL2(AppealKey, 1, 0) + NVL2(AbuseAlertKey, 1, 0) + NVL2(RecruitmentReportKey, 1, 0) + NVL2(PublishedScoreKey, 1, 0) = 1);
ALTER TABLE ORG20_ModerationCase ADD CONSTRAINT ORG20_ModerationCase_CK2 CHECK (DueDate >= TRUNC(OpenedAt));
ALTER TABLE ORG20_CaseFile ADD CONSTRAINT ORG20_CaseFile_PK PRIMARY KEY (CaseFileKey);
ALTER TABLE ORG20_CaseFile ADD CONSTRAINT ORG20_CaseFile_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG20_CaseAssignment ADD CONSTRAINT ORG20_CaseAssignment_PK PRIMARY KEY (CaseAssignmentKey);
ALTER TABLE ORG20_CaseAssignment ADD CONSTRAINT ORG20_CaseAssignment_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG20_CaseAssignment ADD CONSTRAINT ORG20_CaseAssignment_CK1 CHECK (UnassignedAt IS NULL OR UnassignedAt >= AssignedAt);
ALTER TABLE ORG20_CaseAssignment ADD CONSTRAINT ORG20_CaseAssignment_CK2 CHECK (IsCurrent = 1 OR UnassignedAt IS NOT NULL);
ALTER TABLE ORG20_ModeratorDecision ADD CONSTRAINT ORG20_ModeratorDecision_PK PRIMARY KEY (ModeratorDecisionKey);
ALTER TABLE ORG20_ModeratorDecision ADD CONSTRAINT ORG20_ModeratorDecision_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG20_DecisionType ADD CONSTRAINT ORG20_DecisionType_PK PRIMARY KEY (DecisionTypeKey);
ALTER TABLE ORG20_DecisionType ADD CONSTRAINT ORG20_DecisionType_DecisionTypeName_UN UNIQUE (DecisionTypeName);

ALTER TABLE ORG20_Appeal ADD CONSTRAINT ORG20_Appeal_AppealReason_FK FOREIGN KEY (AppealReasonKey) REFERENCES ORG20_AppealReason (AppealReasonKey);
ALTER TABLE ORG20_AppealAttachment ADD CONSTRAINT ORG20_AppealAttachment_Appeal_FK FOREIGN KEY (AppealKey) REFERENCES ORG20_Appeal (AppealKey);
ALTER TABLE ORG20_ModerationCase ADD CONSTRAINT ORG20_ModerationCase_Appeal_FK FOREIGN KEY (AppealKey) REFERENCES ORG20_Appeal (AppealKey);
ALTER TABLE ORG20_CaseFile ADD CONSTRAINT ORG20_CaseFile_ModerationCase_FK FOREIGN KEY (ModerationCaseKey) REFERENCES ORG20_ModerationCase (ModerationCaseKey);
ALTER TABLE ORG20_CaseAssignment ADD CONSTRAINT ORG20_CaseAssignment_ModerationCase_FK FOREIGN KEY (ModerationCaseKey) REFERENCES ORG20_ModerationCase (ModerationCaseKey);
ALTER TABLE ORG20_ModeratorDecision ADD CONSTRAINT ORG20_ModeratorDecision_ModerationCase_FK FOREIGN KEY (ModerationCaseKey) REFERENCES ORG20_ModerationCase (ModerationCaseKey);
ALTER TABLE ORG20_ModeratorDecision ADD CONSTRAINT ORG20_ModeratorDecision_DecisionType_FK FOREIGN KEY (DecisionTypeKey) REFERENCES ORG20_DecisionType (DecisionTypeKey);

-- Unikalne tylko w części wierszy, np. jeden aktualny wiersz (unikalny indeks funkcyjny).
CREATE UNIQUE INDEX ORG20_CaseFile_UX ON ORG20_CaseFile (CASE WHEN IsCurrent = 1 THEN ModerationCaseKey END);
CREATE UNIQUE INDEX ORG20_CaseAssignment_UX ON ORG20_CaseAssignment (CASE WHEN IsCurrent = 1 THEN ModerationCaseKey END);
CREATE UNIQUE INDEX ORG20_ModeratorDecision_UX ON ORG20_ModeratorDecision (CASE WHEN IsCurrent = 1 THEN ModerationCaseKey END);

-- Przykładowe wiersze: w słownikach to warianty, o które pytaliśmy („jakie mogą być warianty?”).
INSERT INTO ORG20_AppealReason (AppealReasonKey, AppealReasonName) VALUES (1, 'Błąd w danych');
INSERT INTO ORG20_AppealReason (AppealReasonKey, AppealReasonName) VALUES (2, 'Stanowisko już obsadzone');
INSERT INTO ORG20_AppealReason (AppealReasonKey, AppealReasonName) VALUES (3, 'To nie nasze ogłoszenie');
INSERT INTO ORG20_AppealReason (AppealReasonKey, AppealReasonName) VALUES (4, 'Inny powód');
INSERT INTO ORG20_DecisionType (DecisionTypeKey, DecisionTypeName) VALUES (1, 'Uznano za zasadne');
INSERT INTO ORG20_DecisionType (DecisionTypeKey, DecisionTypeName) VALUES (2, 'Uznano częściowo');
INSERT INTO ORG20_DecisionType (DecisionTypeKey, DecisionTypeName) VALUES (3, 'Uznano za bezzasadne');
COMMIT;
