-- Organizm 23: Programy, parametry i kolejka zleceń
-- Zaplecze: nasze programy, ich ustawienia z historią, harmonogram, każde uruchomienie, zlecenia i alarmy.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Wersja do Oracle SQL Developer Data Modeler (File → Import → DDL File): bez przykładowych wierszy
-- i bez indeksów warunkowych (nie są potrzebne do diagramu).
-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.

CREATE TABLE ORG23_SystemProgram (
    SystemProgramKey   NUMBER(2)     NOT NULL,
    SystemProgramName  VARCHAR2(60)  NOT NULL,
    ProgramFile        VARCHAR2(60)  NOT NULL,
    DatabaseAccount    VARCHAR2(30)  NOT NULL,
    LayerNumber        NUMBER(1)     NOT NULL,
    IsActive           NUMBER(1)     NOT NULL
);

CREATE TABLE ORG23_SystemParameter (
    SystemParameterKey    NUMBER(3)      NOT NULL,
    SystemParameterName   VARCHAR2(80)   NOT NULL,
    ParameterDescription  VARCHAR2(300)  NOT NULL,
    MeasureUnitKey        NUMBER(2)      NOT NULL,
    SystemProgramKey      NUMBER(2)
);

CREATE TABLE ORG23_ParameterValue (
    ParameterValueKey   NUMBER(5)     NOT NULL,
    SystemParameterKey  NUMBER(3)     NOT NULL,
    NumericValue        NUMBER(12,4)  NOT NULL,
    ValidFrom           TIMESTAMP     NOT NULL,
    ValidTo             TIMESTAMP,
    IsCurrent           NUMBER(1)     NOT NULL,
    SystemUserKey       NUMBER(7)
);

CREATE TABLE ORG23_JobSchedule (
    JobScheduleKey    NUMBER(3)      NOT NULL,
    SystemProgramKey  NUMBER(2)      NOT NULL,
    CronExpression    VARCHAR2(50)   NOT NULL,
    ScheduleNote      VARCHAR2(200),
    IsActive          NUMBER(1)      NOT NULL
);

CREATE TABLE ORG23_JobRunStatus (
    JobRunStatusKey   NUMBER(1)     NOT NULL,
    JobRunStatusName  VARCHAR2(30)  NOT NULL
);

CREATE TABLE ORG23_JobRun (
    JobRunKey         NUMBER(9)  NOT NULL,
    SystemProgramKey  NUMBER(2)  NOT NULL,
    JobScheduleKey    NUMBER(3),
    JobRunStatusKey   NUMBER(1)  NOT NULL,
    StartedAt         TIMESTAMP  NOT NULL,
    FinishedAt        TIMESTAMP,
    ProcessedCount    NUMBER(9),
    ErrorCount        NUMBER(7)
);

