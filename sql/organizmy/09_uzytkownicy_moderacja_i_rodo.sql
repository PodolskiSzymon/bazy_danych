-- Organizm 9: Użytkownicy, moderacja i RODO
-- Konta i role, odwołania firm z decyzjami moderatorów oraz wnioski RODO kandydatów.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.

CREATE TABLE ORG09_Role (
    RoleKey          NUMBER(2)      NOT NULL,
    RoleName         VARCHAR2(40)   NOT NULL,
    RoleDescription  VARCHAR2(200)  NOT NULL
);

CREATE TABLE ORG09_UserRole (
    UserRoleKey    NUMBER(7)  NOT NULL,
    SystemUserKey  NUMBER(7)  NOT NULL,
    RoleKey        NUMBER(2)  NOT NULL,
    ValidFrom      DATE       NOT NULL,
    ValidTo        DATE,
    IsCurrent      NUMBER(1)  NOT NULL
);

CREATE TABLE ORG09_SystemUser (
    SystemUserKey  NUMBER(7)      NOT NULL,
    UserLogin      VARCHAR2(100)  NOT NULL,
    DisplayName    VARCHAR2(100)  NOT NULL,
    PasswordHash   VARCHAR2(100),
    CreatedAt      TIMESTAMP      NOT NULL,
    IsActive       NUMBER(1)      NOT NULL,
    DeactivatedAt  TIMESTAMP
);

CREATE TABLE ORG09_EmployerRepresentative (
    EmployerRepresentativeKey  NUMBER(7)  NOT NULL,
    SystemUserKey              NUMBER(7)  NOT NULL,
    EmployerKey                NUMBER(7)  NOT NULL,
    ValidFrom                  DATE       NOT NULL,
    ValidTo                    DATE,
    IsCurrent                  NUMBER(1)  NOT NULL,
    VerifiedAt                 TIMESTAMP
);

