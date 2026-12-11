-- Organizm 6: Użytkownik nakładki, aplikacje i odpowiedzi firm
-- Konto osoby szukającej pracy (imię, nazwisko, e-mail), logowania i zgody, jej aplikacje, przypomnienia e-mailem i zgłoszenia, czy firma odpowiedziała.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.

CREATE TABLE ORG06_AppUser (
    AppUserKey     NUMBER(8)      NOT NULL,
    FirstName      VARCHAR2(60)   NOT NULL,
    LastName       VARCHAR2(80)   NOT NULL,
    Email          VARCHAR2(200)  NOT NULL,
    PhoneNumber    VARCHAR2(20),
    PasswordHash   VARCHAR2(100),
    CreatedAt      TIMESTAMP      NOT NULL,
    IsActive       NUMBER(1)      NOT NULL,
    DeactivatedAt  TIMESTAMP
);

CREATE TABLE ORG06_UserSession (
    UserSessionKey  NUMBER(9)     NOT NULL,
    AppUserKey      NUMBER(8)     NOT NULL,
    StartedAt       TIMESTAMP     NOT NULL,
    EndedAt         TIMESTAMP,
    IsSuccessful    NUMBER(1)     NOT NULL,
    ClientHash      VARCHAR2(64)  NOT NULL
);

CREATE TABLE ORG06_Consent (
    ConsentKey             NUMBER(9)  NOT NULL,
    AppUserKey             NUMBER(8)  NOT NULL,
    ConsentTextVersionKey  NUMBER(3)  NOT NULL,
    IsGranted              NUMBER(1)  NOT NULL,
    DecidedAt              TIMESTAMP  NOT NULL
);

CREATE TABLE ORG06_ConsentTextVersion (
    ConsentTextVersionKey  NUMBER(3)     NOT NULL,
    ConsentTypeKey         NUMBER(2)     NOT NULL,
    VersionLabel           VARCHAR2(10)  NOT NULL,
    ConsentText            CLOB          NOT NULL,
    ValidFrom              DATE          NOT NULL,
    ValidTo                DATE,
    IsCurrent              NUMBER(1)     NOT NULL
);

CREATE TABLE ORG06_ConsentType (
    ConsentTypeKey   NUMBER(2)     NOT NULL,
    ConsentTypeName  VARCHAR2(60)  NOT NULL
);

CREATE TABLE ORG06_ApplicationSource (
    ApplicationSourceKey   NUMBER(1)     NOT NULL,
    ApplicationSourceName  VARCHAR2(60)  NOT NULL
);

CREATE TABLE ORG06_Application (
    ApplicationKey        NUMBER(10)  NOT NULL,
    AppUserKey            NUMBER(8)   NOT NULL,
    JobPostingKey         NUMBER(9)   NOT NULL,
    ApplicationSourceKey  NUMBER(1)   NOT NULL,
    AppliedAt             TIMESTAMP   NOT NULL,
    PlatformConfirmedAt   TIMESTAMP,
    DataDeliveryKey       NUMBER(10)
);

CREATE TABLE ORG06_ApplicationStatusChange (
    ApplicationStatusChangeKey  NUMBER(10)  NOT NULL,
    ApplicationKey              NUMBER(10)  NOT NULL,
    ApplicationStatusKey        NUMBER(2)   NOT NULL,
    ChangedAt                   TIMESTAMP   NOT NULL,
    IsCurrent                   NUMBER(1)   NOT NULL
);