CREATE TABLE ORG23_TaskType (
    TaskTypeKey   NUMBER(2)     NOT NULL,
    TaskTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG23_TaskStatus (
    TaskStatusKey   NUMBER(1)     NOT NULL,
    TaskStatusName  VARCHAR2(20)  NOT NULL
);

CREATE TABLE ORG23_TaskQueueItem (
    TaskQueueItemKey     NUMBER(11)  NOT NULL,
    TaskTypeKey          NUMBER(2)   NOT NULL,
    CreatedByProgramKey  NUMBER(2)   NOT NULL,
    AssignedProgramKey   NUMBER(2)   NOT NULL,
    TaskStatusKey        NUMBER(1)   NOT NULL,
    ReferenceKey         NUMBER(12)  NOT NULL,
    CreatedAt            TIMESTAMP   NOT NULL,
    TakenAt              TIMESTAMP,
    FinishedAt           TIMESTAMP,
    AttemptCount         NUMBER(2)   NOT NULL,
    JobRunKey            NUMBER(9)
);

CREATE TABLE ORG23_SystemAlertType (
    SystemAlertTypeKey   NUMBER(2)     NOT NULL,
    SystemAlertTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG23_SystemAlert (
    SystemAlertKey      NUMBER(7)      NOT NULL,
    SystemAlertTypeKey  NUMBER(2)      NOT NULL,
    SystemProgramKey    NUMBER(2),
    JobRunKey           NUMBER(9),
    RaisedAt            TIMESTAMP      NOT NULL,
    ResolvedAt          TIMESTAMP,
    SystemUserKey       NUMBER(7),
    AlertNote           VARCHAR2(300)
);

COMMENT ON TABLE ORG23_SystemProgram IS 'Program systemu – „pracownik” z mapy warstw, z własnym kontem w bazie.';
COMMENT ON COLUMN ORG23_SystemProgram.SystemProgramKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG23_SystemProgram.SystemProgramName IS 'Nazwa, np. Importer ogłoszeń';
COMMENT ON COLUMN ORG23_SystemProgram.ProgramFile IS 'Plik albo usługa, np. import_job_posting.py';
COMMENT ON COLUMN ORG23_SystemProgram.DatabaseAccount IS 'Konto programu w bazie – osobny użytkownik z własnymi uprawnieniami';
COMMENT ON COLUMN ORG23_SystemProgram.LayerNumber IS 'Warstwa na mapie (1–6)';
COMMENT ON COLUMN ORG23_SystemProgram.IsActive IS '1 = program działa';

COMMENT ON TABLE ORG23_SystemParameter IS 'Ustawienie systemu: próg, termin albo limit. Wartość ma osobną tabelę z historią.';
COMMENT ON COLUMN ORG23_SystemParameter.SystemParameterKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG23_SystemParameter.SystemParameterName IS 'Nazwa ustawienia';
COMMENT ON COLUMN ORG23_SystemParameter.ParameterDescription IS 'Do czego służy';
COMMENT ON COLUMN ORG23_SystemParameter.MeasureUnitKey IS 'Jednostka (słownik z organizmu 17)';
COMMENT ON COLUMN ORG23_SystemParameter.SystemProgramKey IS 'Program, który go używa (puste = kilka programów)';

COMMENT ON TABLE ORG23_ParameterValue IS 'Wartość ustawienia – każda zmiana to nowy wiersz z autorem, aktualna jest jedna.';
COMMENT ON COLUMN ORG23_ParameterValue.ParameterValueKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG23_ParameterValue.SystemParameterKey IS 'Ustawienie';
COMMENT ON COLUMN ORG23_ParameterValue.NumericValue IS 'Wartość';
COMMENT ON COLUMN ORG23_ParameterValue.ValidFrom IS 'Od kiedy obowiązuje';
COMMENT ON COLUMN ORG23_ParameterValue.ValidTo IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG23_ParameterValue.IsCurrent IS '1 = wartość aktualna';
COMMENT ON COLUMN ORG23_ParameterValue.SystemUserKey IS 'Kto ustawił (puste = wartość startowa)';

COMMENT ON TABLE ORG23_JobSchedule IS 'Harmonogram programu: kiedy uruchamiać.';
COMMENT ON COLUMN ORG23_JobSchedule.JobScheduleKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG23_JobSchedule.SystemProgramKey IS 'Program';
COMMENT ON COLUMN ORG23_JobSchedule.CronExpression IS 'Kiedy – zapis cron, np. 0 10 * * * = codziennie o 10:00';
COMMENT ON COLUMN ORG23_JobSchedule.ScheduleNote IS 'Opis po polsku';
COMMENT ON COLUMN ORG23_JobSchedule.IsActive IS '1 = harmonogram działa';

COMMENT ON TABLE ORG23_JobRunStatus IS 'Wynik uruchomienia programu.';
COMMENT ON COLUMN ORG23_JobRunStatus.JobRunStatusKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG23_JobRunStatus.JobRunStatusName IS 'Nazwa wyniku';

COMMENT ON TABLE ORG23_JobRun IS 'Jedno uruchomienie programu: kiedy, według którego harmonogramu i z jakim skutkiem.';
COMMENT ON COLUMN ORG23_JobRun.JobRunKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG23_JobRun.SystemProgramKey IS 'Program';
COMMENT ON COLUMN ORG23_JobRun.JobScheduleKey IS 'Według którego harmonogramu (puste = uruchomione ręcznie)';
COMMENT ON COLUMN ORG23_JobRun.JobRunStatusKey IS 'Wynik';
COMMENT ON COLUMN ORG23_JobRun.StartedAt IS 'Początek';
COMMENT ON COLUMN ORG23_JobRun.FinishedAt IS 'Koniec (puste = trwa)';
COMMENT ON COLUMN ORG23_JobRun.ProcessedCount IS 'Ile rekordów przetworzył';
COMMENT ON COLUMN ORG23_JobRun.ErrorCount IS 'Ile było błędów';

COMMENT ON TABLE ORG23_TaskType IS 'Rodzaj zlecenia między programami.';
COMMENT ON COLUMN ORG23_TaskType.TaskTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG23_TaskType.TaskTypeName IS 'Nazwa rodzaju zlecenia';

COMMENT ON TABLE ORG23_TaskStatus IS 'Stan zlecenia.';
COMMENT ON COLUMN ORG23_TaskStatus.TaskStatusKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG23_TaskStatus.TaskStatusName IS 'Nazwa stanu';

COMMENT ON TABLE ORG23_TaskQueueItem IS 'Zlecenie od jednego programu dla drugiego – czeka w kolejce, aż wykonawca je weźmie.';
COMMENT ON COLUMN ORG23_TaskQueueItem.TaskQueueItemKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG23_TaskQueueItem.TaskTypeKey IS 'Rodzaj zlecenia';
COMMENT ON COLUMN ORG23_TaskQueueItem.CreatedByProgramKey IS 'Program, który zlecił';
COMMENT ON COLUMN ORG23_TaskQueueItem.AssignedProgramKey IS 'Program, który ma wykonać';
COMMENT ON COLUMN ORG23_TaskQueueItem.TaskStatusKey IS 'Stan';
COMMENT ON COLUMN ORG23_TaskQueueItem.ReferenceKey IS 'Numer wiersza, którego dotyczy zlecenie – tabelę wyznacza rodzaj zlecenia';
COMMENT ON COLUMN ORG23_TaskQueueItem.CreatedAt IS 'Kiedy zlecono';
COMMENT ON COLUMN ORG23_TaskQueueItem.TakenAt IS 'Kiedy wykonawca wziął zlecenie';
COMMENT ON COLUMN ORG23_TaskQueueItem.FinishedAt IS 'Kiedy skończył';
COMMENT ON COLUMN ORG23_TaskQueueItem.AttemptCount IS 'Ile było prób (ponowienia po błędzie)';
COMMENT ON COLUMN ORG23_TaskQueueItem.JobRunKey IS 'W którym uruchomieniu programu wykonano';

COMMENT ON TABLE ORG23_SystemAlertType IS 'Rodzaj alarmu technicznego.';
COMMENT ON COLUMN ORG23_SystemAlertType.SystemAlertTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG23_SystemAlertType.SystemAlertTypeName IS 'Nazwa rodzaju alarmu';

COMMENT ON TABLE ORG23_SystemAlert IS 'Alarm techniczny dla administratora – zamknąć go może tylko człowiek.';
COMMENT ON COLUMN ORG23_SystemAlert.SystemAlertKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG23_SystemAlert.SystemAlertTypeKey IS 'Rodzaj alarmu';
COMMENT ON COLUMN ORG23_SystemAlert.SystemProgramKey IS 'Którego programu dotyczy';
COMMENT ON COLUMN ORG23_SystemAlert.JobRunKey IS 'Którego uruchomienia dotyczy';
COMMENT ON COLUMN ORG23_SystemAlert.RaisedAt IS 'Kiedy podniesiono';
COMMENT ON COLUMN ORG23_SystemAlert.ResolvedAt IS 'Kiedy zamknięto (puste = otwarty)';
COMMENT ON COLUMN ORG23_SystemAlert.SystemUserKey IS 'Kto zamknął';
COMMENT ON COLUMN ORG23_SystemAlert.AlertNote IS 'Opis';

ALTER TABLE ORG23_SystemProgram ADD CONSTRAINT ORG23_SystemProgram_PK PRIMARY KEY (SystemProgramKey);
ALTER TABLE ORG23_SystemProgram ADD CONSTRAINT ORG23_SystemProgram_SystemProgramName_UN UNIQUE (SystemProgramName);
ALTER TABLE ORG23_SystemProgram ADD CONSTRAINT ORG23_SystemProgram_DatabaseAccount_UN UNIQUE (DatabaseAccount);
ALTER TABLE ORG23_SystemProgram ADD CONSTRAINT ORG23_SystemProgram_IsActive_CK CHECK (IsActive IN (0, 1));
ALTER TABLE ORG23_SystemProgram ADD CONSTRAINT ORG23_SystemProgram_CK1 CHECK (LayerNumber BETWEEN 1 AND 6);
ALTER TABLE ORG23_SystemProgram ADD CONSTRAINT ORG23_SystemProgram_CK2 CHECK (REGEXP_LIKE(DatabaseAccount, '^[A-Z][A-Z0-9_]*$'));
ALTER TABLE ORG23_SystemParameter ADD CONSTRAINT ORG23_SystemParameter_PK PRIMARY KEY (SystemParameterKey);
ALTER TABLE ORG23_SystemParameter ADD CONSTRAINT ORG23_SystemParameter_SystemParameterName_UN UNIQUE (SystemParameterName);
ALTER TABLE ORG23_ParameterValue ADD CONSTRAINT ORG23_ParameterValue_PK PRIMARY KEY (ParameterValueKey);
ALTER TABLE ORG23_ParameterValue ADD CONSTRAINT ORG23_ParameterValue_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG23_ParameterValue ADD CONSTRAINT ORG23_ParameterValue_CK1 CHECK (ValidTo IS NULL OR ValidTo > ValidFrom);
ALTER TABLE ORG23_ParameterValue ADD CONSTRAINT ORG23_ParameterValue_CK2 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG23_JobSchedule ADD CONSTRAINT ORG23_JobSchedule_PK PRIMARY KEY (JobScheduleKey);
ALTER TABLE ORG23_JobSchedule ADD CONSTRAINT ORG23_JobSchedule_IsActive_CK CHECK (IsActive IN (0, 1));
ALTER TABLE ORG23_JobRunStatus ADD CONSTRAINT ORG23_JobRunStatus_PK PRIMARY KEY (JobRunStatusKey);
ALTER TABLE ORG23_JobRunStatus ADD CONSTRAINT ORG23_JobRunStatus_JobRunStatusName_UN UNIQUE (JobRunStatusName);
ALTER TABLE ORG23_JobRun ADD CONSTRAINT ORG23_JobRun_PK PRIMARY KEY (JobRunKey);
ALTER TABLE ORG23_JobRun ADD CONSTRAINT ORG23_JobRun_CK1 CHECK (FinishedAt IS NULL OR FinishedAt >= StartedAt);
ALTER TABLE ORG23_JobRun ADD CONSTRAINT ORG23_JobRun_CK2 CHECK (ProcessedCount >= 0 AND ErrorCount >= 0);
ALTER TABLE ORG23_TaskType ADD CONSTRAINT ORG23_TaskType_PK PRIMARY KEY (TaskTypeKey);
ALTER TABLE ORG23_TaskType ADD CONSTRAINT ORG23_TaskType_TaskTypeName_UN UNIQUE (TaskTypeName);
ALTER TABLE ORG23_TaskStatus ADD CONSTRAINT ORG23_TaskStatus_PK PRIMARY KEY (TaskStatusKey);
ALTER TABLE ORG23_TaskStatus ADD CONSTRAINT ORG23_TaskStatus_TaskStatusName_UN UNIQUE (TaskStatusName);
ALTER TABLE ORG23_TaskQueueItem ADD CONSTRAINT ORG23_TaskQueueItem_PK PRIMARY KEY (TaskQueueItemKey);
ALTER TABLE ORG23_TaskQueueItem ADD CONSTRAINT ORG23_TaskQueueItem_CK1 CHECK (TakenAt IS NULL OR TakenAt >= CreatedAt);
ALTER TABLE ORG23_TaskQueueItem ADD CONSTRAINT ORG23_TaskQueueItem_CK2 CHECK (FinishedAt IS NULL OR FinishedAt >= TakenAt);
ALTER TABLE ORG23_TaskQueueItem ADD CONSTRAINT ORG23_TaskQueueItem_CK3 CHECK (FinishedAt IS NULL OR TakenAt IS NOT NULL);
ALTER TABLE ORG23_TaskQueueItem ADD CONSTRAINT ORG23_TaskQueueItem_CK4 CHECK (AttemptCount >= 0);
ALTER TABLE ORG23_SystemAlertType ADD CONSTRAINT ORG23_SystemAlertType_PK PRIMARY KEY (SystemAlertTypeKey);
ALTER TABLE ORG23_SystemAlertType ADD CONSTRAINT ORG23_SystemAlertType_SystemAlertTypeName_UN UNIQUE (SystemAlertTypeName);
ALTER TABLE ORG23_SystemAlert ADD CONSTRAINT ORG23_SystemAlert_PK PRIMARY KEY (SystemAlertKey);
ALTER TABLE ORG23_SystemAlert ADD CONSTRAINT ORG23_SystemAlert_CK1 CHECK (ResolvedAt IS NULL OR ResolvedAt >= RaisedAt);
ALTER TABLE ORG23_SystemAlert ADD CONSTRAINT ORG23_SystemAlert_CK2 CHECK (ResolvedAt IS NULL OR SystemUserKey IS NOT NULL);

ALTER TABLE ORG23_SystemParameter ADD CONSTRAINT ORG23_SystemParameter_SystemProgram_FK FOREIGN KEY (SystemProgramKey) REFERENCES ORG23_SystemProgram (SystemProgramKey);
ALTER TABLE ORG23_ParameterValue ADD CONSTRAINT ORG23_ParameterValue_SystemParameter_FK FOREIGN KEY (SystemParameterKey) REFERENCES ORG23_SystemParameter (SystemParameterKey);
ALTER TABLE ORG23_JobSchedule ADD CONSTRAINT ORG23_JobSchedule_SystemProgram_FK FOREIGN KEY (SystemProgramKey) REFERENCES ORG23_SystemProgram (SystemProgramKey);
ALTER TABLE ORG23_JobRun ADD CONSTRAINT ORG23_JobRun_SystemProgram_FK FOREIGN KEY (SystemProgramKey) REFERENCES ORG23_SystemProgram (SystemProgramKey);
ALTER TABLE ORG23_JobRun ADD CONSTRAINT ORG23_JobRun_JobSchedule_FK FOREIGN KEY (JobScheduleKey) REFERENCES ORG23_JobSchedule (JobScheduleKey);
ALTER TABLE ORG23_JobRun ADD CONSTRAINT ORG23_JobRun_JobRunStatus_FK FOREIGN KEY (JobRunStatusKey) REFERENCES ORG23_JobRunStatus (JobRunStatusKey);
ALTER TABLE ORG23_TaskQueueItem ADD CONSTRAINT ORG23_TaskQueueItem_TaskType_FK FOREIGN KEY (TaskTypeKey) REFERENCES ORG23_TaskType (TaskTypeKey);
ALTER TABLE ORG23_TaskQueueItem ADD CONSTRAINT ORG23_TaskQueueItem_CreatedByProgramKey_FK FOREIGN KEY (CreatedByProgramKey) REFERENCES ORG23_SystemProgram (SystemProgramKey);
ALTER TABLE ORG23_TaskQueueItem ADD CONSTRAINT ORG23_TaskQueueItem_AssignedProgramKey_FK FOREIGN KEY (AssignedProgramKey) REFERENCES ORG23_SystemProgram (SystemProgramKey);
ALTER TABLE ORG23_TaskQueueItem ADD CONSTRAINT ORG23_TaskQueueItem_TaskStatus_FK FOREIGN KEY (TaskStatusKey) REFERENCES ORG23_TaskStatus (TaskStatusKey);
ALTER TABLE ORG23_TaskQueueItem ADD CONSTRAINT ORG23_TaskQueueItem_JobRun_FK FOREIGN KEY (JobRunKey) REFERENCES ORG23_JobRun (JobRunKey);
ALTER TABLE ORG23_SystemAlert ADD CONSTRAINT ORG23_SystemAlert_SystemAlertType_FK FOREIGN KEY (SystemAlertTypeKey) REFERENCES ORG23_SystemAlertType (SystemAlertTypeKey);
ALTER TABLE ORG23_SystemAlert ADD CONSTRAINT ORG23_SystemAlert_SystemProgram_FK FOREIGN KEY (SystemProgramKey) REFERENCES ORG23_SystemProgram (SystemProgramKey);
ALTER TABLE ORG23_SystemAlert ADD CONSTRAINT ORG23_SystemAlert_JobRun_FK FOREIGN KEY (JobRunKey) REFERENCES ORG23_JobRun (JobRunKey);