CREATE TABLE ORG09_AppealReason (
    AppealReasonKey   NUMBER(2)     NOT NULL,
    AppealReasonName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG09_Appeal (
    AppealKey                  NUMBER(6)       NOT NULL,
    PublishedScoreKey          NUMBER(9)       NOT NULL,
    EmployerRepresentativeKey  NUMBER(7)       NOT NULL,
    AppealReasonKey            NUMBER(2)       NOT NULL,
    AppealText                 VARCHAR2(2000)  NOT NULL,
    SubmittedAt                TIMESTAMP       NOT NULL
);

CREATE TABLE ORG09_AppealAttachment (
    AppealAttachmentKey  NUMBER(6)      NOT NULL,
    AppealKey            NUMBER(6)      NOT NULL,
    FileName             VARCHAR2(200)  NOT NULL,
    FileSizeKB           NUMBER(6)      NOT NULL,
    FileHash             VARCHAR2(64)   NOT NULL,
    StoragePath          VARCHAR2(300)  NOT NULL,
    UploadedAt           TIMESTAMP      NOT NULL
);

CREATE TABLE ORG09_ModerationCase (
    ModerationCaseKey     NUMBER(7)  NOT NULL,
    AppealKey             NUMBER(6),
    AbuseAlertKey         NUMBER(7),
    RecruitmentReportKey  NUMBER(9),
    PublishedScoreKey     NUMBER(9),
    OpenedAt              TIMESTAMP  NOT NULL,
    DueDate               DATE       NOT NULL
);

CREATE TABLE ORG09_CaseFile (
    CaseFileKey        NUMBER(7)       NOT NULL,
    ModerationCaseKey  NUMBER(7)       NOT NULL,
    PreparedAt         TIMESTAMP       NOT NULL,
    CaseSummary        VARCHAR2(4000)  NOT NULL,
    IsCurrent          NUMBER(1)       NOT NULL
);

CREATE TABLE ORG09_CaseAssignment (
    CaseAssignmentKey  NUMBER(7)  NOT NULL,
    ModerationCaseKey  NUMBER(7)  NOT NULL,
    SystemUserKey      NUMBER(7)  NOT NULL,
    AssignedAt         TIMESTAMP  NOT NULL,
    UnassignedAt       TIMESTAMP,
    IsCurrent          NUMBER(1)  NOT NULL
);

CREATE TABLE ORG09_ModeratorDecision (
    ModeratorDecisionKey  NUMBER(7)       NOT NULL,
    ModerationCaseKey     NUMBER(7)       NOT NULL,
    DecisionTypeKey       NUMBER(2)       NOT NULL,
    SystemUserKey         NUMBER(7)       NOT NULL,
    Justification         VARCHAR2(2000)  NOT NULL,
    DecidedAt             TIMESTAMP       NOT NULL,
    IsCurrent             NUMBER(1)       NOT NULL
);

CREATE TABLE ORG09_DecisionType (
    DecisionTypeKey   NUMBER(2)     NOT NULL,
    DecisionTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG09_PrivacyRequestType (
    PrivacyRequestTypeKey   NUMBER(2)     NOT NULL,
    PrivacyRequestTypeName  VARCHAR2(50)  NOT NULL
);

CREATE TABLE ORG09_PrivacyRequest (
    PrivacyRequestKey      NUMBER(7)  NOT NULL,
    PrivacyRequestTypeKey  NUMBER(2)  NOT NULL,
    CandidatePseudonymKey  NUMBER(9)  NOT NULL,
    ReceivedAt             TIMESTAMP  NOT NULL,
    DueDate                DATE       NOT NULL,
    ExtendedDueDate        DATE
);

CREATE TABLE ORG09_PrivacyRequestStatusChange (
    PrivacyRequestStatusChangeKey  NUMBER(7)  NOT NULL,
    PrivacyRequestKey              NUMBER(7)  NOT NULL,
    PrivacyRequestStatusKey        NUMBER(2)  NOT NULL,
    SystemUserKey                  NUMBER(7),
    ChangedAt                      TIMESTAMP  NOT NULL,
    IsCurrent                      NUMBER(1)  NOT NULL
);

CREATE TABLE ORG09_PrivacyRequestStatus (
    PrivacyRequestStatusKey   NUMBER(2)     NOT NULL,
    PrivacyRequestStatusName  VARCHAR2(30)  NOT NULL
);

CREATE TABLE ORG09_DataCategory (
    DataCategoryKey   NUMBER(2)     NOT NULL,
    DataCategoryName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG09_PrivacyRequestScope (
    PrivacyRequestScopeKey  NUMBER(7)  NOT NULL,
    PrivacyRequestKey       NUMBER(7)  NOT NULL,
    DataCategoryKey         NUMBER(2)  NOT NULL
);

CREATE TABLE ORG09_PrivacyAction (
    PrivacyActionKey        NUMBER(8)   NOT NULL,
    PrivacyRequestScopeKey  NUMBER(7)   NOT NULL,
    PrivacyActionTypeKey    NUMBER(2)   NOT NULL,
    TaskQueueItemKey        NUMBER(11),
    AffectedRowCount        NUMBER(9)   NOT NULL,
    DoneAt                  TIMESTAMP   NOT NULL
);

CREATE TABLE ORG09_PrivacyActionType (
    PrivacyActionTypeKey   NUMBER(2)     NOT NULL,
    PrivacyActionTypeName  VARCHAR2(40)  NOT NULL
);

COMMENT ON TABLE ORG09_Role IS 'Rola użytkownika – decyduje, co wolno mu robić w systemie.';
COMMENT ON COLUMN ORG09_Role.RoleKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_Role.RoleName IS 'Nazwa roli';
COMMENT ON COLUMN ORG09_Role.RoleDescription IS 'Co wolno tej roli';

COMMENT ON TABLE ORG09_UserRole IS 'Rola użytkownika – przypisanie w czasie; jedna osoba ma kilka ról.';
COMMENT ON COLUMN ORG09_UserRole.UserRoleKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_UserRole.SystemUserKey IS 'Użytkownik';
COMMENT ON COLUMN ORG09_UserRole.RoleKey IS 'Rola';
COMMENT ON COLUMN ORG09_UserRole.ValidFrom IS 'Od kiedy';
COMMENT ON COLUMN ORG09_UserRole.ValidTo IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG09_UserRole.IsCurrent IS '1 = rola aktualna';

COMMENT ON TABLE ORG09_SystemUser IS 'Konto osoby, która loguje się do systemu – personel albo przedstawiciel firmy.';
COMMENT ON COLUMN ORG09_SystemUser.SystemUserKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_SystemUser.UserLogin IS 'Login, np. służbowy adres e-mail';
COMMENT ON COLUMN ORG09_SystemUser.DisplayName IS 'Imię i nazwisko albo nazwa wyświetlana';
COMMENT ON COLUMN ORG09_SystemUser.PasswordHash IS 'Skrót hasła (np. bcrypt) – nigdy samo hasło; puste przy logowaniu przez zewnętrzny system';
COMMENT ON COLUMN ORG09_SystemUser.CreatedAt IS 'Kiedy założono konto';
COMMENT ON COLUMN ORG09_SystemUser.IsActive IS '1 = konto aktywne, 0 = wyłączone';
COMMENT ON COLUMN ORG09_SystemUser.DeactivatedAt IS 'Kiedy wyłączono (puste = aktywne)';

COMMENT ON TABLE ORG09_EmployerRepresentative IS 'Przedstawiciel firmy – przypisanie w czasie użytkownika do firmy.';
COMMENT ON COLUMN ORG09_EmployerRepresentative.EmployerRepresentativeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_EmployerRepresentative.SystemUserKey IS 'Użytkownik';
COMMENT ON COLUMN ORG09_EmployerRepresentative.EmployerKey IS 'Firma, którą reprezentuje';
COMMENT ON COLUMN ORG09_EmployerRepresentative.ValidFrom IS 'Od kiedy';
COMMENT ON COLUMN ORG09_EmployerRepresentative.ValidTo IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG09_EmployerRepresentative.IsCurrent IS '1 = reprezentuje teraz';
COMMENT ON COLUMN ORG09_EmployerRepresentative.VerifiedAt IS 'Kiedy potwierdziliśmy, że ta osoba reprezentuje firmę';

COMMENT ON TABLE ORG09_AppealReason IS 'Powód odwołania wybierany przez firmę.';
COMMENT ON COLUMN ORG09_AppealReason.AppealReasonKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_AppealReason.AppealReasonName IS 'Nazwa powodu';

COMMENT ON TABLE ORG09_Appeal IS 'Odwołanie firmy od opublikowanego wyniku.';
COMMENT ON COLUMN ORG09_Appeal.AppealKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_Appeal.PublishedScoreKey IS 'Publikacja wyniku, od której firma się odwołuje';
COMMENT ON COLUMN ORG09_Appeal.EmployerRepresentativeKey IS 'Kto się odwołuje – przedstawiciel firmy';
COMMENT ON COLUMN ORG09_Appeal.AppealReasonKey IS 'Powód odwołania';
COMMENT ON COLUMN ORG09_Appeal.AppealText IS 'Treść odwołania';
COMMENT ON COLUMN ORG09_Appeal.SubmittedAt IS 'Kiedy złożono';

COMMENT ON TABLE ORG09_AppealAttachment IS 'Plik dołączony do odwołania – w bazie tylko opis i skrót, plik leży poza bazą.';
COMMENT ON COLUMN ORG09_AppealAttachment.AppealAttachmentKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_AppealAttachment.AppealKey IS 'Odwołanie';
COMMENT ON COLUMN ORG09_AppealAttachment.FileName IS 'Nazwa pliku, np. lista_magazynow.pdf';
COMMENT ON COLUMN ORG09_AppealAttachment.FileSizeKB IS 'Rozmiar w KB';
COMMENT ON COLUMN ORG09_AppealAttachment.FileHash IS 'Skrót SHA-256 pliku – dowód, że plik się nie zmienił';
COMMENT ON COLUMN ORG09_AppealAttachment.StoragePath IS 'Gdzie leży plik';
COMMENT ON COLUMN ORG09_AppealAttachment.UploadedAt IS 'Kiedy dołączono';

COMMENT ON TABLE ORG09_ModerationCase IS 'Sprawa w kolejce moderatora. Dotyczy dokładnie jednej rzeczy – wypełniony jest jeden z czterech kluczy obcych (łuk).';
COMMENT ON COLUMN ORG09_ModerationCase.ModerationCaseKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_ModerationCase.AppealKey IS 'Odwołanie firmy';
COMMENT ON COLUMN ORG09_ModerationCase.AbuseAlertKey IS 'Alert o fali zgłoszeń';
COMMENT ON COLUMN ORG09_ModerationCase.RecruitmentReportKey IS 'Zgłoszenie z oceną „Do moderacji”';
COMMENT ON COLUMN ORG09_ModerationCase.PublishedScoreKey IS 'Publikacja wstrzymana do decyzji moderatora';
COMMENT ON COLUMN ORG09_ModerationCase.OpenedAt IS 'Kiedy sprawa trafiła do kolejki';
COMMENT ON COLUMN ORG09_ModerationCase.DueDate IS 'Termin rozpatrzenia';

COMMENT ON TABLE ORG09_CaseFile IS 'Teczka sprawy: oś czasu i liczby, które moderator ma przed oczami. Nowa teczka zastępuje starszą.';
COMMENT ON COLUMN ORG09_CaseFile.CaseFileKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_CaseFile.ModerationCaseKey IS 'Sprawa';
COMMENT ON COLUMN ORG09_CaseFile.PreparedAt IS 'Kiedy przygotowano';
COMMENT ON COLUMN ORG09_CaseFile.CaseSummary IS 'Fakty: publikacje, podobne ogłoszenia, zgłoszenia';
COMMENT ON COLUMN ORG09_CaseFile.IsCurrent IS '1 = teczka aktualna';

COMMENT ON TABLE ORG09_CaseAssignment IS 'Który moderator prowadzi sprawę – przypisanie w czasie.';
COMMENT ON COLUMN ORG09_CaseAssignment.CaseAssignmentKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_CaseAssignment.ModerationCaseKey IS 'Sprawa';
COMMENT ON COLUMN ORG09_CaseAssignment.SystemUserKey IS 'Moderator';
COMMENT ON COLUMN ORG09_CaseAssignment.AssignedAt IS 'Od kiedy prowadzi';
COMMENT ON COLUMN ORG09_CaseAssignment.UnassignedAt IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG09_CaseAssignment.IsCurrent IS '1 = prowadzi teraz';

COMMENT ON TABLE ORG09_ModeratorDecision IS 'Decyzja moderatora z uzasadnieniem. Po ponownym rozpatrzeniu nowa decyzja zastępuje starą.';
COMMENT ON COLUMN ORG09_ModeratorDecision.ModeratorDecisionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_ModeratorDecision.ModerationCaseKey IS 'Sprawa';
COMMENT ON COLUMN ORG09_ModeratorDecision.DecisionTypeKey IS 'Rodzaj decyzji';
COMMENT ON COLUMN ORG09_ModeratorDecision.SystemUserKey IS 'Moderator, który zdecydował';
COMMENT ON COLUMN ORG09_ModeratorDecision.Justification IS 'Uzasadnienie – widzi je też firma';
COMMENT ON COLUMN ORG09_ModeratorDecision.DecidedAt IS 'Kiedy zdecydowano';
COMMENT ON COLUMN ORG09_ModeratorDecision.IsCurrent IS '1 = decyzja obowiązująca';

COMMENT ON TABLE ORG09_DecisionType IS 'Rodzaj decyzji moderatora – ten sam dla każdej sprawy.';
COMMENT ON COLUMN ORG09_DecisionType.DecisionTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_DecisionType.DecisionTypeName IS 'Nazwa rodzaju decyzji';

COMMENT ON TABLE ORG09_PrivacyRequestType IS 'Rodzaj wniosku – jedno prawo z RODO.';
COMMENT ON COLUMN ORG09_PrivacyRequestType.PrivacyRequestTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_PrivacyRequestType.PrivacyRequestTypeName IS 'Nazwa rodzaju wniosku';

COMMENT ON TABLE ORG09_PrivacyRequest IS 'Wniosek RODO jednej osoby, przekazany przez platformę.';
COMMENT ON COLUMN ORG09_PrivacyRequest.PrivacyRequestKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_PrivacyRequest.PrivacyRequestTypeKey IS 'Rodzaj wniosku';
COMMENT ON COLUMN ORG09_PrivacyRequest.CandidatePseudonymKey IS 'Kto składa wniosek – znamy go tylko z pseudonimu';
COMMENT ON COLUMN ORG09_PrivacyRequest.ReceivedAt IS 'Kiedy wniosek wpłynął';
COMMENT ON COLUMN ORG09_PrivacyRequest.DueDate IS 'Termin odpowiedzi – miesiąc od wpływu';
COMMENT ON COLUMN ORG09_PrivacyRequest.ExtendedDueDate IS 'Termin przedłużony (najwyżej o dwa miesiące)';

COMMENT ON TABLE ORG09_PrivacyRequestStatusChange IS 'Stan wniosku – każda zmiana to nowy wiersz, aktualny jest jeden.';
COMMENT ON COLUMN ORG09_PrivacyRequestStatusChange.PrivacyRequestStatusChangeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_PrivacyRequestStatusChange.PrivacyRequestKey IS 'Wniosek';
COMMENT ON COLUMN ORG09_PrivacyRequestStatusChange.PrivacyRequestStatusKey IS 'Stan';
COMMENT ON COLUMN ORG09_PrivacyRequestStatusChange.SystemUserKey IS 'Kto zmienił stan (puste = program)';
COMMENT ON COLUMN ORG09_PrivacyRequestStatusChange.ChangedAt IS 'Kiedy';
COMMENT ON COLUMN ORG09_PrivacyRequestStatusChange.IsCurrent IS '1 = stan aktualny';

COMMENT ON TABLE ORG09_PrivacyRequestStatus IS 'Stan wniosku.';
COMMENT ON COLUMN ORG09_PrivacyRequestStatus.PrivacyRequestStatusKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_PrivacyRequestStatus.PrivacyRequestStatusName IS 'Nazwa stanu';

COMMENT ON TABLE ORG09_DataCategory IS 'Kategoria danych o kandydacie – na liście są tylko te, które naprawdę mamy.';
COMMENT ON COLUMN ORG09_DataCategory.DataCategoryKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_DataCategory.DataCategoryName IS 'Nazwa kategorii';

COMMENT ON TABLE ORG09_PrivacyRequestScope IS 'Zakres wniosku – których kategorii danych dotyczy; tabela łącząca.';
COMMENT ON COLUMN ORG09_PrivacyRequestScope.PrivacyRequestScopeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_PrivacyRequestScope.PrivacyRequestKey IS 'Wniosek';
COMMENT ON COLUMN ORG09_PrivacyRequestScope.DataCategoryKey IS 'Kategoria danych';

COMMENT ON TABLE ORG09_PrivacyAction IS 'Co zrobiliśmy w ramach wniosku – jeden wiersz na działanie.';
COMMENT ON COLUMN ORG09_PrivacyAction.PrivacyActionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_PrivacyAction.PrivacyRequestScopeKey IS 'Której kategorii z zakresu wniosku dotyczy';
COMMENT ON COLUMN ORG09_PrivacyAction.PrivacyActionTypeKey IS 'Co zrobiono';
COMMENT ON COLUMN ORG09_PrivacyAction.TaskQueueItemKey IS 'Zlecenie dla programu, który jest właścicielem danych';
COMMENT ON COLUMN ORG09_PrivacyAction.AffectedRowCount IS 'Ilu wierszy dotyczyło';
COMMENT ON COLUMN ORG09_PrivacyAction.DoneAt IS 'Kiedy zrobiono';

COMMENT ON TABLE ORG09_PrivacyActionType IS 'Rodzaj działania przy wniosku RODO.';
COMMENT ON COLUMN ORG09_PrivacyActionType.PrivacyActionTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_PrivacyActionType.PrivacyActionTypeName IS 'Nazwa działania';

ALTER TABLE ORG09_Role ADD CONSTRAINT ORG09_Role_PK PRIMARY KEY (RoleKey);
ALTER TABLE ORG09_Role ADD CONSTRAINT ORG09_Role_RoleName_UN UNIQUE (RoleName);
ALTER TABLE ORG09_UserRole ADD CONSTRAINT ORG09_UserRole_PK PRIMARY KEY (UserRoleKey);
ALTER TABLE ORG09_UserRole ADD CONSTRAINT ORG09_UserRole_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG09_UserRole ADD CONSTRAINT ORG09_UserRole_CK1 CHECK (ValidTo IS NULL OR ValidTo >= ValidFrom);
ALTER TABLE ORG09_UserRole ADD CONSTRAINT ORG09_UserRole_CK2 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG09_SystemUser ADD CONSTRAINT ORG09_SystemUser_PK PRIMARY KEY (SystemUserKey);
ALTER TABLE ORG09_SystemUser ADD CONSTRAINT ORG09_SystemUser_UserLogin_UN UNIQUE (UserLogin);
ALTER TABLE ORG09_SystemUser ADD CONSTRAINT ORG09_SystemUser_IsActive_CK CHECK (IsActive IN (0, 1));
ALTER TABLE ORG09_SystemUser ADD CONSTRAINT ORG09_SystemUser_CK1 CHECK (DeactivatedAt IS NULL OR DeactivatedAt >= CreatedAt);
ALTER TABLE ORG09_SystemUser ADD CONSTRAINT ORG09_SystemUser_CK2 CHECK (IsActive = 1 OR DeactivatedAt IS NOT NULL);
ALTER TABLE ORG09_EmployerRepresentative ADD CONSTRAINT ORG09_EmployerRepresentative_PK PRIMARY KEY (EmployerRepresentativeKey);
ALTER TABLE ORG09_EmployerRepresentative ADD CONSTRAINT ORG09_EmployerRepresentative_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG09_EmployerRepresentative ADD CONSTRAINT ORG09_EmployerRepresentative_CK1 CHECK (ValidTo IS NULL OR ValidTo >= ValidFrom);
ALTER TABLE ORG09_EmployerRepresentative ADD CONSTRAINT ORG09_EmployerRepresentative_CK2 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG09_AppealReason ADD CONSTRAINT ORG09_AppealReason_PK PRIMARY KEY (AppealReasonKey);
ALTER TABLE ORG09_AppealReason ADD CONSTRAINT ORG09_AppealReason_AppealReasonName_UN UNIQUE (AppealReasonName);
ALTER TABLE ORG09_Appeal ADD CONSTRAINT ORG09_Appeal_PK PRIMARY KEY (AppealKey);
ALTER TABLE ORG09_AppealAttachment ADD CONSTRAINT ORG09_AppealAttachment_PK PRIMARY KEY (AppealAttachmentKey);
ALTER TABLE ORG09_AppealAttachment ADD CONSTRAINT ORG09_AppealAttachment_CK1 CHECK (FileSizeKB > 0);
ALTER TABLE ORG09_ModerationCase ADD CONSTRAINT ORG09_ModerationCase_PK PRIMARY KEY (ModerationCaseKey);
ALTER TABLE ORG09_ModerationCase ADD CONSTRAINT ORG09_ModerationCase_AppealKey_UN UNIQUE (AppealKey);
ALTER TABLE ORG09_ModerationCase ADD CONSTRAINT ORG09_ModerationCase_AbuseAlertKey_UN UNIQUE (AbuseAlertKey);
ALTER TABLE ORG09_ModerationCase ADD CONSTRAINT ORG09_ModerationCase_RecruitmentReportKey_UN UNIQUE (RecruitmentReportKey);
ALTER TABLE ORG09_ModerationCase ADD CONSTRAINT ORG09_ModerationCase_PublishedScoreKey_UN UNIQUE (PublishedScoreKey);
ALTER TABLE ORG09_ModerationCase ADD CONSTRAINT ORG09_ModerationCase_CK1 CHECK (NVL2(AppealKey, 1, 0) + NVL2(AbuseAlertKey, 1, 0) + NVL2(RecruitmentReportKey, 1, 0) + NVL2(PublishedScoreKey, 1, 0) = 1);
ALTER TABLE ORG09_ModerationCase ADD CONSTRAINT ORG09_ModerationCase_CK2 CHECK (DueDate >= TRUNC(OpenedAt));
ALTER TABLE ORG09_CaseFile ADD CONSTRAINT ORG09_CaseFile_PK PRIMARY KEY (CaseFileKey);
ALTER TABLE ORG09_CaseFile ADD CONSTRAINT ORG09_CaseFile_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG09_CaseAssignment ADD CONSTRAINT ORG09_CaseAssignment_PK PRIMARY KEY (CaseAssignmentKey);
ALTER TABLE ORG09_CaseAssignment ADD CONSTRAINT ORG09_CaseAssignment_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG09_CaseAssignment ADD CONSTRAINT ORG09_CaseAssignment_CK1 CHECK (UnassignedAt IS NULL OR UnassignedAt >= AssignedAt);
ALTER TABLE ORG09_CaseAssignment ADD CONSTRAINT ORG09_CaseAssignment_CK2 CHECK (IsCurrent = 1 OR UnassignedAt IS NOT NULL);
ALTER TABLE ORG09_ModeratorDecision ADD CONSTRAINT ORG09_ModeratorDecision_PK PRIMARY KEY (ModeratorDecisionKey);
ALTER TABLE ORG09_ModeratorDecision ADD CONSTRAINT ORG09_ModeratorDecision_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG09_DecisionType ADD CONSTRAINT ORG09_DecisionType_PK PRIMARY KEY (DecisionTypeKey);
ALTER TABLE ORG09_DecisionType ADD CONSTRAINT ORG09_DecisionType_DecisionTypeName_UN UNIQUE (DecisionTypeName);
ALTER TABLE ORG09_PrivacyRequestType ADD CONSTRAINT ORG09_PrivacyRequestType_PK PRIMARY KEY (PrivacyRequestTypeKey);
ALTER TABLE ORG09_PrivacyRequestType ADD CONSTRAINT ORG09_PrivacyRequestType_PrivacyRequestTypeName_UN UNIQUE (PrivacyRequestTypeName);
ALTER TABLE ORG09_PrivacyRequest ADD CONSTRAINT ORG09_PrivacyRequest_PK PRIMARY KEY (PrivacyRequestKey);
ALTER TABLE ORG09_PrivacyRequest ADD CONSTRAINT ORG09_PrivacyRequest_CK1 CHECK (DueDate >= TRUNC(ReceivedAt));
ALTER TABLE ORG09_PrivacyRequest ADD CONSTRAINT ORG09_PrivacyRequest_CK2 CHECK (ExtendedDueDate IS NULL OR ExtendedDueDate > DueDate);
ALTER TABLE ORG09_PrivacyRequestStatusChange ADD CONSTRAINT ORG09_PrivacyRequestStatusChange_PK PRIMARY KEY (PrivacyRequestStatusChangeKey);
ALTER TABLE ORG09_PrivacyRequestStatusChange ADD CONSTRAINT ORG09_PrivacyRequestStatusChange_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG09_PrivacyRequestStatus ADD CONSTRAINT ORG09_PrivacyRequestStatus_PK PRIMARY KEY (PrivacyRequestStatusKey);
ALTER TABLE ORG09_PrivacyRequestStatus ADD CONSTRAINT ORG09_PrivacyRequestStatus_PrivacyRequestStatusName_UN UNIQUE (PrivacyRequestStatusName);
ALTER TABLE ORG09_DataCategory ADD CONSTRAINT ORG09_DataCategory_PK PRIMARY KEY (DataCategoryKey);
ALTER TABLE ORG09_DataCategory ADD CONSTRAINT ORG09_DataCategory_DataCategoryName_UN UNIQUE (DataCategoryName);
ALTER TABLE ORG09_PrivacyRequestScope ADD CONSTRAINT ORG09_PrivacyRequestScope_PK PRIMARY KEY (PrivacyRequestScopeKey);
ALTER TABLE ORG09_PrivacyRequestScope ADD CONSTRAINT ORG09_PrivacyRequestScope_UN UNIQUE (PrivacyRequestKey, DataCategoryKey);
ALTER TABLE ORG09_PrivacyAction ADD CONSTRAINT ORG09_PrivacyAction_PK PRIMARY KEY (PrivacyActionKey);
ALTER TABLE ORG09_PrivacyAction ADD CONSTRAINT ORG09_PrivacyAction_CK1 CHECK (AffectedRowCount >= 0);
ALTER TABLE ORG09_PrivacyActionType ADD CONSTRAINT ORG09_PrivacyActionType_PK PRIMARY KEY (PrivacyActionTypeKey);
ALTER TABLE ORG09_PrivacyActionType ADD CONSTRAINT ORG09_PrivacyActionType_PrivacyActionTypeName_UN UNIQUE (PrivacyActionTypeName);

ALTER TABLE ORG09_UserRole ADD CONSTRAINT ORG09_UserRole_SystemUser_FK FOREIGN KEY (SystemUserKey) REFERENCES ORG09_SystemUser (SystemUserKey);
ALTER TABLE ORG09_UserRole ADD CONSTRAINT ORG09_UserRole_Role_FK FOREIGN KEY (RoleKey) REFERENCES ORG09_Role (RoleKey);
ALTER TABLE ORG09_EmployerRepresentative ADD CONSTRAINT ORG09_EmployerRepresentative_SystemUser_FK FOREIGN KEY (SystemUserKey) REFERENCES ORG09_SystemUser (SystemUserKey);
ALTER TABLE ORG09_Appeal ADD CONSTRAINT ORG09_Appeal_EmployerRepresentative_FK FOREIGN KEY (EmployerRepresentativeKey) REFERENCES ORG09_EmployerRepresentative (EmployerRepresentativeKey);
ALTER TABLE ORG09_Appeal ADD CONSTRAINT ORG09_Appeal_AppealReason_FK FOREIGN KEY (AppealReasonKey) REFERENCES ORG09_AppealReason (AppealReasonKey);
ALTER TABLE ORG09_AppealAttachment ADD CONSTRAINT ORG09_AppealAttachment_Appeal_FK FOREIGN KEY (AppealKey) REFERENCES ORG09_Appeal (AppealKey);
ALTER TABLE ORG09_ModerationCase ADD CONSTRAINT ORG09_ModerationCase_Appeal_FK FOREIGN KEY (AppealKey) REFERENCES ORG09_Appeal (AppealKey);
ALTER TABLE ORG09_CaseFile ADD CONSTRAINT ORG09_CaseFile_ModerationCase_FK FOREIGN KEY (ModerationCaseKey) REFERENCES ORG09_ModerationCase (ModerationCaseKey);
ALTER TABLE ORG09_CaseAssignment ADD CONSTRAINT ORG09_CaseAssignment_ModerationCase_FK FOREIGN KEY (ModerationCaseKey) REFERENCES ORG09_ModerationCase (ModerationCaseKey);
ALTER TABLE ORG09_CaseAssignment ADD CONSTRAINT ORG09_CaseAssignment_SystemUser_FK FOREIGN KEY (SystemUserKey) REFERENCES ORG09_SystemUser (SystemUserKey);
ALTER TABLE ORG09_ModeratorDecision ADD CONSTRAINT ORG09_ModeratorDecision_ModerationCase_FK FOREIGN KEY (ModerationCaseKey) REFERENCES ORG09_ModerationCase (ModerationCaseKey);
ALTER TABLE ORG09_ModeratorDecision ADD CONSTRAINT ORG09_ModeratorDecision_DecisionType_FK FOREIGN KEY (DecisionTypeKey) REFERENCES ORG09_DecisionType (DecisionTypeKey);
ALTER TABLE ORG09_ModeratorDecision ADD CONSTRAINT ORG09_ModeratorDecision_SystemUser_FK FOREIGN KEY (SystemUserKey) REFERENCES ORG09_SystemUser (SystemUserKey);
ALTER TABLE ORG09_PrivacyRequest ADD CONSTRAINT ORG09_PrivacyRequest_PrivacyRequestType_FK FOREIGN KEY (PrivacyRequestTypeKey) REFERENCES ORG09_PrivacyRequestType (PrivacyRequestTypeKey);
ALTER TABLE ORG09_PrivacyRequestStatusChange ADD CONSTRAINT ORG09_PrivacyRequestStatusChange_PrivacyRequest_FK FOREIGN KEY (PrivacyRequestKey) REFERENCES ORG09_PrivacyRequest (PrivacyRequestKey);
ALTER TABLE ORG09_PrivacyRequestStatusChange ADD CONSTRAINT ORG09_PrivacyRequestStatusChange_PrivacyRequestStatus_FK FOREIGN KEY (PrivacyRequestStatusKey) REFERENCES ORG09_PrivacyRequestStatus (PrivacyRequestStatusKey);
ALTER TABLE ORG09_PrivacyRequestStatusChange ADD CONSTRAINT ORG09_PrivacyRequestStatusChange_SystemUser_FK FOREIGN KEY (SystemUserKey) REFERENCES ORG09_SystemUser (SystemUserKey);
ALTER TABLE ORG09_PrivacyRequestScope ADD CONSTRAINT ORG09_PrivacyRequestScope_PrivacyRequest_FK FOREIGN KEY (PrivacyRequestKey) REFERENCES ORG09_PrivacyRequest (PrivacyRequestKey);
ALTER TABLE ORG09_PrivacyRequestScope ADD CONSTRAINT ORG09_PrivacyRequestScope_DataCategory_FK FOREIGN KEY (DataCategoryKey) REFERENCES ORG09_DataCategory (DataCategoryKey);
ALTER TABLE ORG09_PrivacyAction ADD CONSTRAINT ORG09_PrivacyAction_PrivacyRequestScope_FK FOREIGN KEY (PrivacyRequestScopeKey) REFERENCES ORG09_PrivacyRequestScope (PrivacyRequestScopeKey);
ALTER TABLE ORG09_PrivacyAction ADD CONSTRAINT ORG09_PrivacyAction_PrivacyActionType_FK FOREIGN KEY (PrivacyActionTypeKey) REFERENCES ORG09_PrivacyActionType (PrivacyActionTypeKey);

-- Unikalne tylko w części wierszy, np. jeden aktualny wiersz (unikalny indeks funkcyjny).
CREATE UNIQUE INDEX ORG09_UserRole_UX ON ORG09_UserRole (CASE WHEN IsCurrent = 1 THEN SystemUserKey END, CASE WHEN IsCurrent = 1 THEN RoleKey END);
CREATE UNIQUE INDEX ORG09_EmployerRepresentative_UX ON ORG09_EmployerRepresentative (CASE WHEN IsCurrent = 1 THEN SystemUserKey END, CASE WHEN IsCurrent = 1 THEN EmployerKey END);
CREATE UNIQUE INDEX ORG09_CaseFile_UX ON ORG09_CaseFile (CASE WHEN IsCurrent = 1 THEN ModerationCaseKey END);
CREATE UNIQUE INDEX ORG09_CaseAssignment_UX ON ORG09_CaseAssignment (CASE WHEN IsCurrent = 1 THEN ModerationCaseKey END);
CREATE UNIQUE INDEX ORG09_ModeratorDecision_UX ON ORG09_ModeratorDecision (CASE WHEN IsCurrent = 1 THEN ModerationCaseKey END);
CREATE UNIQUE INDEX ORG09_PrivacyRequestStatusChange_UX ON ORG09_PrivacyRequestStatusChange (CASE WHEN IsCurrent = 1 THEN PrivacyRequestKey END);

-- Przykładowe wiersze: w słownikach to warianty, o które pytaliśmy („jakie mogą być warianty?”).
INSERT INTO ORG09_Role (RoleKey, RoleName, RoleDescription) VALUES (1, 'Administrator', 'Zarządza kontami i ustawieniami systemu');
INSERT INTO ORG09_Role (RoleKey, RoleName, RoleDescription) VALUES (2, 'Moderator', 'Rozstrzyga zgłoszenia, alerty i powiązania kont');
INSERT INTO ORG09_Role (RoleKey, RoleName, RoleDescription) VALUES (3, 'Analityk danych', 'Przegląda dane i wyniki, bez prawa zmian');
INSERT INTO ORG09_Role (RoleKey, RoleName, RoleDescription) VALUES (4, 'Inspektor ochrony danych', 'Obsługuje wnioski RODO');
INSERT INTO ORG09_Role (RoleKey, RoleName, RoleDescription) VALUES (5, 'Przedstawiciel firmy', 'Osoba z firmy, która może się odwołać od oceny');
INSERT INTO ORG09_AppealReason (AppealReasonKey, AppealReasonName) VALUES (1, 'Błąd w danych');
INSERT INTO ORG09_AppealReason (AppealReasonKey, AppealReasonName) VALUES (2, 'Stanowisko już obsadzone');
INSERT INTO ORG09_AppealReason (AppealReasonKey, AppealReasonName) VALUES (3, 'To nie nasze ogłoszenie');
INSERT INTO ORG09_AppealReason (AppealReasonKey, AppealReasonName) VALUES (4, 'Inny powód');
INSERT INTO ORG09_DecisionType (DecisionTypeKey, DecisionTypeName) VALUES (1, 'Uznano za zasadne');
INSERT INTO ORG09_DecisionType (DecisionTypeKey, DecisionTypeName) VALUES (2, 'Uznano częściowo');
INSERT INTO ORG09_DecisionType (DecisionTypeKey, DecisionTypeName) VALUES (3, 'Uznano za bezzasadne');
INSERT INTO ORG09_PrivacyRequestType (PrivacyRequestTypeKey, PrivacyRequestTypeName) VALUES (1, 'Dostęp do danych (art. 15)');
INSERT INTO ORG09_PrivacyRequestType (PrivacyRequestTypeKey, PrivacyRequestTypeName) VALUES (2, 'Sprostowanie danych (art. 16)');
INSERT INTO ORG09_PrivacyRequestType (PrivacyRequestTypeKey, PrivacyRequestTypeName) VALUES (3, 'Usunięcie danych (art. 17)');
INSERT INTO ORG09_PrivacyRequestType (PrivacyRequestTypeKey, PrivacyRequestTypeName) VALUES (4, 'Ograniczenie przetwarzania (art. 18)');
INSERT INTO ORG09_PrivacyRequestType (PrivacyRequestTypeKey, PrivacyRequestTypeName) VALUES (5, 'Przeniesienie danych (art. 20)');
INSERT INTO ORG09_PrivacyRequestType (PrivacyRequestTypeKey, PrivacyRequestTypeName) VALUES (6, 'Sprzeciw (art. 21)');
INSERT INTO ORG09_PrivacyRequestStatus (PrivacyRequestStatusKey, PrivacyRequestStatusName) VALUES (1, 'Przyjęty');
INSERT INTO ORG09_PrivacyRequestStatus (PrivacyRequestStatusKey, PrivacyRequestStatusName) VALUES (2, 'W realizacji');
INSERT INTO ORG09_PrivacyRequestStatus (PrivacyRequestStatusKey, PrivacyRequestStatusName) VALUES (3, 'Zrealizowany');
INSERT INTO ORG09_PrivacyRequestStatus (PrivacyRequestStatusKey, PrivacyRequestStatusName) VALUES (4, 'Odrzucony');
INSERT INTO ORG09_DataCategory (DataCategoryKey, DataCategoryName) VALUES (1, 'Pseudonim');
INSERT INTO ORG09_DataCategory (DataCategoryKey, DataCategoryName) VALUES (2, 'Aplikacje');
INSERT INTO ORG09_DataCategory (DataCategoryKey, DataCategoryName) VALUES (3, 'Zgody');
INSERT INTO ORG09_DataCategory (DataCategoryKey, DataCategoryName) VALUES (4, 'Przypomnienia');
INSERT INTO ORG09_DataCategory (DataCategoryKey, DataCategoryName) VALUES (5, 'Zgłoszenia wyniku rekrutacji');
INSERT INTO ORG09_DataCategory (DataCategoryKey, DataCategoryName) VALUES (6, 'Skrót cech urządzenia');
INSERT INTO ORG09_PrivacyActionType (PrivacyActionTypeKey, PrivacyActionTypeName) VALUES (1, 'Wydano kopię danych');
INSERT INTO ORG09_PrivacyActionType (PrivacyActionTypeKey, PrivacyActionTypeName) VALUES (2, 'Usunięto dane');
INSERT INTO ORG09_PrivacyActionType (PrivacyActionTypeKey, PrivacyActionTypeName) VALUES (3, 'Zanonimizowano dane');
INSERT INTO ORG09_PrivacyActionType (PrivacyActionTypeKey, PrivacyActionTypeName) VALUES (4, 'Poprawiono dane');
INSERT INTO ORG09_PrivacyActionType (PrivacyActionTypeKey, PrivacyActionTypeName) VALUES (5, 'Wstrzymano przetwarzanie');
COMMIT;