CREATE TABLE ORG06_ApplicationStatus (
    ApplicationStatusKey   NUMBER(2)     NOT NULL,
    ApplicationStatusName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG06_Reminder (
    ReminderKey         NUMBER(10)  NOT NULL,
    ApplicationKey      NUMBER(10)  NOT NULL,
    ReminderNumber      NUMBER(1)   NOT NULL,
    ReminderChannelKey  NUMBER(1)   NOT NULL,
    ReminderStatusKey   NUMBER(2)   NOT NULL,
    PlannedAt           TIMESTAMP   NOT NULL,
    SentAt              TIMESTAMP,
    AnsweredAt          TIMESTAMP
);

CREATE TABLE ORG06_ReminderChannel (
    ReminderChannelKey   NUMBER(1)     NOT NULL,
    ReminderChannelName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG06_ReminderStatus (
    ReminderStatusKey   NUMBER(2)     NOT NULL,
    ReminderStatusName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG06_RecruitmentReport (
    RecruitmentReportKey  NUMBER(9)   NOT NULL,
    ApplicationKey        NUMBER(10)  NOT NULL,
    ReportOutcomeKey      NUMBER(2)   NOT NULL,
    RecruitmentStageKey   NUMBER(2)   NOT NULL,
    ReportChannelKey      NUMBER(1)   NOT NULL,
    ReminderKey           NUMBER(10),
    ReportedAt            TIMESTAMP   NOT NULL,
    DaysSinceApplication  NUMBER(4)   NOT NULL
);

CREATE TABLE ORG06_ReportOutcome (
    ReportOutcomeKey    NUMBER(2)     NOT NULL,
    ReportOutcomeName   VARCHAR2(40)  NOT NULL,
    IsEmployerResponse  NUMBER(1)     NOT NULL
);

CREATE TABLE ORG06_RecruitmentStage (
    RecruitmentStageKey   NUMBER(2)     NOT NULL,
    RecruitmentStageName  VARCHAR2(40)  NOT NULL,
    StageRank             NUMBER(2)     NOT NULL
);

CREATE TABLE ORG06_ReportChannel (
    ReportChannelKey   NUMBER(1)     NOT NULL,
    ReportChannelName  VARCHAR2(40)  NOT NULL
);

COMMENT ON TABLE ORG06_AppUser IS 'Konto osoby, która loguje się do nakładki albo do panelu: użytkownik szukający pracy, pracownik Ghost-Job Scanner albo przedstawiciel firmy.';
COMMENT ON COLUMN ORG06_AppUser.AppUserKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_AppUser.FirstName IS 'Imię';
COMMENT ON COLUMN ORG06_AppUser.LastName IS 'Nazwisko';
COMMENT ON COLUMN ORG06_AppUser.Email IS 'Adres e-mail – login i adres, na który wysyłamy przypomnienia';
COMMENT ON COLUMN ORG06_AppUser.PhoneNumber IS 'Telefon (podaje, kto chce)';
COMMENT ON COLUMN ORG06_AppUser.PasswordHash IS 'Skrót hasła (np. bcrypt) – nigdy samo hasło; puste przy logowaniu kontem Google';
COMMENT ON COLUMN ORG06_AppUser.CreatedAt IS 'Kiedy założono konto';
COMMENT ON COLUMN ORG06_AppUser.IsActive IS '1 = konto aktywne, 0 = wyłączone';
COMMENT ON COLUMN ORG06_AppUser.DeactivatedAt IS 'Kiedy wyłączono (puste = aktywne)';

COMMENT ON TABLE ORG06_UserSession IS 'Sesja logowania do nakładki albo panelu – także nieudana próba (flaga 0).';
COMMENT ON COLUMN ORG06_UserSession.UserSessionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_UserSession.AppUserKey IS 'Kto się logował';
COMMENT ON COLUMN ORG06_UserSession.StartedAt IS 'Początek';
COMMENT ON COLUMN ORG06_UserSession.EndedAt IS 'Koniec (puste = trwa)';
COMMENT ON COLUMN ORG06_UserSession.IsSuccessful IS '1 = zalogowano, 0 = nieudana próba';
COMMENT ON COLUMN ORG06_UserSession.ClientHash IS 'Skrót przeglądarki i adresu IP – samego adresu nie zapisujemy';

COMMENT ON TABLE ORG06_Consent IS 'Decyzja użytkownika o zgodzie – udzielenie albo wycofanie to nowy wiersz.';
COMMENT ON COLUMN ORG06_Consent.ConsentKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_Consent.AppUserKey IS 'Użytkownik';
COMMENT ON COLUMN ORG06_Consent.ConsentTextVersionKey IS 'Treść zgody, którą widział';
COMMENT ON COLUMN ORG06_Consent.IsGranted IS '1 = zgoda udzielona, 0 = wycofana';
COMMENT ON COLUMN ORG06_Consent.DecidedAt IS 'Kiedy';

COMMENT ON TABLE ORG06_ConsentTextVersion IS 'Wersja treści zgody, którą użytkownik zobaczył; aktualna jest jedna na rodzaj zgody.';
COMMENT ON COLUMN ORG06_ConsentTextVersion.ConsentTextVersionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_ConsentTextVersion.ConsentTypeKey IS 'Na co jest zgoda';
COMMENT ON COLUMN ORG06_ConsentTextVersion.VersionLabel IS 'Oznaczenie wersji, np. 1.2';
COMMENT ON COLUMN ORG06_ConsentTextVersion.ConsentText IS 'Pełna treść zgody';
COMMENT ON COLUMN ORG06_ConsentTextVersion.ValidFrom IS 'Od kiedy pokazywana';
COMMENT ON COLUMN ORG06_ConsentTextVersion.ValidTo IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG06_ConsentTextVersion.IsCurrent IS '1 = wersja pokazywana teraz';

COMMENT ON TABLE ORG06_ConsentType IS 'Na co użytkownik się zgadza.';
COMMENT ON COLUMN ORG06_ConsentType.ConsentTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_ConsentType.ConsentTypeName IS 'Nazwa zgody';

COMMENT ON TABLE ORG06_ApplicationSource IS 'Skąd wiemy o aplikacji.';
COMMENT ON COLUMN ORG06_ApplicationSource.ApplicationSourceKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_ApplicationSource.ApplicationSourceName IS 'Nazwa źródła';

COMMENT ON TABLE ORG06_Application IS 'Aplikacja użytkownika na ogłoszenie – wysłane CV.';
COMMENT ON COLUMN ORG06_Application.ApplicationKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_Application.AppUserKey IS 'Kto aplikował';
COMMENT ON COLUMN ORG06_Application.JobPostingKey IS 'Na które ogłoszenie';
COMMENT ON COLUMN ORG06_Application.ApplicationSourceKey IS 'Skąd wiemy o aplikacji';
COMMENT ON COLUMN ORG06_Application.AppliedAt IS 'Kiedy wysłał CV';
COMMENT ON COLUMN ORG06_Application.PlatformConfirmedAt IS 'Kiedy platforma potwierdziła aplikację (puste = niepotwierdzona)';
COMMENT ON COLUMN ORG06_Application.DataDeliveryKey IS 'Dostawa, w której przyszło potwierdzenie od platformy';

COMMENT ON TABLE ORG06_ApplicationStatusChange IS 'Zmiana stanu aplikacji w systemie rekrutacyjnym firmy – historia; aktualny stan jest jeden.';
COMMENT ON COLUMN ORG06_ApplicationStatusChange.ApplicationStatusChangeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_ApplicationStatusChange.ApplicationKey IS 'Aplikacja';
COMMENT ON COLUMN ORG06_ApplicationStatusChange.ApplicationStatusKey IS 'Nowy stan';
COMMENT ON COLUMN ORG06_ApplicationStatusChange.ChangedAt IS 'Kiedy';
COMMENT ON COLUMN ORG06_ApplicationStatusChange.IsCurrent IS '1 = stan aktualny';

COMMENT ON TABLE ORG06_ApplicationStatus IS 'Stan aplikacji w systemie rekrutacyjnym firmy.';
COMMENT ON COLUMN ORG06_ApplicationStatus.ApplicationStatusKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_ApplicationStatus.ApplicationStatusName IS 'Nazwa stanu';

COMMENT ON TABLE ORG06_Reminder IS 'Przypomnienie, które wysyłamy użytkownikowi: „Czy firma odpowiedziała?”.';
COMMENT ON COLUMN ORG06_Reminder.ReminderKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_Reminder.ApplicationKey IS 'Aplikacja, o którą pytamy';
COMMENT ON COLUMN ORG06_Reminder.ReminderNumber IS 'Które to przypomnienie (1, 2…)';
COMMENT ON COLUMN ORG06_Reminder.ReminderChannelKey IS 'Jak wysłano';
COMMENT ON COLUMN ORG06_Reminder.ReminderStatusKey IS 'Co się stało z przypomnieniem';
COMMENT ON COLUMN ORG06_Reminder.PlannedAt IS 'Kiedy wysłać: dzień aplikacji + liczba dni z ustawień (teraz 30), godzina 10:00';
COMMENT ON COLUMN ORG06_Reminder.SentAt IS 'Kiedy wysłano (puste = jeszcze czeka)';
COMMENT ON COLUMN ORG06_Reminder.AnsweredAt IS 'Kiedy użytkownik odpowiedział (puste = jeszcze nie)';

COMMENT ON TABLE ORG06_ReminderChannel IS 'Jak wysyłamy przypomnienie.';
COMMENT ON COLUMN ORG06_ReminderChannel.ReminderChannelKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_ReminderChannel.ReminderChannelName IS 'Nazwa kanału';

COMMENT ON TABLE ORG06_ReminderStatus IS 'Los przypomnienia.';
COMMENT ON COLUMN ORG06_ReminderStatus.ReminderStatusKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_ReminderStatus.ReminderStatusName IS 'Nazwa stanu przypomnienia';

COMMENT ON TABLE ORG06_RecruitmentReport IS 'Zgłoszenie wyniku rekrutacji: co stało się po aplikacji – tylko dopisujemy, nie poprawiamy.';
COMMENT ON COLUMN ORG06_RecruitmentReport.RecruitmentReportKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_RecruitmentReport.ApplicationKey IS 'Której aplikacji dotyczy (kto i na jakie ogłoszenie)';
COMMENT ON COLUMN ORG06_RecruitmentReport.ReportOutcomeKey IS 'Wynik';
COMMENT ON COLUMN ORG06_RecruitmentReport.RecruitmentStageKey IS 'Na którym etapie się skończyło';
COMMENT ON COLUMN ORG06_RecruitmentReport.ReportChannelKey IS 'Jak zgłoszono';
COMMENT ON COLUMN ORG06_RecruitmentReport.ReminderKey IS 'Przypomnienie, po którym przyszło zgłoszenie';
COMMENT ON COLUMN ORG06_RecruitmentReport.ReportedAt IS 'Kiedy zgłoszono';
COMMENT ON COLUMN ORG06_RecruitmentReport.DaysSinceApplication IS 'Ile dni minęło od aplikacji – liczone przy zapisie';

COMMENT ON TABLE ORG06_ReportOutcome IS 'Wynik rekrutacji według użytkownika.';
COMMENT ON COLUMN ORG06_ReportOutcome.ReportOutcomeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_ReportOutcome.ReportOutcomeName IS 'Nazwa wyniku';
COMMENT ON COLUMN ORG06_ReportOutcome.IsEmployerResponse IS '1 = firma odpowiedziała (liczy się do odsetka odpowiedzi)';

COMMENT ON TABLE ORG06_RecruitmentStage IS 'Etap rekrutacji.';
COMMENT ON COLUMN ORG06_RecruitmentStage.RecruitmentStageKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_RecruitmentStage.RecruitmentStageName IS 'Nazwa etapu';
COMMENT ON COLUMN ORG06_RecruitmentStage.StageRank IS 'Kolejność etapów';

COMMENT ON TABLE ORG06_ReportChannel IS 'Jak przyszło zgłoszenie.';
COMMENT ON COLUMN ORG06_ReportChannel.ReportChannelKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_ReportChannel.ReportChannelName IS 'Nazwa kanału';

ALTER TABLE ORG06_AppUser ADD CONSTRAINT ORG06_AppUser_PK PRIMARY KEY (AppUserKey);
ALTER TABLE ORG06_AppUser ADD CONSTRAINT ORG06_AppUser_Email_UN UNIQUE (Email);
ALTER TABLE ORG06_AppUser ADD CONSTRAINT ORG06_AppUser_IsActive_CK CHECK (IsActive IN (0, 1));
ALTER TABLE ORG06_AppUser ADD CONSTRAINT ORG06_AppUser_CK1 CHECK (DeactivatedAt IS NULL OR DeactivatedAt >= CreatedAt);
ALTER TABLE ORG06_AppUser ADD CONSTRAINT ORG06_AppUser_CK2 CHECK (IsActive = 1 OR DeactivatedAt IS NOT NULL);
ALTER TABLE ORG06_AppUser ADD CONSTRAINT ORG06_AppUser_CK3 CHECK (REGEXP_LIKE(Email, '^[^@ ]+@[^@ ]+[.][^@ ]+$'));
ALTER TABLE ORG06_UserSession ADD CONSTRAINT ORG06_UserSession_PK PRIMARY KEY (UserSessionKey);
ALTER TABLE ORG06_UserSession ADD CONSTRAINT ORG06_UserSession_IsSuccessful_CK CHECK (IsSuccessful IN (0, 1));
ALTER TABLE ORG06_UserSession ADD CONSTRAINT ORG06_UserSession_CK1 CHECK (EndedAt IS NULL OR EndedAt >= StartedAt);
ALTER TABLE ORG06_Consent ADD CONSTRAINT ORG06_Consent_PK PRIMARY KEY (ConsentKey);
ALTER TABLE ORG06_Consent ADD CONSTRAINT ORG06_Consent_IsGranted_CK CHECK (IsGranted IN (0, 1));
ALTER TABLE ORG06_ConsentTextVersion ADD CONSTRAINT ORG06_ConsentTextVersion_PK PRIMARY KEY (ConsentTextVersionKey);
ALTER TABLE ORG06_ConsentTextVersion ADD CONSTRAINT ORG06_ConsentTextVersion_UN UNIQUE (ConsentTypeKey, VersionLabel);
ALTER TABLE ORG06_ConsentTextVersion ADD CONSTRAINT ORG06_ConsentTextVersion_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG06_ConsentTextVersion ADD CONSTRAINT ORG06_ConsentTextVersion_CK1 CHECK (ValidTo IS NULL OR ValidTo >= ValidFrom);
ALTER TABLE ORG06_ConsentTextVersion ADD CONSTRAINT ORG06_ConsentTextVersion_CK2 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG06_ConsentType ADD CONSTRAINT ORG06_ConsentType_PK PRIMARY KEY (ConsentTypeKey);
ALTER TABLE ORG06_ConsentType ADD CONSTRAINT ORG06_ConsentType_ConsentTypeName_UN UNIQUE (ConsentTypeName);
ALTER TABLE ORG06_ApplicationSource ADD CONSTRAINT ORG06_ApplicationSource_PK PRIMARY KEY (ApplicationSourceKey);
ALTER TABLE ORG06_ApplicationSource ADD CONSTRAINT ORG06_ApplicationSource_ApplicationSourceName_UN UNIQUE (ApplicationSourceName);
ALTER TABLE ORG06_Application ADD CONSTRAINT ORG06_Application_PK PRIMARY KEY (ApplicationKey);
ALTER TABLE ORG06_Application ADD CONSTRAINT ORG06_Application_UN UNIQUE (AppUserKey, JobPostingKey);
ALTER TABLE ORG06_Application ADD CONSTRAINT ORG06_Application_CK1 CHECK (PlatformConfirmedAt IS NULL OR PlatformConfirmedAt >= AppliedAt);
ALTER TABLE ORG06_ApplicationStatusChange ADD CONSTRAINT ORG06_ApplicationStatusChange_PK PRIMARY KEY (ApplicationStatusChangeKey);
ALTER TABLE ORG06_ApplicationStatusChange ADD CONSTRAINT ORG06_ApplicationStatusChange_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG06_ApplicationStatus ADD CONSTRAINT ORG06_ApplicationStatus_PK PRIMARY KEY (ApplicationStatusKey);
ALTER TABLE ORG06_ApplicationStatus ADD CONSTRAINT ORG06_ApplicationStatus_ApplicationStatusName_UN UNIQUE (ApplicationStatusName);
ALTER TABLE ORG06_Reminder ADD CONSTRAINT ORG06_Reminder_PK PRIMARY KEY (ReminderKey);
ALTER TABLE ORG06_Reminder ADD CONSTRAINT ORG06_Reminder_UN UNIQUE (ApplicationKey, ReminderNumber);
ALTER TABLE ORG06_Reminder ADD CONSTRAINT ORG06_Reminder_CK1 CHECK (ReminderNumber >= 1);
ALTER TABLE ORG06_Reminder ADD CONSTRAINT ORG06_Reminder_CK2 CHECK (SentAt IS NULL OR SentAt >= PlannedAt);
ALTER TABLE ORG06_Reminder ADD CONSTRAINT ORG06_Reminder_CK3 CHECK (AnsweredAt IS NULL OR AnsweredAt >= SentAt);
ALTER TABLE ORG06_Reminder ADD CONSTRAINT ORG06_Reminder_CK4 CHECK (AnsweredAt IS NULL OR SentAt IS NOT NULL);
ALTER TABLE ORG06_ReminderChannel ADD CONSTRAINT ORG06_ReminderChannel_PK PRIMARY KEY (ReminderChannelKey);
ALTER TABLE ORG06_ReminderChannel ADD CONSTRAINT ORG06_ReminderChannel_ReminderChannelName_UN UNIQUE (ReminderChannelName);
ALTER TABLE ORG06_ReminderStatus ADD CONSTRAINT ORG06_ReminderStatus_PK PRIMARY KEY (ReminderStatusKey);
ALTER TABLE ORG06_ReminderStatus ADD CONSTRAINT ORG06_ReminderStatus_ReminderStatusName_UN UNIQUE (ReminderStatusName);
ALTER TABLE ORG06_RecruitmentReport ADD CONSTRAINT ORG06_RecruitmentReport_PK PRIMARY KEY (RecruitmentReportKey);
ALTER TABLE ORG06_RecruitmentReport ADD CONSTRAINT ORG06_RecruitmentReport_CK1 CHECK (DaysSinceApplication >= 0);
ALTER TABLE ORG06_ReportOutcome ADD CONSTRAINT ORG06_ReportOutcome_PK PRIMARY KEY (ReportOutcomeKey);
ALTER TABLE ORG06_ReportOutcome ADD CONSTRAINT ORG06_ReportOutcome_ReportOutcomeName_UN UNIQUE (ReportOutcomeName);
ALTER TABLE ORG06_ReportOutcome ADD CONSTRAINT ORG06_ReportOutcome_IsEmployerResponse_CK CHECK (IsEmployerResponse IN (0, 1));
ALTER TABLE ORG06_RecruitmentStage ADD CONSTRAINT ORG06_RecruitmentStage_PK PRIMARY KEY (RecruitmentStageKey);
ALTER TABLE ORG06_RecruitmentStage ADD CONSTRAINT ORG06_RecruitmentStage_RecruitmentStageName_UN UNIQUE (RecruitmentStageName);
ALTER TABLE ORG06_ReportChannel ADD CONSTRAINT ORG06_ReportChannel_PK PRIMARY KEY (ReportChannelKey);
ALTER TABLE ORG06_ReportChannel ADD CONSTRAINT ORG06_ReportChannel_ReportChannelName_UN UNIQUE (ReportChannelName);

ALTER TABLE ORG06_UserSession ADD CONSTRAINT ORG06_UserSession_AppUser_FK FOREIGN KEY (AppUserKey) REFERENCES ORG06_AppUser (AppUserKey);
ALTER TABLE ORG06_Consent ADD CONSTRAINT ORG06_Consent_AppUser_FK FOREIGN KEY (AppUserKey) REFERENCES ORG06_AppUser (AppUserKey);
ALTER TABLE ORG06_Consent ADD CONSTRAINT ORG06_Consent_ConsentTextVersion_FK FOREIGN KEY (ConsentTextVersionKey) REFERENCES ORG06_ConsentTextVersion (ConsentTextVersionKey);
ALTER TABLE ORG06_ConsentTextVersion ADD CONSTRAINT ORG06_ConsentTextVersion_ConsentType_FK FOREIGN KEY (ConsentTypeKey) REFERENCES ORG06_ConsentType (ConsentTypeKey);
ALTER TABLE ORG06_Application ADD CONSTRAINT ORG06_Application_AppUser_FK FOREIGN KEY (AppUserKey) REFERENCES ORG06_AppUser (AppUserKey);
ALTER TABLE ORG06_Application ADD CONSTRAINT ORG06_Application_ApplicationSource_FK FOREIGN KEY (ApplicationSourceKey) REFERENCES ORG06_ApplicationSource (ApplicationSourceKey);
ALTER TABLE ORG06_ApplicationStatusChange ADD CONSTRAINT ORG06_ApplicationStatusChange_Application_FK FOREIGN KEY (ApplicationKey) REFERENCES ORG06_Application (ApplicationKey);
ALTER TABLE ORG06_ApplicationStatusChange ADD CONSTRAINT ORG06_ApplicationStatusChange_ApplicationStatus_FK FOREIGN KEY (ApplicationStatusKey) REFERENCES ORG06_ApplicationStatus (ApplicationStatusKey);
ALTER TABLE ORG06_Reminder ADD CONSTRAINT ORG06_Reminder_Application_FK FOREIGN KEY (ApplicationKey) REFERENCES ORG06_Application (ApplicationKey);
ALTER TABLE ORG06_Reminder ADD CONSTRAINT ORG06_Reminder_ReminderChannel_FK FOREIGN KEY (ReminderChannelKey) REFERENCES ORG06_ReminderChannel (ReminderChannelKey);
ALTER TABLE ORG06_Reminder ADD CONSTRAINT ORG06_Reminder_ReminderStatus_FK FOREIGN KEY (ReminderStatusKey) REFERENCES ORG06_ReminderStatus (ReminderStatusKey);
ALTER TABLE ORG06_RecruitmentReport ADD CONSTRAINT ORG06_RecruitmentReport_Application_FK FOREIGN KEY (ApplicationKey) REFERENCES ORG06_Application (ApplicationKey);
ALTER TABLE ORG06_RecruitmentReport ADD CONSTRAINT ORG06_RecruitmentReport_ReportOutcome_FK FOREIGN KEY (ReportOutcomeKey) REFERENCES ORG06_ReportOutcome (ReportOutcomeKey);
ALTER TABLE ORG06_RecruitmentReport ADD CONSTRAINT ORG06_RecruitmentReport_RecruitmentStage_FK FOREIGN KEY (RecruitmentStageKey) REFERENCES ORG06_RecruitmentStage (RecruitmentStageKey);
ALTER TABLE ORG06_RecruitmentReport ADD CONSTRAINT ORG06_RecruitmentReport_ReportChannel_FK FOREIGN KEY (ReportChannelKey) REFERENCES ORG06_ReportChannel (ReportChannelKey);
ALTER TABLE ORG06_RecruitmentReport ADD CONSTRAINT ORG06_RecruitmentReport_Reminder_FK FOREIGN KEY (ReminderKey) REFERENCES ORG06_Reminder (ReminderKey);

-- Unikalne tylko w części wierszy, np. jeden aktualny wiersz (unikalny indeks funkcyjny).
CREATE UNIQUE INDEX ORG06_ConsentTextVersion_UX ON ORG06_ConsentTextVersion (CASE WHEN IsCurrent = 1 THEN ConsentTypeKey END);
CREATE UNIQUE INDEX ORG06_ApplicationStatusChange_UX ON ORG06_ApplicationStatusChange (CASE WHEN IsCurrent = 1 THEN ApplicationKey END);

-- Przykładowe wiersze: w słownikach to warianty, o które pytaliśmy („jakie mogą być warianty?”).
INSERT INTO ORG06_ConsentType (ConsentTypeKey, ConsentTypeName) VALUES (1, 'Przypomnienia o wyniku rekrutacji (e-mail)');
INSERT INTO ORG06_ConsentType (ConsentTypeKey, ConsentTypeName) VALUES (2, 'Zbieranie cech urządzenia');
INSERT INTO ORG06_ConsentType (ConsentTypeKey, ConsentTypeName) VALUES (3, 'Regulamin nakładki');
INSERT INTO ORG06_ApplicationSource (ApplicationSourceKey, ApplicationSourceName) VALUES (1, 'Zaznaczona przez użytkownika w nakładce');
INSERT INTO ORG06_ApplicationSource (ApplicationSourceKey, ApplicationSourceName) VALUES (2, 'Potwierdzona przez platformę');
INSERT INTO ORG06_ApplicationSource (ApplicationSourceKey, ApplicationSourceName) VALUES (3, 'Dopisana ręcznie przez użytkownika');
INSERT INTO ORG06_ApplicationStatus (ApplicationStatusKey, ApplicationStatusName) VALUES (1, 'Wysłana');
INSERT INTO ORG06_ApplicationStatus (ApplicationStatusKey, ApplicationStatusName) VALUES (2, 'Wyświetlona przez firmę');
INSERT INTO ORG06_ApplicationStatus (ApplicationStatusKey, ApplicationStatusName) VALUES (3, 'Odrzucona automatycznie');
INSERT INTO ORG06_ApplicationStatus (ApplicationStatusKey, ApplicationStatusName) VALUES (4, 'Zaproszenie na rozmowę');
INSERT INTO ORG06_ApplicationStatus (ApplicationStatusKey, ApplicationStatusName) VALUES (5, 'Oferta pracy');
INSERT INTO ORG06_ApplicationStatus (ApplicationStatusKey, ApplicationStatusName) VALUES (6, 'Zatrudnienie');
INSERT INTO ORG06_ApplicationStatus (ApplicationStatusKey, ApplicationStatusName) VALUES (7, 'Wycofana przez kandydata');
INSERT INTO ORG06_ReminderChannel (ReminderChannelKey, ReminderChannelName) VALUES (1, 'E-mail');
INSERT INTO ORG06_ReminderChannel (ReminderChannelKey, ReminderChannelName) VALUES (2, 'Powiadomienie w nakładce');
INSERT INTO ORG06_ReminderStatus (ReminderStatusKey, ReminderStatusName) VALUES (1, 'Zaplanowane');
INSERT INTO ORG06_ReminderStatus (ReminderStatusKey, ReminderStatusName) VALUES (2, 'Wysłane');
INSERT INTO ORG06_ReminderStatus (ReminderStatusKey, ReminderStatusName) VALUES (3, 'Otwarte');
INSERT INTO ORG06_ReminderStatus (ReminderStatusKey, ReminderStatusName) VALUES (4, 'Użytkownik odpowiedział');
INSERT INTO ORG06_ReminderStatus (ReminderStatusKey, ReminderStatusName) VALUES (5, 'Bez odpowiedzi');
INSERT INTO ORG06_ReportOutcome (ReportOutcomeKey, ReportOutcomeName, IsEmployerResponse) VALUES (1, 'Brak odpowiedzi (cisza)', 0);
INSERT INTO ORG06_ReportOutcome (ReportOutcomeKey, ReportOutcomeName, IsEmployerResponse) VALUES (2, 'Automatyczna odmowa', 1);
INSERT INTO ORG06_ReportOutcome (ReportOutcomeKey, ReportOutcomeName, IsEmployerResponse) VALUES (3, 'Odmowa po rozmowie', 1);
INSERT INTO ORG06_ReportOutcome (ReportOutcomeKey, ReportOutcomeName, IsEmployerResponse) VALUES (4, 'Oferta wycofana', 1);
INSERT INTO ORG06_ReportOutcome (ReportOutcomeKey, ReportOutcomeName, IsEmployerResponse) VALUES (5, 'Zatrudnienie', 1);
INSERT INTO ORG06_ReportOutcome (ReportOutcomeKey, ReportOutcomeName, IsEmployerResponse) VALUES (6, 'Ogłoszenie było nieaktualne', 0);
INSERT INTO ORG06_RecruitmentStage (RecruitmentStageKey, RecruitmentStageName, StageRank) VALUES (1, 'Po wysłaniu CV', 1);
INSERT INTO ORG06_RecruitmentStage (RecruitmentStageKey, RecruitmentStageName, StageRank) VALUES (2, 'Po zadaniu lub teście', 2);
INSERT INTO ORG06_RecruitmentStage (RecruitmentStageKey, RecruitmentStageName, StageRank) VALUES (3, 'Po pierwszej rozmowie', 3);
INSERT INTO ORG06_RecruitmentStage (RecruitmentStageKey, RecruitmentStageName, StageRank) VALUES (4, 'Po kolejnej rozmowie', 4);
INSERT INTO ORG06_RecruitmentStage (RecruitmentStageKey, RecruitmentStageName, StageRank) VALUES (5, 'Po otrzymaniu oferty', 5);
INSERT INTO ORG06_ReportChannel (ReportChannelKey, ReportChannelName) VALUES (1, 'Formularz w nakładce');
INSERT INTO ORG06_ReportChannel (ReportChannelKey, ReportChannelName) VALUES (2, 'Odpowiedź na przypomnienie');
COMMIT;
