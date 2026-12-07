-- Organizm 6: Kandydat, aplikacje i zgłoszenia wyniku
-- Kandydat znany tylko z pseudonimu, jego aplikacje i zgody, przypomnienia i zgłoszenia wyniku rekrutacji.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.

CREATE TABLE ORG06_CandidatePseudonym (
    CandidatePseudonymKey  NUMBER(9)     NOT NULL,
    SourcePlatformKey      NUMBER(4)     NOT NULL,
    PseudonymValue         VARCHAR2(64)  NOT NULL,
    FirstSeenAt            TIMESTAMP     NOT NULL
);

CREATE TABLE ORG06_Application (
    ApplicationKey         NUMBER(10)  NOT NULL,
    CandidatePseudonymKey  NUMBER(9)   NOT NULL,
    JobPostingKey          NUMBER(9)   NOT NULL,
    AppliedAt              TIMESTAMP   NOT NULL,
    DataDeliveryKey        NUMBER(10)
);

CREATE TABLE ORG06_Consent (
    ConsentKey             NUMBER(9)  NOT NULL,
    CandidatePseudonymKey  NUMBER(9)  NOT NULL,
    ConsentTextVersionKey  NUMBER(3)  NOT NULL,
    IsGranted              NUMBER(1)  NOT NULL,
    DecidedAt              TIMESTAMP  NOT NULL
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
    ConsentTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG06_ReportOutcome (
    ReportOutcomeKey   NUMBER(2)     NOT NULL,
    ReportOutcomeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG06_RecruitmentReport (
    RecruitmentReportKey   NUMBER(9)   NOT NULL,
    CandidatePseudonymKey  NUMBER(9)   NOT NULL,
    JobPostingKey          NUMBER(9)   NOT NULL,
    ReportOutcomeKey       NUMBER(2)   NOT NULL,
    RecruitmentStageKey    NUMBER(2)   NOT NULL,
    ReportChannelKey       NUMBER(1)   NOT NULL,
    ReminderKey            NUMBER(10),
    ReportedAt             TIMESTAMP   NOT NULL
);

CREATE TABLE ORG06_Reminder (
    ReminderKey        NUMBER(10)  NOT NULL,
    ApplicationKey     NUMBER(10)  NOT NULL,
    ReminderStatusKey  NUMBER(2)   NOT NULL,
    ReminderNumber     NUMBER(1)   NOT NULL,
    SentAt             TIMESTAMP   NOT NULL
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

CREATE TABLE ORG06_ReminderStatus (
    ReminderStatusKey   NUMBER(2)     NOT NULL,
    ReminderStatusName  VARCHAR2(40)  NOT NULL
);

COMMENT ON TABLE ORG06_CandidatePseudonym IS 'Kandydat znany tylko z pseudonimu nadanego przez platformę.';
COMMENT ON COLUMN ORG06_CandidatePseudonym.CandidatePseudonymKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_CandidatePseudonym.SourcePlatformKey IS 'Platforma, która nadała pseudonim';
COMMENT ON COLUMN ORG06_CandidatePseudonym.PseudonymValue IS 'Ciąg znaków od platformy';
COMMENT ON COLUMN ORG06_CandidatePseudonym.FirstSeenAt IS 'Kiedy pierwszy raz się pojawił';

COMMENT ON TABLE ORG06_Application IS 'Aplikacja kandydata na ogłoszenie, potwierdzona przez platformę.';
COMMENT ON COLUMN ORG06_Application.ApplicationKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_Application.CandidatePseudonymKey IS 'Kandydat';
COMMENT ON COLUMN ORG06_Application.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG06_Application.AppliedAt IS 'Kiedy aplikował';
COMMENT ON COLUMN ORG06_Application.DataDeliveryKey IS 'W której dostawie przyszła informacja';

COMMENT ON TABLE ORG06_Consent IS 'Decyzja kandydata o zgodzie – udzielenie albo wycofanie to nowy wiersz.';
COMMENT ON COLUMN ORG06_Consent.ConsentKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_Consent.CandidatePseudonymKey IS 'Kandydat';
COMMENT ON COLUMN ORG06_Consent.ConsentTextVersionKey IS 'Treść zgody, którą widział';
COMMENT ON COLUMN ORG06_Consent.IsGranted IS '1 = zgoda udzielona, 0 = wycofana';
COMMENT ON COLUMN ORG06_Consent.DecidedAt IS 'Kiedy';

COMMENT ON TABLE ORG06_ApplicationStatusChange IS 'Zmiana stanu aplikacji – historia; aktualny stan jest jeden.';
COMMENT ON COLUMN ORG06_ApplicationStatusChange.ApplicationStatusChangeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_ApplicationStatusChange.ApplicationKey IS 'Aplikacja';
COMMENT ON COLUMN ORG06_ApplicationStatusChange.ApplicationStatusKey IS 'Nowy stan';
COMMENT ON COLUMN ORG06_ApplicationStatusChange.ChangedAt IS 'Kiedy';
COMMENT ON COLUMN ORG06_ApplicationStatusChange.IsCurrent IS '1 = stan aktualny';

COMMENT ON TABLE ORG06_ApplicationStatus IS 'Stan aplikacji.';
COMMENT ON COLUMN ORG06_ApplicationStatus.ApplicationStatusKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_ApplicationStatus.ApplicationStatusName IS 'Nazwa stanu';

COMMENT ON TABLE ORG06_ConsentTextVersion IS 'Wersja treści zgody, którą kandydat zobaczył; aktualna jest jedna na rodzaj zgody.';
COMMENT ON COLUMN ORG06_ConsentTextVersion.ConsentTextVersionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_ConsentTextVersion.ConsentTypeKey IS 'Na co jest zgoda';
COMMENT ON COLUMN ORG06_ConsentTextVersion.VersionLabel IS 'Oznaczenie wersji, np. 1.2';
COMMENT ON COLUMN ORG06_ConsentTextVersion.ConsentText IS 'Pełna treść zgody';
COMMENT ON COLUMN ORG06_ConsentTextVersion.ValidFrom IS 'Od kiedy pokazywana';
COMMENT ON COLUMN ORG06_ConsentTextVersion.ValidTo IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG06_ConsentTextVersion.IsCurrent IS '1 = wersja pokazywana teraz';

COMMENT ON TABLE ORG06_ConsentType IS 'Na co kandydat się zgadza.';
COMMENT ON COLUMN ORG06_ConsentType.ConsentTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_ConsentType.ConsentTypeName IS 'Nazwa zgody';

COMMENT ON TABLE ORG06_ReportOutcome IS 'Wynik rekrutacji według kandydata.';
COMMENT ON COLUMN ORG06_ReportOutcome.ReportOutcomeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_ReportOutcome.ReportOutcomeName IS 'Nazwa wyniku';

COMMENT ON TABLE ORG06_RecruitmentReport IS 'Zgłoszenie wyniku rekrutacji – tylko dopisujemy, nie poprawiamy.';
COMMENT ON COLUMN ORG06_RecruitmentReport.RecruitmentReportKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_RecruitmentReport.CandidatePseudonymKey IS 'Kto zgłasza';
COMMENT ON COLUMN ORG06_RecruitmentReport.JobPostingKey IS 'Którego ogłoszenia dotyczy';
COMMENT ON COLUMN ORG06_RecruitmentReport.ReportOutcomeKey IS 'Wynik';
COMMENT ON COLUMN ORG06_RecruitmentReport.RecruitmentStageKey IS 'Na którym etapie się skończyło';
COMMENT ON COLUMN ORG06_RecruitmentReport.ReportChannelKey IS 'Jak zgłoszono';
COMMENT ON COLUMN ORG06_RecruitmentReport.ReminderKey IS 'Przypomnienie, po którym przyszło zgłoszenie';
COMMENT ON COLUMN ORG06_RecruitmentReport.ReportedAt IS 'Kiedy zgłoszono';

COMMENT ON TABLE ORG06_Reminder IS 'Przypomnienie wysłane kandydatowi przez platformę na naszą prośbę.';
COMMENT ON COLUMN ORG06_Reminder.ReminderKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_Reminder.ApplicationKey IS 'Aplikacja, o którą pytamy';
COMMENT ON COLUMN ORG06_Reminder.ReminderStatusKey IS 'Co się stało z przypomnieniem';
COMMENT ON COLUMN ORG06_Reminder.ReminderNumber IS 'Które to przypomnienie (1, 2…)';
COMMENT ON COLUMN ORG06_Reminder.SentAt IS 'Kiedy zlecono';

COMMENT ON TABLE ORG06_RecruitmentStage IS 'Etap rekrutacji.';
COMMENT ON COLUMN ORG06_RecruitmentStage.RecruitmentStageKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_RecruitmentStage.RecruitmentStageName IS 'Nazwa etapu';
COMMENT ON COLUMN ORG06_RecruitmentStage.StageRank IS 'Kolejność etapów';

COMMENT ON TABLE ORG06_ReportChannel IS 'Jak przyszło zgłoszenie.';
COMMENT ON COLUMN ORG06_ReportChannel.ReportChannelKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_ReportChannel.ReportChannelName IS 'Nazwa kanału';

COMMENT ON TABLE ORG06_ReminderStatus IS 'Los przypomnienia.';
COMMENT ON COLUMN ORG06_ReminderStatus.ReminderStatusKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG06_ReminderStatus.ReminderStatusName IS 'Nazwa stanu przypomnienia';

ALTER TABLE ORG06_CandidatePseudonym ADD CONSTRAINT ORG06_CandidatePseudonym_PK PRIMARY KEY (CandidatePseudonymKey);
ALTER TABLE ORG06_CandidatePseudonym ADD CONSTRAINT ORG06_CandidatePseudonym_UN UNIQUE (SourcePlatformKey, PseudonymValue);
ALTER TABLE ORG06_Application ADD CONSTRAINT ORG06_Application_PK PRIMARY KEY (ApplicationKey);
ALTER TABLE ORG06_Application ADD CONSTRAINT ORG06_Application_UN UNIQUE (CandidatePseudonymKey, JobPostingKey);
ALTER TABLE ORG06_Consent ADD CONSTRAINT ORG06_Consent_PK PRIMARY KEY (ConsentKey);
ALTER TABLE ORG06_Consent ADD CONSTRAINT ORG06_Consent_IsGranted_CK CHECK (IsGranted IN (0, 1));
ALTER TABLE ORG06_ApplicationStatusChange ADD CONSTRAINT ORG06_ApplicationStatusChange_PK PRIMARY KEY (ApplicationStatusChangeKey);
ALTER TABLE ORG06_ApplicationStatusChange ADD CONSTRAINT ORG06_ApplicationStatusChange_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG06_ApplicationStatus ADD CONSTRAINT ORG06_ApplicationStatus_PK PRIMARY KEY (ApplicationStatusKey);
ALTER TABLE ORG06_ApplicationStatus ADD CONSTRAINT ORG06_ApplicationStatus_ApplicationStatusName_UN UNIQUE (ApplicationStatusName);
ALTER TABLE ORG06_ConsentTextVersion ADD CONSTRAINT ORG06_ConsentTextVersion_PK PRIMARY KEY (ConsentTextVersionKey);
ALTER TABLE ORG06_ConsentTextVersion ADD CONSTRAINT ORG06_ConsentTextVersion_UN UNIQUE (ConsentTypeKey, VersionLabel);
ALTER TABLE ORG06_ConsentTextVersion ADD CONSTRAINT ORG06_ConsentTextVersion_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG06_ConsentTextVersion ADD CONSTRAINT ORG06_ConsentTextVersion_CK1 CHECK (ValidTo IS NULL OR ValidTo >= ValidFrom);
ALTER TABLE ORG06_ConsentTextVersion ADD CONSTRAINT ORG06_ConsentTextVersion_CK2 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG06_ConsentType ADD CONSTRAINT ORG06_ConsentType_PK PRIMARY KEY (ConsentTypeKey);
ALTER TABLE ORG06_ConsentType ADD CONSTRAINT ORG06_ConsentType_ConsentTypeName_UN UNIQUE (ConsentTypeName);
ALTER TABLE ORG06_ReportOutcome ADD CONSTRAINT ORG06_ReportOutcome_PK PRIMARY KEY (ReportOutcomeKey);
ALTER TABLE ORG06_ReportOutcome ADD CONSTRAINT ORG06_ReportOutcome_ReportOutcomeName_UN UNIQUE (ReportOutcomeName);
ALTER TABLE ORG06_RecruitmentReport ADD CONSTRAINT ORG06_RecruitmentReport_PK PRIMARY KEY (RecruitmentReportKey);
ALTER TABLE ORG06_Reminder ADD CONSTRAINT ORG06_Reminder_PK PRIMARY KEY (ReminderKey);
ALTER TABLE ORG06_Reminder ADD CONSTRAINT ORG06_Reminder_UN UNIQUE (ApplicationKey, ReminderNumber);
ALTER TABLE ORG06_Reminder ADD CONSTRAINT ORG06_Reminder_CK1 CHECK (ReminderNumber >= 1);
ALTER TABLE ORG06_RecruitmentStage ADD CONSTRAINT ORG06_RecruitmentStage_PK PRIMARY KEY (RecruitmentStageKey);
ALTER TABLE ORG06_RecruitmentStage ADD CONSTRAINT ORG06_RecruitmentStage_RecruitmentStageName_UN UNIQUE (RecruitmentStageName);
ALTER TABLE ORG06_ReportChannel ADD CONSTRAINT ORG06_ReportChannel_PK PRIMARY KEY (ReportChannelKey);
ALTER TABLE ORG06_ReportChannel ADD CONSTRAINT ORG06_ReportChannel_ReportChannelName_UN UNIQUE (ReportChannelName);
ALTER TABLE ORG06_ReminderStatus ADD CONSTRAINT ORG06_ReminderStatus_PK PRIMARY KEY (ReminderStatusKey);
ALTER TABLE ORG06_ReminderStatus ADD CONSTRAINT ORG06_ReminderStatus_ReminderStatusName_UN UNIQUE (ReminderStatusName);

ALTER TABLE ORG06_Application ADD CONSTRAINT ORG06_Application_CandidatePseudonym_FK FOREIGN KEY (CandidatePseudonymKey) REFERENCES ORG06_CandidatePseudonym (CandidatePseudonymKey);
ALTER TABLE ORG06_Consent ADD CONSTRAINT ORG06_Consent_CandidatePseudonym_FK FOREIGN KEY (CandidatePseudonymKey) REFERENCES ORG06_CandidatePseudonym (CandidatePseudonymKey);
ALTER TABLE ORG06_Consent ADD CONSTRAINT ORG06_Consent_ConsentTextVersion_FK FOREIGN KEY (ConsentTextVersionKey) REFERENCES ORG06_ConsentTextVersion (ConsentTextVersionKey);
ALTER TABLE ORG06_ApplicationStatusChange ADD CONSTRAINT ORG06_ApplicationStatusChange_Application_FK FOREIGN KEY (ApplicationKey) REFERENCES ORG06_Application (ApplicationKey);
ALTER TABLE ORG06_ApplicationStatusChange ADD CONSTRAINT ORG06_ApplicationStatusChange_ApplicationStatus_FK FOREIGN KEY (ApplicationStatusKey) REFERENCES ORG06_ApplicationStatus (ApplicationStatusKey);
ALTER TABLE ORG06_ConsentTextVersion ADD CONSTRAINT ORG06_ConsentTextVersion_ConsentType_FK FOREIGN KEY (ConsentTypeKey) REFERENCES ORG06_ConsentType (ConsentTypeKey);
ALTER TABLE ORG06_RecruitmentReport ADD CONSTRAINT ORG06_RecruitmentReport_CandidatePseudonym_FK FOREIGN KEY (CandidatePseudonymKey) REFERENCES ORG06_CandidatePseudonym (CandidatePseudonymKey);
ALTER TABLE ORG06_RecruitmentReport ADD CONSTRAINT ORG06_RecruitmentReport_ReportOutcome_FK FOREIGN KEY (ReportOutcomeKey) REFERENCES ORG06_ReportOutcome (ReportOutcomeKey);
ALTER TABLE ORG06_RecruitmentReport ADD CONSTRAINT ORG06_RecruitmentReport_RecruitmentStage_FK FOREIGN KEY (RecruitmentStageKey) REFERENCES ORG06_RecruitmentStage (RecruitmentStageKey);
ALTER TABLE ORG06_RecruitmentReport ADD CONSTRAINT ORG06_RecruitmentReport_ReportChannel_FK FOREIGN KEY (ReportChannelKey) REFERENCES ORG06_ReportChannel (ReportChannelKey);
ALTER TABLE ORG06_RecruitmentReport ADD CONSTRAINT ORG06_RecruitmentReport_Reminder_FK FOREIGN KEY (ReminderKey) REFERENCES ORG06_Reminder (ReminderKey);
ALTER TABLE ORG06_Reminder ADD CONSTRAINT ORG06_Reminder_Application_FK FOREIGN KEY (ApplicationKey) REFERENCES ORG06_Application (ApplicationKey);
ALTER TABLE ORG06_Reminder ADD CONSTRAINT ORG06_Reminder_ReminderStatus_FK FOREIGN KEY (ReminderStatusKey) REFERENCES ORG06_ReminderStatus (ReminderStatusKey);

-- Unikalne tylko w części wierszy, np. jeden aktualny wiersz (unikalny indeks funkcyjny).
CREATE UNIQUE INDEX ORG06_ApplicationStatusChange_UX ON ORG06_ApplicationStatusChange (CASE WHEN IsCurrent = 1 THEN ApplicationKey END);
CREATE UNIQUE INDEX ORG06_ConsentTextVersion_UX ON ORG06_ConsentTextVersion (CASE WHEN IsCurrent = 1 THEN ConsentTypeKey END);

-- Przykładowe wiersze: w słownikach to warianty, o które pytaliśmy („jakie mogą być warianty?”).
INSERT INTO ORG06_ConsentType (ConsentTypeKey, ConsentTypeName) VALUES (1, 'Przypomnienia o wyniku rekrutacji');
INSERT INTO ORG06_ConsentType (ConsentTypeKey, ConsentTypeName) VALUES (2, 'Zbieranie cech urządzenia');
INSERT INTO ORG06_ApplicationStatus (ApplicationStatusKey, ApplicationStatusName) VALUES (1, 'Wysłana');
INSERT INTO ORG06_ApplicationStatus (ApplicationStatusKey, ApplicationStatusName) VALUES (2, 'Wyświetlona przez firmę');
INSERT INTO ORG06_ApplicationStatus (ApplicationStatusKey, ApplicationStatusName) VALUES (3, 'Odrzucona automatycznie');
INSERT INTO ORG06_ApplicationStatus (ApplicationStatusKey, ApplicationStatusName) VALUES (4, 'Zaproszenie na rozmowę');
INSERT INTO ORG06_ApplicationStatus (ApplicationStatusKey, ApplicationStatusName) VALUES (5, 'Oferta pracy');
INSERT INTO ORG06_ApplicationStatus (ApplicationStatusKey, ApplicationStatusName) VALUES (6, 'Zatrudnienie');
INSERT INTO ORG06_ApplicationStatus (ApplicationStatusKey, ApplicationStatusName) VALUES (7, 'Wycofana przez kandydata');
INSERT INTO ORG06_ReportOutcome (ReportOutcomeKey, ReportOutcomeName) VALUES (1, 'Brak odpowiedzi (cisza)');
INSERT INTO ORG06_ReportOutcome (ReportOutcomeKey, ReportOutcomeName) VALUES (2, 'Automatyczna odmowa');
INSERT INTO ORG06_ReportOutcome (ReportOutcomeKey, ReportOutcomeName) VALUES (3, 'Odmowa po rozmowie');
INSERT INTO ORG06_ReportOutcome (ReportOutcomeKey, ReportOutcomeName) VALUES (4, 'Oferta wycofana');
INSERT INTO ORG06_ReportOutcome (ReportOutcomeKey, ReportOutcomeName) VALUES (5, 'Zatrudnienie');
INSERT INTO ORG06_ReportOutcome (ReportOutcomeKey, ReportOutcomeName) VALUES (6, 'Ogłoszenie było nieaktualne');
INSERT INTO ORG06_RecruitmentStage (RecruitmentStageKey, RecruitmentStageName, StageRank) VALUES (1, 'Po wysłaniu CV', 1);
INSERT INTO ORG06_RecruitmentStage (RecruitmentStageKey, RecruitmentStageName, StageRank) VALUES (2, 'Po zadaniu lub teście', 2);
INSERT INTO ORG06_RecruitmentStage (RecruitmentStageKey, RecruitmentStageName, StageRank) VALUES (3, 'Po pierwszej rozmowie', 3);
INSERT INTO ORG06_RecruitmentStage (RecruitmentStageKey, RecruitmentStageName, StageRank) VALUES (4, 'Po kolejnej rozmowie', 4);
INSERT INTO ORG06_RecruitmentStage (RecruitmentStageKey, RecruitmentStageName, StageRank) VALUES (5, 'Po otrzymaniu oferty', 5);
INSERT INTO ORG06_ReportChannel (ReportChannelKey, ReportChannelName) VALUES (1, 'Formularz w widżecie');
INSERT INTO ORG06_ReportChannel (ReportChannelKey, ReportChannelName) VALUES (2, 'Odpowiedź na przypomnienie');
INSERT INTO ORG06_ReminderStatus (ReminderStatusKey, ReminderStatusName) VALUES (1, 'Zlecone platformie');
INSERT INTO ORG06_ReminderStatus (ReminderStatusKey, ReminderStatusName) VALUES (2, 'Dostarczone');
INSERT INTO ORG06_ReminderStatus (ReminderStatusKey, ReminderStatusName) VALUES (3, 'Bez odpowiedzi');
INSERT INTO ORG06_ReminderStatus (ReminderStatusKey, ReminderStatusName) VALUES (4, 'Kandydat odpowiedział');
COMMIT;
