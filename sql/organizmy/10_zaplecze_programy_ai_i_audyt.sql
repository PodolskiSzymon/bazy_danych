-- Organizm 10: Zaplecze: programy, AI i audyt
-- Programy z ustawieniami, harmonogramem i kolejką zleceń, zapytania do AI z kosztami i dziennik audytu.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.

CREATE TABLE ORG10_SystemProgram (
    SystemProgramKey   NUMBER(2)     NOT NULL,
    SystemProgramName  VARCHAR2(60)  NOT NULL,
    ProgramFile        VARCHAR2(60)  NOT NULL,
    DatabaseAccount    VARCHAR2(30)  NOT NULL,
    LayerNumber        NUMBER(1)     NOT NULL,
    IsActive           NUMBER(1)     NOT NULL
);

CREATE TABLE ORG10_SystemParameter (
    SystemParameterKey    NUMBER(3)      NOT NULL,
    SystemParameterName   VARCHAR2(80)   NOT NULL,
    ParameterDescription  VARCHAR2(300)  NOT NULL,
    MeasureUnitKey        NUMBER(2)      NOT NULL,
    SystemProgramKey      NUMBER(2)
);

CREATE TABLE ORG10_ParameterValue (
    ParameterValueKey   NUMBER(5)     NOT NULL,
    SystemParameterKey  NUMBER(3)     NOT NULL,
    NumericValue        NUMBER(12,4)  NOT NULL,
    ValidFrom           TIMESTAMP     NOT NULL,
    ValidTo             TIMESTAMP,
    IsCurrent           NUMBER(1)     NOT NULL,
    SystemUserKey       NUMBER(7)
);

CREATE TABLE ORG10_JobSchedule (
    JobScheduleKey    NUMBER(3)      NOT NULL,
    SystemProgramKey  NUMBER(2)      NOT NULL,
    CronExpression    VARCHAR2(50)   NOT NULL,
    ScheduleNote      VARCHAR2(200),
    IsActive          NUMBER(1)      NOT NULL
);

CREATE TABLE ORG10_JobRunStatus (
    JobRunStatusKey   NUMBER(1)     NOT NULL,
    JobRunStatusName  VARCHAR2(30)  NOT NULL
);

CREATE TABLE ORG10_JobRun (
    JobRunKey         NUMBER(9)  NOT NULL,
    SystemProgramKey  NUMBER(2)  NOT NULL,
    JobScheduleKey    NUMBER(3),
    JobRunStatusKey   NUMBER(1)  NOT NULL,
    StartedAt         TIMESTAMP  NOT NULL,
    FinishedAt        TIMESTAMP,
    ProcessedCount    NUMBER(9),
    ErrorCount        NUMBER(7)
);

CREATE TABLE ORG10_TaskType (
    TaskTypeKey   NUMBER(2)     NOT NULL,
    TaskTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG10_TaskStatus (
    TaskStatusKey   NUMBER(1)     NOT NULL,
    TaskStatusName  VARCHAR2(20)  NOT NULL
);

CREATE TABLE ORG10_TaskQueueItem (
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

CREATE TABLE ORG10_SystemAlertType (
    SystemAlertTypeKey   NUMBER(2)     NOT NULL,
    SystemAlertTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG10_SystemAlert (
    SystemAlertKey      NUMBER(7)      NOT NULL,
    SystemAlertTypeKey  NUMBER(2)      NOT NULL,
    SystemProgramKey    NUMBER(2),
    JobRunKey           NUMBER(9),
    RaisedAt            TIMESTAMP      NOT NULL,
    ResolvedAt          TIMESTAMP,
    SystemUserKey       NUMBER(7),
    AlertNote           VARCHAR2(300)
);

CREATE TABLE ORG10_AIProvider (
    AIProviderKey   NUMBER(2)     NOT NULL,
    AIProviderName  VARCHAR2(60)  NOT NULL
);

CREATE TABLE ORG10_AIModel (
    AIModelKey     NUMBER(3)     NOT NULL,
    AIProviderKey  NUMBER(2)     NOT NULL,
    AIModelName    VARCHAR2(80)  NOT NULL,
    IsActive       NUMBER(1)     NOT NULL
);

CREATE TABLE ORG10_AIModelPrice (
    AIModelPriceKey   NUMBER(4)    NOT NULL,
    AIModelKey        NUMBER(3)    NOT NULL,
    InputPricePer1M   NUMBER(8,4)  NOT NULL,
    OutputPricePer1M  NUMBER(8,4)  NOT NULL,
    CurrencyKey       NUMBER(3)    NOT NULL,
    ValidFrom         DATE         NOT NULL,
    ValidTo           DATE,
    IsCurrent         NUMBER(1)    NOT NULL
);

CREATE TABLE ORG10_PromptVersion (
    PromptVersionKey  NUMBER(4)     NOT NULL,
    SystemProgramKey  NUMBER(2)     NOT NULL,
    PromptName        VARCHAR2(80)  NOT NULL,
    VersionLabel      VARCHAR2(20)  NOT NULL,
    PromptText        CLOB          NOT NULL,
    ValidFrom         DATE          NOT NULL,
    ValidTo           DATE,
    IsCurrent         NUMBER(1)     NOT NULL
);

CREATE TABLE ORG10_AIResponseCache (
    AIResponseCacheKey  NUMBER(10)    NOT NULL,
    AIModelKey          NUMBER(3)     NOT NULL,
    PromptVersionKey    NUMBER(4)     NOT NULL,
    InputHash           VARCHAR2(64)  NOT NULL,
    ResponseText        CLOB          NOT NULL,
    CreatedAt           TIMESTAMP     NOT NULL,
    HitCount            NUMBER(9)     NOT NULL
);

CREATE TABLE ORG10_AIUsageLog (
    AIUsageLogKey       NUMBER(11)    NOT NULL,
    AIModelKey          NUMBER(3)     NOT NULL,
    PromptVersionKey    NUMBER(4)     NOT NULL,
    AIResponseCacheKey  NUMBER(10),
    CalledAt            TIMESTAMP     NOT NULL,
    InputTokens         NUMBER(9)     NOT NULL,
    OutputTokens        NUMBER(9)     NOT NULL,
    WasCacheHit         NUMBER(1)     NOT NULL,
    CostAmount          NUMBER(12,6)  NOT NULL,
    CurrencyKey         NUMBER(3)     NOT NULL
);

CREATE TABLE ORG10_AIBudget (
    AIBudgetKey       NUMBER(5)     NOT NULL,
    BudgetMonth       DATE          NOT NULL,
    SystemProgramKey  NUMBER(2),
    BudgetAmount      NUMBER(10,2)  NOT NULL,
    CurrencyKey       NUMBER(3)     NOT NULL
);

CREATE TABLE ORG10_AuditActionType (
    AuditActionTypeKey   NUMBER(2)     NOT NULL,
    AuditActionTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG10_AuditedObjectType (
    AuditedObjectTypeKey   NUMBER(2)      NOT NULL,
    AuditedObjectTypeName  VARCHAR2(40)   NOT NULL,
    ObjectTableName        VARCHAR2(128)  NOT NULL
);

CREATE TABLE ORG10_UserSession (
    UserSessionKey  NUMBER(9)     NOT NULL,
    SystemUserKey   NUMBER(7)     NOT NULL,
    StartedAt       TIMESTAMP     NOT NULL,
    EndedAt         TIMESTAMP,
    IsSuccessful    NUMBER(1)     NOT NULL,
    ClientHash      VARCHAR2(64)  NOT NULL
);

CREATE TABLE ORG10_AuditEntry (
    AuditEntryKey         NUMBER(12)      NOT NULL,
    OccurredAt            TIMESTAMP       NOT NULL,
    AuditActionTypeKey    NUMBER(2)       NOT NULL,
    UserSessionKey        NUMBER(9),
    SystemProgramKey      NUMBER(2),
    AuditedObjectTypeKey  NUMBER(2),
    ObjectKey             NUMBER(12),
    ChangeDescription     VARCHAR2(1000)
);

COMMENT ON TABLE ORG10_SystemProgram IS 'Program systemu – „pracownik” z mapy warstw, z własnym kontem w bazie.';
COMMENT ON COLUMN ORG10_SystemProgram.SystemProgramKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG10_SystemProgram.SystemProgramName IS 'Nazwa, np. Importer ogłoszeń';
COMMENT ON COLUMN ORG10_SystemProgram.ProgramFile IS 'Plik albo usługa, np. import_job_posting.py';
COMMENT ON COLUMN ORG10_SystemProgram.DatabaseAccount IS 'Konto programu w bazie – osobny użytkownik z własnymi uprawnieniami';
COMMENT ON COLUMN ORG10_SystemProgram.LayerNumber IS 'Warstwa na mapie (1–6)';
COMMENT ON COLUMN ORG10_SystemProgram.IsActive IS '1 = program działa';

COMMENT ON TABLE ORG10_SystemParameter IS 'Ustawienie systemu: próg, termin albo limit. Wartość ma osobną tabelę z historią.';
COMMENT ON COLUMN ORG10_SystemParameter.SystemParameterKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG10_SystemParameter.SystemParameterName IS 'Nazwa ustawienia';
COMMENT ON COLUMN ORG10_SystemParameter.ParameterDescription IS 'Do czego służy';
COMMENT ON COLUMN ORG10_SystemParameter.MeasureUnitKey IS 'Jednostka (słownik z organizmu 8)';
COMMENT ON COLUMN ORG10_SystemParameter.SystemProgramKey IS 'Program, który go używa (puste = kilka programów)';

COMMENT ON TABLE ORG10_ParameterValue IS 'Wartość ustawienia – każda zmiana to nowy wiersz z autorem, aktualna jest jedna.';
COMMENT ON COLUMN ORG10_ParameterValue.ParameterValueKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG10_ParameterValue.SystemParameterKey IS 'Ustawienie';
COMMENT ON COLUMN ORG10_ParameterValue.NumericValue IS 'Wartość';
COMMENT ON COLUMN ORG10_ParameterValue.ValidFrom IS 'Od kiedy obowiązuje';
COMMENT ON COLUMN ORG10_ParameterValue.ValidTo IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG10_ParameterValue.IsCurrent IS '1 = wartość aktualna';
COMMENT ON COLUMN ORG10_ParameterValue.SystemUserKey IS 'Kto ustawił (puste = wartość startowa)';

COMMENT ON TABLE ORG10_JobSchedule IS 'Harmonogram programu: kiedy uruchamiać.';
COMMENT ON COLUMN ORG10_JobSchedule.JobScheduleKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG10_JobSchedule.SystemProgramKey IS 'Program';
COMMENT ON COLUMN ORG10_JobSchedule.CronExpression IS 'Kiedy – zapis cron, np. 0 10 * * * = codziennie o 10:00';
COMMENT ON COLUMN ORG10_JobSchedule.ScheduleNote IS 'Opis po polsku';
COMMENT ON COLUMN ORG10_JobSchedule.IsActive IS '1 = harmonogram działa';

COMMENT ON TABLE ORG10_JobRunStatus IS 'Wynik uruchomienia programu.';
COMMENT ON COLUMN ORG10_JobRunStatus.JobRunStatusKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG10_JobRunStatus.JobRunStatusName IS 'Nazwa wyniku';

COMMENT ON TABLE ORG10_JobRun IS 'Jedno uruchomienie programu: kiedy, według którego harmonogramu i z jakim skutkiem.';
COMMENT ON COLUMN ORG10_JobRun.JobRunKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG10_JobRun.SystemProgramKey IS 'Program';
COMMENT ON COLUMN ORG10_JobRun.JobScheduleKey IS 'Według którego harmonogramu (puste = uruchomione ręcznie)';
COMMENT ON COLUMN ORG10_JobRun.JobRunStatusKey IS 'Wynik';
COMMENT ON COLUMN ORG10_JobRun.StartedAt IS 'Początek';
COMMENT ON COLUMN ORG10_JobRun.FinishedAt IS 'Koniec (puste = trwa)';
COMMENT ON COLUMN ORG10_JobRun.ProcessedCount IS 'Ile rekordów przetworzył';
COMMENT ON COLUMN ORG10_JobRun.ErrorCount IS 'Ile było błędów';

COMMENT ON TABLE ORG10_TaskType IS 'Rodzaj zlecenia między programami.';
COMMENT ON COLUMN ORG10_TaskType.TaskTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG10_TaskType.TaskTypeName IS 'Nazwa rodzaju zlecenia';

COMMENT ON TABLE ORG10_TaskStatus IS 'Stan zlecenia.';
COMMENT ON COLUMN ORG10_TaskStatus.TaskStatusKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG10_TaskStatus.TaskStatusName IS 'Nazwa stanu';

COMMENT ON TABLE ORG10_TaskQueueItem IS 'Zlecenie od jednego programu dla drugiego – czeka w kolejce, aż wykonawca je weźmie.';
COMMENT ON COLUMN ORG10_TaskQueueItem.TaskQueueItemKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG10_TaskQueueItem.TaskTypeKey IS 'Rodzaj zlecenia';
COMMENT ON COLUMN ORG10_TaskQueueItem.CreatedByProgramKey IS 'Program, który zlecił';
COMMENT ON COLUMN ORG10_TaskQueueItem.AssignedProgramKey IS 'Program, który ma wykonać';
COMMENT ON COLUMN ORG10_TaskQueueItem.TaskStatusKey IS 'Stan';
COMMENT ON COLUMN ORG10_TaskQueueItem.ReferenceKey IS 'Numer wiersza, którego dotyczy zlecenie – tabelę wyznacza rodzaj zlecenia';
COMMENT ON COLUMN ORG10_TaskQueueItem.CreatedAt IS 'Kiedy zlecono';
COMMENT ON COLUMN ORG10_TaskQueueItem.TakenAt IS 'Kiedy wykonawca wziął zlecenie';
COMMENT ON COLUMN ORG10_TaskQueueItem.FinishedAt IS 'Kiedy skończył';
COMMENT ON COLUMN ORG10_TaskQueueItem.AttemptCount IS 'Ile było prób (ponowienia po błędzie)';
COMMENT ON COLUMN ORG10_TaskQueueItem.JobRunKey IS 'W którym uruchomieniu programu wykonano';

COMMENT ON TABLE ORG10_SystemAlertType IS 'Rodzaj alarmu technicznego.';
COMMENT ON COLUMN ORG10_SystemAlertType.SystemAlertTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG10_SystemAlertType.SystemAlertTypeName IS 'Nazwa rodzaju alarmu';

COMMENT ON TABLE ORG10_SystemAlert IS 'Alarm techniczny dla administratora – zamknąć go może tylko człowiek.';
COMMENT ON COLUMN ORG10_SystemAlert.SystemAlertKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG10_SystemAlert.SystemAlertTypeKey IS 'Rodzaj alarmu';
COMMENT ON COLUMN ORG10_SystemAlert.SystemProgramKey IS 'Którego programu dotyczy';
COMMENT ON COLUMN ORG10_SystemAlert.JobRunKey IS 'Którego uruchomienia dotyczy';
COMMENT ON COLUMN ORG10_SystemAlert.RaisedAt IS 'Kiedy podniesiono';
COMMENT ON COLUMN ORG10_SystemAlert.ResolvedAt IS 'Kiedy zamknięto (puste = otwarty)';
COMMENT ON COLUMN ORG10_SystemAlert.SystemUserKey IS 'Kto zamknął';
COMMENT ON COLUMN ORG10_SystemAlert.AlertNote IS 'Opis';

COMMENT ON TABLE ORG10_AIProvider IS 'Dostawca modeli AI.';
COMMENT ON COLUMN ORG10_AIProvider.AIProviderKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG10_AIProvider.AIProviderName IS 'Nazwa dostawcy';

COMMENT ON TABLE ORG10_AIModel IS 'Model AI jednego dostawcy.';
COMMENT ON COLUMN ORG10_AIModel.AIModelKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG10_AIModel.AIProviderKey IS 'Dostawca';
COMMENT ON COLUMN ORG10_AIModel.AIModelName IS 'Nazwa modelu u dostawcy';
COMMENT ON COLUMN ORG10_AIModel.IsActive IS '1 = model w użyciu';

COMMENT ON TABLE ORG10_AIModelPrice IS 'Cena modelu – zmienia się w czasie, aktualna jest jedna.';
COMMENT ON COLUMN ORG10_AIModelPrice.AIModelPriceKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG10_AIModelPrice.AIModelKey IS 'Model';
COMMENT ON COLUMN ORG10_AIModelPrice.InputPricePer1M IS 'Cena za milion tokenów wysłanych';
COMMENT ON COLUMN ORG10_AIModelPrice.OutputPricePer1M IS 'Cena za milion tokenów odpowiedzi';
COMMENT ON COLUMN ORG10_AIModelPrice.CurrencyKey IS 'Waluta (słownik z organizmu 4)';
COMMENT ON COLUMN ORG10_AIModelPrice.ValidFrom IS 'Od kiedy';
COMMENT ON COLUMN ORG10_AIModelPrice.ValidTo IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG10_AIModelPrice.IsCurrent IS '1 = cena aktualna';

COMMENT ON TABLE ORG10_PromptVersion IS 'Wersja polecenia, które program wysyła do modelu.';
COMMENT ON COLUMN ORG10_PromptVersion.PromptVersionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG10_PromptVersion.SystemProgramKey IS 'Program, który wysyła polecenie';
COMMENT ON COLUMN ORG10_PromptVersion.PromptName IS 'Do czego służy, np. „Wymagania z treści ogłoszenia”';
COMMENT ON COLUMN ORG10_PromptVersion.VersionLabel IS 'Wersja, np. 1.1';
COMMENT ON COLUMN ORG10_PromptVersion.PromptText IS 'Pełna treść polecenia';
COMMENT ON COLUMN ORG10_PromptVersion.ValidFrom IS 'Od kiedy';
COMMENT ON COLUMN ORG10_PromptVersion.ValidTo IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG10_PromptVersion.IsCurrent IS '1 = wersja w użyciu';

COMMENT ON TABLE ORG10_AIResponseCache IS 'Pamięć odpowiedzi: ta sama treść, model i wersja polecenia = ta sama odpowiedź bez opłaty.';
COMMENT ON COLUMN ORG10_AIResponseCache.AIResponseCacheKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG10_AIResponseCache.AIModelKey IS 'Model';
COMMENT ON COLUMN ORG10_AIResponseCache.PromptVersionKey IS 'Wersja polecenia';
COMMENT ON COLUMN ORG10_AIResponseCache.InputHash IS 'Skrót treści wysłanej do modelu';
COMMENT ON COLUMN ORG10_AIResponseCache.ResponseText IS 'Odpowiedź modelu';
COMMENT ON COLUMN ORG10_AIResponseCache.CreatedAt IS 'Kiedy zapisano';
COMMENT ON COLUMN ORG10_AIResponseCache.HitCount IS 'Ile razy odpowiedź wzięto z pamięci';

COMMENT ON TABLE ORG10_AIUsageLog IS 'Jedno zapytanie do AI: tokeny i koszt. Odpowiedź z pamięci nic nie kosztuje.';
COMMENT ON COLUMN ORG10_AIUsageLog.AIUsageLogKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG10_AIUsageLog.AIModelKey IS 'Model';
COMMENT ON COLUMN ORG10_AIUsageLog.PromptVersionKey IS 'Wersja polecenia (z niej wiadomo, który program pytał)';
COMMENT ON COLUMN ORG10_AIUsageLog.AIResponseCacheKey IS 'Odpowiedź w pamięci – wzięta z niej albo do niej zapisana';
COMMENT ON COLUMN ORG10_AIUsageLog.CalledAt IS 'Kiedy';
COMMENT ON COLUMN ORG10_AIUsageLog.InputTokens IS 'Tokeny wysłane';
COMMENT ON COLUMN ORG10_AIUsageLog.OutputTokens IS 'Tokeny odpowiedzi';
COMMENT ON COLUMN ORG10_AIUsageLog.WasCacheHit IS '1 = odpowiedź z pamięci, bez opłaty';
COMMENT ON COLUMN ORG10_AIUsageLog.CostAmount IS 'Koszt zapytania';
COMMENT ON COLUMN ORG10_AIUsageLog.CurrencyKey IS 'Waluta kosztu';

COMMENT ON TABLE ORG10_AIBudget IS 'Budżet na zapytania do AI na miesiąc – dla całego systemu albo jednego programu.';
COMMENT ON COLUMN ORG10_AIBudget.AIBudgetKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG10_AIBudget.BudgetMonth IS 'Miesiąc – pierwszy dzień miesiąca';
COMMENT ON COLUMN ORG10_AIBudget.SystemProgramKey IS 'Program (puste = cały system)';
COMMENT ON COLUMN ORG10_AIBudget.BudgetAmount IS 'Kwota';
COMMENT ON COLUMN ORG10_AIBudget.CurrencyKey IS 'Waluta';

COMMENT ON TABLE ORG10_AuditActionType IS 'Rodzaj działania zapisanego w dzienniku.';
COMMENT ON COLUMN ORG10_AuditActionType.AuditActionTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG10_AuditActionType.AuditActionTypeName IS 'Nazwa rodzaju działania';

COMMENT ON TABLE ORG10_AuditedObjectType IS 'Rodzaj obiektu, którego dotyczy wpis, i tabela, w której leży.';
COMMENT ON COLUMN ORG10_AuditedObjectType.AuditedObjectTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG10_AuditedObjectType.AuditedObjectTypeName IS 'Nazwa rodzaju obiektu';
COMMENT ON COLUMN ORG10_AuditedObjectType.ObjectTableName IS 'Tabela, w której leży obiekt';

COMMENT ON TABLE ORG10_UserSession IS 'Sesja logowania – także nieudana próba (flaga 0).';
COMMENT ON COLUMN ORG10_UserSession.UserSessionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG10_UserSession.SystemUserKey IS 'Kto się logował';
COMMENT ON COLUMN ORG10_UserSession.StartedAt IS 'Początek';
COMMENT ON COLUMN ORG10_UserSession.EndedAt IS 'Koniec (puste = trwa)';
COMMENT ON COLUMN ORG10_UserSession.IsSuccessful IS '1 = zalogowano, 0 = nieudana próba';
COMMENT ON COLUMN ORG10_UserSession.ClientHash IS 'Skrót przeglądarki i adresu IP – samego adresu nie zapisujemy';

COMMENT ON TABLE ORG10_AuditEntry IS 'Wpis w dzienniku audytu – tylko dopisujemy, nikt go nie poprawia.';
COMMENT ON COLUMN ORG10_AuditEntry.AuditEntryKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG10_AuditEntry.OccurredAt IS 'Kiedy';
COMMENT ON COLUMN ORG10_AuditEntry.AuditActionTypeKey IS 'Rodzaj działania';
COMMENT ON COLUMN ORG10_AuditEntry.UserSessionKey IS 'Sesja człowieka, który to zrobił';
COMMENT ON COLUMN ORG10_AuditEntry.SystemProgramKey IS 'Program, który to zrobił';
COMMENT ON COLUMN ORG10_AuditEntry.AuditedObjectTypeKey IS 'Rodzaj obiektu';
COMMENT ON COLUMN ORG10_AuditEntry.ObjectKey IS 'Numer wiersza obiektu (bez klucza obcego)';
COMMENT ON COLUMN ORG10_AuditEntry.ChangeDescription IS 'Co zrobiono, np. „ocena zgłoszenia: Odrzucone”';

ALTER TABLE ORG10_SystemProgram ADD CONSTRAINT ORG10_SystemProgram_PK PRIMARY KEY (SystemProgramKey);
ALTER TABLE ORG10_SystemProgram ADD CONSTRAINT ORG10_SystemProgram_SystemProgramName_UN UNIQUE (SystemProgramName);
ALTER TABLE ORG10_SystemProgram ADD CONSTRAINT ORG10_SystemProgram_DatabaseAccount_UN UNIQUE (DatabaseAccount);
ALTER TABLE ORG10_SystemProgram ADD CONSTRAINT ORG10_SystemProgram_IsActive_CK CHECK (IsActive IN (0, 1));
ALTER TABLE ORG10_SystemProgram ADD CONSTRAINT ORG10_SystemProgram_CK1 CHECK (LayerNumber BETWEEN 1 AND 6);
ALTER TABLE ORG10_SystemProgram ADD CONSTRAINT ORG10_SystemProgram_CK2 CHECK (REGEXP_LIKE(DatabaseAccount, '^[A-Z][A-Z0-9_]*$'));
ALTER TABLE ORG10_SystemParameter ADD CONSTRAINT ORG10_SystemParameter_PK PRIMARY KEY (SystemParameterKey);
ALTER TABLE ORG10_SystemParameter ADD CONSTRAINT ORG10_SystemParameter_SystemParameterName_UN UNIQUE (SystemParameterName);
ALTER TABLE ORG10_ParameterValue ADD CONSTRAINT ORG10_ParameterValue_PK PRIMARY KEY (ParameterValueKey);
ALTER TABLE ORG10_ParameterValue ADD CONSTRAINT ORG10_ParameterValue_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG10_ParameterValue ADD CONSTRAINT ORG10_ParameterValue_CK1 CHECK (ValidTo IS NULL OR ValidTo > ValidFrom);
ALTER TABLE ORG10_ParameterValue ADD CONSTRAINT ORG10_ParameterValue_CK2 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG10_JobSchedule ADD CONSTRAINT ORG10_JobSchedule_PK PRIMARY KEY (JobScheduleKey);
ALTER TABLE ORG10_JobSchedule ADD CONSTRAINT ORG10_JobSchedule_IsActive_CK CHECK (IsActive IN (0, 1));
ALTER TABLE ORG10_JobRunStatus ADD CONSTRAINT ORG10_JobRunStatus_PK PRIMARY KEY (JobRunStatusKey);
ALTER TABLE ORG10_JobRunStatus ADD CONSTRAINT ORG10_JobRunStatus_JobRunStatusName_UN UNIQUE (JobRunStatusName);
ALTER TABLE ORG10_JobRun ADD CONSTRAINT ORG10_JobRun_PK PRIMARY KEY (JobRunKey);
ALTER TABLE ORG10_JobRun ADD CONSTRAINT ORG10_JobRun_CK1 CHECK (FinishedAt IS NULL OR FinishedAt >= StartedAt);
ALTER TABLE ORG10_JobRun ADD CONSTRAINT ORG10_JobRun_CK2 CHECK (ProcessedCount >= 0 AND ErrorCount >= 0);
ALTER TABLE ORG10_TaskType ADD CONSTRAINT ORG10_TaskType_PK PRIMARY KEY (TaskTypeKey);
ALTER TABLE ORG10_TaskType ADD CONSTRAINT ORG10_TaskType_TaskTypeName_UN UNIQUE (TaskTypeName);
ALTER TABLE ORG10_TaskStatus ADD CONSTRAINT ORG10_TaskStatus_PK PRIMARY KEY (TaskStatusKey);
ALTER TABLE ORG10_TaskStatus ADD CONSTRAINT ORG10_TaskStatus_TaskStatusName_UN UNIQUE (TaskStatusName);
ALTER TABLE ORG10_TaskQueueItem ADD CONSTRAINT ORG10_TaskQueueItem_PK PRIMARY KEY (TaskQueueItemKey);
ALTER TABLE ORG10_TaskQueueItem ADD CONSTRAINT ORG10_TaskQueueItem_CK1 CHECK (TakenAt IS NULL OR TakenAt >= CreatedAt);
ALTER TABLE ORG10_TaskQueueItem ADD CONSTRAINT ORG10_TaskQueueItem_CK2 CHECK (FinishedAt IS NULL OR FinishedAt >= TakenAt);
ALTER TABLE ORG10_TaskQueueItem ADD CONSTRAINT ORG10_TaskQueueItem_CK3 CHECK (FinishedAt IS NULL OR TakenAt IS NOT NULL);
ALTER TABLE ORG10_TaskQueueItem ADD CONSTRAINT ORG10_TaskQueueItem_CK4 CHECK (AttemptCount >= 0);
ALTER TABLE ORG10_SystemAlertType ADD CONSTRAINT ORG10_SystemAlertType_PK PRIMARY KEY (SystemAlertTypeKey);
ALTER TABLE ORG10_SystemAlertType ADD CONSTRAINT ORG10_SystemAlertType_SystemAlertTypeName_UN UNIQUE (SystemAlertTypeName);
ALTER TABLE ORG10_SystemAlert ADD CONSTRAINT ORG10_SystemAlert_PK PRIMARY KEY (SystemAlertKey);
ALTER TABLE ORG10_SystemAlert ADD CONSTRAINT ORG10_SystemAlert_CK1 CHECK (ResolvedAt IS NULL OR ResolvedAt >= RaisedAt);
ALTER TABLE ORG10_SystemAlert ADD CONSTRAINT ORG10_SystemAlert_CK2 CHECK (ResolvedAt IS NULL OR SystemUserKey IS NOT NULL);
ALTER TABLE ORG10_AIProvider ADD CONSTRAINT ORG10_AIProvider_PK PRIMARY KEY (AIProviderKey);
ALTER TABLE ORG10_AIProvider ADD CONSTRAINT ORG10_AIProvider_AIProviderName_UN UNIQUE (AIProviderName);
ALTER TABLE ORG10_AIModel ADD CONSTRAINT ORG10_AIModel_PK PRIMARY KEY (AIModelKey);
ALTER TABLE ORG10_AIModel ADD CONSTRAINT ORG10_AIModel_UN UNIQUE (AIProviderKey, AIModelName);
ALTER TABLE ORG10_AIModel ADD CONSTRAINT ORG10_AIModel_IsActive_CK CHECK (IsActive IN (0, 1));
ALTER TABLE ORG10_AIModelPrice ADD CONSTRAINT ORG10_AIModelPrice_PK PRIMARY KEY (AIModelPriceKey);
ALTER TABLE ORG10_AIModelPrice ADD CONSTRAINT ORG10_AIModelPrice_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG10_AIModelPrice ADD CONSTRAINT ORG10_AIModelPrice_CK1 CHECK (InputPricePer1M >= 0 AND OutputPricePer1M >= 0);
ALTER TABLE ORG10_AIModelPrice ADD CONSTRAINT ORG10_AIModelPrice_CK2 CHECK (ValidTo IS NULL OR ValidTo >= ValidFrom);
ALTER TABLE ORG10_AIModelPrice ADD CONSTRAINT ORG10_AIModelPrice_CK3 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG10_PromptVersion ADD CONSTRAINT ORG10_PromptVersion_PK PRIMARY KEY (PromptVersionKey);
ALTER TABLE ORG10_PromptVersion ADD CONSTRAINT ORG10_PromptVersion_UN UNIQUE (SystemProgramKey, PromptName, VersionLabel);
ALTER TABLE ORG10_PromptVersion ADD CONSTRAINT ORG10_PromptVersion_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG10_PromptVersion ADD CONSTRAINT ORG10_PromptVersion_CK1 CHECK (ValidTo IS NULL OR ValidTo >= ValidFrom);
ALTER TABLE ORG10_PromptVersion ADD CONSTRAINT ORG10_PromptVersion_CK2 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG10_AIResponseCache ADD CONSTRAINT ORG10_AIResponseCache_PK PRIMARY KEY (AIResponseCacheKey);
ALTER TABLE ORG10_AIResponseCache ADD CONSTRAINT ORG10_AIResponseCache_UN UNIQUE (AIModelKey, PromptVersionKey, InputHash);
ALTER TABLE ORG10_AIResponseCache ADD CONSTRAINT ORG10_AIResponseCache_CK1 CHECK (HitCount >= 0);
ALTER TABLE ORG10_AIUsageLog ADD CONSTRAINT ORG10_AIUsageLog_PK PRIMARY KEY (AIUsageLogKey);
ALTER TABLE ORG10_AIUsageLog ADD CONSTRAINT ORG10_AIUsageLog_WasCacheHit_CK CHECK (WasCacheHit IN (0, 1));
ALTER TABLE ORG10_AIUsageLog ADD CONSTRAINT ORG10_AIUsageLog_CK1 CHECK (InputTokens >= 0 AND OutputTokens >= 0 AND CostAmount >= 0);
ALTER TABLE ORG10_AIUsageLog ADD CONSTRAINT ORG10_AIUsageLog_CK2 CHECK (WasCacheHit = 0 OR (InputTokens = 0 AND OutputTokens = 0 AND CostAmount = 0));
ALTER TABLE ORG10_AIUsageLog ADD CONSTRAINT ORG10_AIUsageLog_CK3 CHECK (WasCacheHit = 0 OR AIResponseCacheKey IS NOT NULL);
ALTER TABLE ORG10_AIBudget ADD CONSTRAINT ORG10_AIBudget_PK PRIMARY KEY (AIBudgetKey);
ALTER TABLE ORG10_AIBudget ADD CONSTRAINT ORG10_AIBudget_UN UNIQUE (BudgetMonth, SystemProgramKey);
ALTER TABLE ORG10_AIBudget ADD CONSTRAINT ORG10_AIBudget_CK1 CHECK (BudgetMonth = TRUNC(BudgetMonth, 'MM'));
ALTER TABLE ORG10_AIBudget ADD CONSTRAINT ORG10_AIBudget_CK2 CHECK (BudgetAmount > 0);
ALTER TABLE ORG10_AuditActionType ADD CONSTRAINT ORG10_AuditActionType_PK PRIMARY KEY (AuditActionTypeKey);
ALTER TABLE ORG10_AuditActionType ADD CONSTRAINT ORG10_AuditActionType_AuditActionTypeName_UN UNIQUE (AuditActionTypeName);
ALTER TABLE ORG10_AuditedObjectType ADD CONSTRAINT ORG10_AuditedObjectType_PK PRIMARY KEY (AuditedObjectTypeKey);
ALTER TABLE ORG10_AuditedObjectType ADD CONSTRAINT ORG10_AuditedObjectType_AuditedObjectTypeName_UN UNIQUE (AuditedObjectTypeName);
ALTER TABLE ORG10_UserSession ADD CONSTRAINT ORG10_UserSession_PK PRIMARY KEY (UserSessionKey);
ALTER TABLE ORG10_UserSession ADD CONSTRAINT ORG10_UserSession_IsSuccessful_CK CHECK (IsSuccessful IN (0, 1));
ALTER TABLE ORG10_UserSession ADD CONSTRAINT ORG10_UserSession_CK1 CHECK (EndedAt IS NULL OR EndedAt >= StartedAt);
ALTER TABLE ORG10_AuditEntry ADD CONSTRAINT ORG10_AuditEntry_PK PRIMARY KEY (AuditEntryKey);
ALTER TABLE ORG10_AuditEntry ADD CONSTRAINT ORG10_AuditEntry_CK1 CHECK (NVL2(UserSessionKey, 1, 0) + NVL2(SystemProgramKey, 1, 0) = 1);
ALTER TABLE ORG10_AuditEntry ADD CONSTRAINT ORG10_AuditEntry_CK2 CHECK ((AuditedObjectTypeKey IS NULL AND ObjectKey IS NULL) OR (AuditedObjectTypeKey IS NOT NULL AND ObjectKey IS NOT NULL));

ALTER TABLE ORG10_SystemParameter ADD CONSTRAINT ORG10_SystemParameter_SystemProgram_FK FOREIGN KEY (SystemProgramKey) REFERENCES ORG10_SystemProgram (SystemProgramKey);
ALTER TABLE ORG10_ParameterValue ADD CONSTRAINT ORG10_ParameterValue_SystemParameter_FK FOREIGN KEY (SystemParameterKey) REFERENCES ORG10_SystemParameter (SystemParameterKey);
ALTER TABLE ORG10_JobSchedule ADD CONSTRAINT ORG10_JobSchedule_SystemProgram_FK FOREIGN KEY (SystemProgramKey) REFERENCES ORG10_SystemProgram (SystemProgramKey);
ALTER TABLE ORG10_JobRun ADD CONSTRAINT ORG10_JobRun_SystemProgram_FK FOREIGN KEY (SystemProgramKey) REFERENCES ORG10_SystemProgram (SystemProgramKey);
ALTER TABLE ORG10_JobRun ADD CONSTRAINT ORG10_JobRun_JobSchedule_FK FOREIGN KEY (JobScheduleKey) REFERENCES ORG10_JobSchedule (JobScheduleKey);
ALTER TABLE ORG10_JobRun ADD CONSTRAINT ORG10_JobRun_JobRunStatus_FK FOREIGN KEY (JobRunStatusKey) REFERENCES ORG10_JobRunStatus (JobRunStatusKey);
ALTER TABLE ORG10_TaskQueueItem ADD CONSTRAINT ORG10_TaskQueueItem_TaskType_FK FOREIGN KEY (TaskTypeKey) REFERENCES ORG10_TaskType (TaskTypeKey);
ALTER TABLE ORG10_TaskQueueItem ADD CONSTRAINT ORG10_TaskQueueItem_CreatedByProgramKey_FK FOREIGN KEY (CreatedByProgramKey) REFERENCES ORG10_SystemProgram (SystemProgramKey);
ALTER TABLE ORG10_TaskQueueItem ADD CONSTRAINT ORG10_TaskQueueItem_AssignedProgramKey_FK FOREIGN KEY (AssignedProgramKey) REFERENCES ORG10_SystemProgram (SystemProgramKey);
ALTER TABLE ORG10_TaskQueueItem ADD CONSTRAINT ORG10_TaskQueueItem_TaskStatus_FK FOREIGN KEY (TaskStatusKey) REFERENCES ORG10_TaskStatus (TaskStatusKey);
ALTER TABLE ORG10_TaskQueueItem ADD CONSTRAINT ORG10_TaskQueueItem_JobRun_FK FOREIGN KEY (JobRunKey) REFERENCES ORG10_JobRun (JobRunKey);
ALTER TABLE ORG10_SystemAlert ADD CONSTRAINT ORG10_SystemAlert_SystemAlertType_FK FOREIGN KEY (SystemAlertTypeKey) REFERENCES ORG10_SystemAlertType (SystemAlertTypeKey);
ALTER TABLE ORG10_SystemAlert ADD CONSTRAINT ORG10_SystemAlert_SystemProgram_FK FOREIGN KEY (SystemProgramKey) REFERENCES ORG10_SystemProgram (SystemProgramKey);
ALTER TABLE ORG10_SystemAlert ADD CONSTRAINT ORG10_SystemAlert_JobRun_FK FOREIGN KEY (JobRunKey) REFERENCES ORG10_JobRun (JobRunKey);
ALTER TABLE ORG10_AIModel ADD CONSTRAINT ORG10_AIModel_AIProvider_FK FOREIGN KEY (AIProviderKey) REFERENCES ORG10_AIProvider (AIProviderKey);
ALTER TABLE ORG10_AIModelPrice ADD CONSTRAINT ORG10_AIModelPrice_AIModel_FK FOREIGN KEY (AIModelKey) REFERENCES ORG10_AIModel (AIModelKey);
ALTER TABLE ORG10_PromptVersion ADD CONSTRAINT ORG10_PromptVersion_SystemProgram_FK FOREIGN KEY (SystemProgramKey) REFERENCES ORG10_SystemProgram (SystemProgramKey);
ALTER TABLE ORG10_AIResponseCache ADD CONSTRAINT ORG10_AIResponseCache_AIModel_FK FOREIGN KEY (AIModelKey) REFERENCES ORG10_AIModel (AIModelKey);
ALTER TABLE ORG10_AIResponseCache ADD CONSTRAINT ORG10_AIResponseCache_PromptVersion_FK FOREIGN KEY (PromptVersionKey) REFERENCES ORG10_PromptVersion (PromptVersionKey);
ALTER TABLE ORG10_AIUsageLog ADD CONSTRAINT ORG10_AIUsageLog_AIModel_FK FOREIGN KEY (AIModelKey) REFERENCES ORG10_AIModel (AIModelKey);
ALTER TABLE ORG10_AIUsageLog ADD CONSTRAINT ORG10_AIUsageLog_PromptVersion_FK FOREIGN KEY (PromptVersionKey) REFERENCES ORG10_PromptVersion (PromptVersionKey);
ALTER TABLE ORG10_AIUsageLog ADD CONSTRAINT ORG10_AIUsageLog_AIResponseCache_FK FOREIGN KEY (AIResponseCacheKey) REFERENCES ORG10_AIResponseCache (AIResponseCacheKey);
ALTER TABLE ORG10_AIBudget ADD CONSTRAINT ORG10_AIBudget_SystemProgram_FK FOREIGN KEY (SystemProgramKey) REFERENCES ORG10_SystemProgram (SystemProgramKey);
ALTER TABLE ORG10_AuditEntry ADD CONSTRAINT ORG10_AuditEntry_AuditActionType_FK FOREIGN KEY (AuditActionTypeKey) REFERENCES ORG10_AuditActionType (AuditActionTypeKey);
ALTER TABLE ORG10_AuditEntry ADD CONSTRAINT ORG10_AuditEntry_UserSession_FK FOREIGN KEY (UserSessionKey) REFERENCES ORG10_UserSession (UserSessionKey);
ALTER TABLE ORG10_AuditEntry ADD CONSTRAINT ORG10_AuditEntry_SystemProgram_FK FOREIGN KEY (SystemProgramKey) REFERENCES ORG10_SystemProgram (SystemProgramKey);
ALTER TABLE ORG10_AuditEntry ADD CONSTRAINT ORG10_AuditEntry_AuditedObjectType_FK FOREIGN KEY (AuditedObjectTypeKey) REFERENCES ORG10_AuditedObjectType (AuditedObjectTypeKey);

-- Unikalne tylko w części wierszy, np. jeden aktualny wiersz (unikalny indeks funkcyjny).
CREATE UNIQUE INDEX ORG10_ParameterValue_UX ON ORG10_ParameterValue (CASE WHEN IsCurrent = 1 THEN SystemParameterKey END);
CREATE UNIQUE INDEX ORG10_AIModelPrice_UX ON ORG10_AIModelPrice (CASE WHEN IsCurrent = 1 THEN AIModelKey END);
CREATE UNIQUE INDEX ORG10_PromptVersion_UX ON ORG10_PromptVersion (CASE WHEN IsCurrent = 1 THEN SystemProgramKey END, CASE WHEN IsCurrent = 1 THEN PromptName END);

-- Przykładowe wiersze: w słownikach to warianty, o które pytaliśmy („jakie mogą być warianty?”).
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (1, 'Importer kont firm', 'import_employer_account.py', 'IMPORTER_KONT', 1, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (2, 'Weryfikator firm w rejestrach', 'verify_company_registry.py', 'WERYFIKATOR_FIRM', 1, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (3, 'Łączyciel kont z platform', 'resolve_employer_identity.py', 'LACZYCIEL_KONT', 1, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (4, 'Importer ogłoszeń', 'import_job_posting.py', 'IMPORTER_OGLOSZEN', 2, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (5, 'Czyściciel treści ogłoszeń', 'clean_posting_text.py', 'CZYSCICIEL_TRESCI', 2, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (6, 'Ekstraktor wymagań z ogłoszeń', 'extract_posting_features.py', 'EKSTRAKTOR_WYMAGAN', 2, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (7, 'Zamieniacz ogłoszeń na wektory', 'embed_posting.py', 'ZAMIENIACZ_NA_WEKTORY', 2, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (8, 'Wyszukiwacz podobnych ogłoszeń', 'find_similar_postings.py', 'WYSZUKIWACZ_PODOBNYCH', 2, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (9, 'Grupowacz ogłoszeń w rodziny', 'build_posting_families.py', 'GRUPOWACZ_OGLOSZEN', 2, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (10, 'Przyjmowacz zgłoszeń kandydatów', 'receive_report.py', 'PRZYJMOWACZ_ZGLOSZEN', 3, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (11, 'Odsiewacz botów', 'verify_turnstile.py', 'ODSIEWACZ_BOTOW', 3, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (12, 'Importer logu aplikacji', 'import_application_events.py', 'IMPORTER_LOGU_APLIKACJI', 3, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (13, 'Weryfikator złożenia aplikacji', 'check_application_proof.py', 'WERYFIKATOR_APLIKACJI', 3, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (14, 'Porównywacz odcisków urządzeń', 'check_this_fingerprint.py', 'POROWNYWACZ_ODCISKOW', 3, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (15, 'Wykrywacz kampanii zgłoszeń', 'detect_report_campaigns.py', 'WYKRYWACZ_KAMPANII', 3, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (16, 'Oceniacz wiarygodności zgłoszeń', 'check_is_user_complaint_reliable.py', 'OCENIACZ_WIARYGODNOSCI', 3, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (17, 'Wysyłacz przypomnień', 'remind_candidates.py', 'WYSYLACZ_PRZYPOMNIEN', 3, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (18, 'Rejestrator zgód kandydatów', 'record_consent.py', 'REJESTRATOR_ZGOD', 3, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (19, 'Wyliczacz sygnałów o firmach', 'compute_employer_signals.py', 'WYLICZACZ_SYGNALOW', 4, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (20, 'Wystawiacz Trust Score', 'compute_trust_score.py', 'WYSTAWIACZ_TRUST_SCORE', 4, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (21, 'Kompletowacz teczek spraw', 'llm_case_analyst.py', 'KOMPLETOWACZ_TECZEK', 4, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (22, 'Publikator Trust Score', 'publish_trust_score.py', 'PUBLIKATOR_TRUST_SCORE', 4, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (23, 'Zbieracz danych treningowych', 'build_training_dataset.py', 'ZBIERACZ_DANYCH_TRENINGOWYCH', 4, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (24, 'Trener sztucznej inteligencji', 'train_and_evaluate_model.py', 'TRENER_AI', 4, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (25, 'Wyświetlacz odznak zaufania', 'serve_trust_badge.py', 'WYSWIETLACZ_ODZNAK', 5, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (26, 'Przyjmowacz odwołań firm', 'employer_panel', 'PRZYJMOWACZ_ODWOLAN', 5, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (27, 'Zapisywacz decyzji moderatora', 'moderation_panel', 'ZAPISYWACZ_DECYZJI', 5, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (28, 'Realizator wniosków RODO', 'handle_privacy_request.py', 'REALIZATOR_RODO', 5, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (29, 'Generator raportów publicznych', 'public_reports.py', 'GENERATOR_RAPORTOW', 5, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (30, 'Kontroler kluczy API (Brama API)', 'api_gateway', 'KONTROLER_KLUCZY_API', 6, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (31, 'Edytor ustawień systemu', 'admin_panel', 'EDYTOR_USTAWIEN', 6, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (32, 'Uruchamiacz zadań cyklicznych', 'scheduler', 'URUCHAMIACZ_ZADAN', 6, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (33, 'Obserwator stanu systemu', 'monitoring', 'OBSERWATOR_SYSTEMU', 6, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (34, 'Pośrednik zapytań do AI', 'llm_gateway.py', 'POSREDNIK_AI', 6, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (35, 'Zapisywacz dziennika audytu', 'audit_logger', 'ZAPISYWACZ_AUDYTU', 6, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (36, 'Usuwacz przeterminowanych danych', 'retention_cleaner.py', 'USUWACZ_DANYCH', 6, 1);
INSERT INTO ORG10_SystemProgram (SystemProgramKey, SystemProgramName, ProgramFile, DatabaseAccount, LayerNumber, IsActive) VALUES (37, 'Twórca kopii zapasowych', 'backup_job', 'TWORCA_KOPII', 6, 1);
INSERT INTO ORG10_SystemParameter (SystemParameterKey, SystemParameterName, ParameterDescription, MeasureUnitKey, SystemProgramKey) VALUES (1, 'Dni od aplikacji do przypomnienia', 'Po ilu dniach bez odpowiedzi prosimy platformę o przypomnienie', 2, 17);
INSERT INTO ORG10_SystemParameter (SystemParameterKey, SystemParameterName, ParameterDescription, MeasureUnitKey, SystemProgramKey) VALUES (2, 'Próg pewności do publikacji wyniku', 'Poniżej tej pewności pokazujemy „za mało danych”', 3, 22);
INSERT INTO ORG10_SystemParameter (SystemParameterKey, SystemParameterName, ParameterDescription, MeasureUnitKey, SystemProgramKey) VALUES (3, 'Okno czasowe fali zgłoszeń', 'W ilu godzinach liczymy zgłoszenia o jednej firmie', 5, 15);
INSERT INTO ORG10_SystemParameter (SystemParameterKey, SystemParameterName, ParameterDescription, MeasureUnitKey, SystemProgramKey) VALUES (4, 'Liczba zgłoszeń tworząca falę', 'Od ilu zgłoszeń w oknie czasowym podnosimy alert', 3, 15);
INSERT INTO ORG10_SystemParameter (SystemParameterKey, SystemParameterName, ParameterDescription, MeasureUnitKey, SystemProgramKey) VALUES (5, 'Dni przechowywania skrótu urządzenia', 'Po ilu dniach usuwamy skrót cech urządzenia', 2, 36);
INSERT INTO ORG10_SystemParameter (SystemParameterKey, SystemParameterName, ParameterDescription, MeasureUnitKey, SystemProgramKey) VALUES (6, 'Najmniejsza liczba firm w liczbie publicznej', 'Z ilu firm co najmniej musi pochodzić liczba w raporcie', 3, 29);
INSERT INTO ORG10_SystemParameter (SystemParameterKey, SystemParameterName, ParameterDescription, MeasureUnitKey, SystemProgramKey) VALUES (7, 'Dni na rozpatrzenie sprawy', 'Termin dla moderatora od wpłynięcia sprawy', 2, 27);
INSERT INTO ORG10_ParameterValue (ParameterValueKey, SystemParameterKey, NumericValue, ValidFrom, ValidTo, IsCurrent, SystemUserKey) VALUES (1, 1, 30, TIMESTAMP '2026-11-01 00:00:00', NULL, 1, NULL);
INSERT INTO ORG10_ParameterValue (ParameterValueKey, SystemParameterKey, NumericValue, ValidFrom, ValidTo, IsCurrent, SystemUserKey) VALUES (2, 2, 0.6, TIMESTAMP '2026-11-01 00:00:00', NULL, 1, NULL);
INSERT INTO ORG10_ParameterValue (ParameterValueKey, SystemParameterKey, NumericValue, ValidFrom, ValidTo, IsCurrent, SystemUserKey) VALUES (3, 3, 3, TIMESTAMP '2026-11-01 00:00:00', NULL, 1, NULL);
INSERT INTO ORG10_ParameterValue (ParameterValueKey, SystemParameterKey, NumericValue, ValidFrom, ValidTo, IsCurrent, SystemUserKey) VALUES (4, 4, 10, TIMESTAMP '2026-11-01 00:00:00', NULL, 1, NULL);
INSERT INTO ORG10_ParameterValue (ParameterValueKey, SystemParameterKey, NumericValue, ValidFrom, ValidTo, IsCurrent, SystemUserKey) VALUES (5, 5, 90, TIMESTAMP '2026-11-01 00:00:00', NULL, 1, NULL);
INSERT INTO ORG10_ParameterValue (ParameterValueKey, SystemParameterKey, NumericValue, ValidFrom, ValidTo, IsCurrent, SystemUserKey) VALUES (6, 6, 5, TIMESTAMP '2026-11-01 00:00:00', NULL, 1, NULL);
INSERT INTO ORG10_ParameterValue (ParameterValueKey, SystemParameterKey, NumericValue, ValidFrom, ValidTo, IsCurrent, SystemUserKey) VALUES (7, 7, 14, TIMESTAMP '2026-11-01 00:00:00', NULL, 1, NULL);
INSERT INTO ORG10_JobRunStatus (JobRunStatusKey, JobRunStatusName) VALUES (1, 'W toku');
INSERT INTO ORG10_JobRunStatus (JobRunStatusKey, JobRunStatusName) VALUES (2, 'Zakończone');
INSERT INTO ORG10_JobRunStatus (JobRunStatusKey, JobRunStatusName) VALUES (3, 'Zakończone z błędami');
INSERT INTO ORG10_JobRunStatus (JobRunStatusKey, JobRunStatusName) VALUES (4, 'Przerwane');
INSERT INTO ORG10_TaskType (TaskTypeKey, TaskTypeName) VALUES (1, 'Sprawdź firmę w rejestrach');
INSERT INTO ORG10_TaskType (TaskTypeKey, TaskTypeName) VALUES (2, 'Porównaj ogłoszenie z poprzednimi');
INSERT INTO ORG10_TaskType (TaskTypeKey, TaskTypeName) VALUES (3, 'Przelicz sygnały firmy');
INSERT INTO ORG10_TaskType (TaskTypeKey, TaskTypeName) VALUES (4, 'Poproś platformę o przypomnienie');
INSERT INTO ORG10_TaskType (TaskTypeKey, TaskTypeName) VALUES (5, 'Zbierz dane osoby (RODO)');
INSERT INTO ORG10_TaskType (TaskTypeKey, TaskTypeName) VALUES (6, 'Usuń dane osoby (RODO)');
INSERT INTO ORG10_TaskType (TaskTypeKey, TaskTypeName) VALUES (7, 'Przygotuj teczkę sprawy');
INSERT INTO ORG10_TaskStatus (TaskStatusKey, TaskStatusName) VALUES (1, 'Czeka');
INSERT INTO ORG10_TaskStatus (TaskStatusKey, TaskStatusName) VALUES (2, 'W toku');
INSERT INTO ORG10_TaskStatus (TaskStatusKey, TaskStatusName) VALUES (3, 'Wykonane');
INSERT INTO ORG10_TaskStatus (TaskStatusKey, TaskStatusName) VALUES (4, 'Błąd');
INSERT INTO ORG10_SystemAlertType (SystemAlertTypeKey, SystemAlertTypeName) VALUES (1, 'Program nie uruchomił się o czasie');
INSERT INTO ORG10_SystemAlertType (SystemAlertTypeKey, SystemAlertTypeName) VALUES (2, 'Za dużo błędów w uruchomieniu');
INSERT INTO ORG10_SystemAlertType (SystemAlertTypeKey, SystemAlertTypeName) VALUES (3, 'Kolejka zleceń rośnie');
INSERT INTO ORG10_SystemAlertType (SystemAlertTypeKey, SystemAlertTypeName) VALUES (4, 'Budżet na AI prawie wyczerpany');
INSERT INTO ORG10_AIProvider (AIProviderKey, AIProviderName) VALUES (1, 'Dostawca A (usługa w chmurze)');
INSERT INTO ORG10_AIProvider (AIProviderKey, AIProviderName) VALUES (2, 'Dostawca B (usługa w chmurze)');
INSERT INTO ORG10_AIProvider (AIProviderKey, AIProviderName) VALUES (3, 'Model uruchamiany na naszym serwerze');
INSERT INTO ORG10_AuditActionType (AuditActionTypeKey, AuditActionTypeName) VALUES (1, 'Logowanie');
INSERT INTO ORG10_AuditActionType (AuditActionTypeKey, AuditActionTypeName) VALUES (2, 'Odczyt danych osobowych');
INSERT INTO ORG10_AuditActionType (AuditActionTypeKey, AuditActionTypeName) VALUES (3, 'Zmiana danych');
INSERT INTO ORG10_AuditActionType (AuditActionTypeKey, AuditActionTypeName) VALUES (4, 'Usunięcie lub anonimizacja');
INSERT INTO ORG10_AuditActionType (AuditActionTypeKey, AuditActionTypeName) VALUES (5, 'Eksport danych');
INSERT INTO ORG10_AuditActionType (AuditActionTypeKey, AuditActionTypeName) VALUES (6, 'Zmiana uprawnień');
INSERT INTO ORG10_AuditedObjectType (AuditedObjectTypeKey, AuditedObjectTypeName, ObjectTableName) VALUES (1, 'Publikacja wyniku firmy', 'ORG08_PublishedScore');
INSERT INTO ORG10_AuditedObjectType (AuditedObjectTypeKey, AuditedObjectTypeName, ObjectTableName) VALUES (2, 'Ocena zgłoszenia', 'ORG07_ReportVerdict');
INSERT INTO ORG10_AuditedObjectType (AuditedObjectTypeKey, AuditedObjectTypeName, ObjectTableName) VALUES (3, 'Decyzja moderatora', 'ORG09_ModeratorDecision');
INSERT INTO ORG10_AuditedObjectType (AuditedObjectTypeKey, AuditedObjectTypeName, ObjectTableName) VALUES (4, 'Wniosek RODO', 'ORG09_PrivacyRequest');
INSERT INTO ORG10_AuditedObjectType (AuditedObjectTypeKey, AuditedObjectTypeName, ObjectTableName) VALUES (5, 'Wartość parametru', 'ORG10_ParameterValue');
INSERT INTO ORG10_AuditedObjectType (AuditedObjectTypeKey, AuditedObjectTypeName, ObjectTableName) VALUES (6, 'Konto użytkownika', 'ORG09_SystemUser');
COMMIT;
