-- Organizm 2: Odbiór danych i konto firmy
-- Każda dostawa danych z surowymi rekordami i błędami oraz konto firmy na platformie z historią jego danych.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.

CREATE TABLE ORG02_DeliveryMode (
    DeliveryModeKey   NUMBER(2)     NOT NULL,
    DeliveryModeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG02_DeliveryStatus (
    DeliveryStatusKey   NUMBER(2)     NOT NULL,
    DeliveryStatusName  VARCHAR2(30)  NOT NULL
);

CREATE TABLE ORG02_DataDelivery (
    DataDeliveryKey    NUMBER(10)  NOT NULL,
    APIEndpointKey     NUMBER(6)   NOT NULL,
    APIEnvironmentKey  NUMBER(5)   NOT NULL,
    DeliveryModeKey    NUMBER(2)   NOT NULL,
    DeliveryStatusKey  NUMBER(2)   NOT NULL,
    StartedAt          TIMESTAMP   NOT NULL,
    FinishedAt         TIMESTAMP,
    RecordsReceived    NUMBER(7),
    RecordsAccepted    NUMBER(7)
);

CREATE TABLE ORG02_RawRecord (
    RawRecordKey      NUMBER(12)     NOT NULL,
    DataDeliveryKey   NUMBER(10)     NOT NULL,
    ExternalRecordId  VARCHAR2(100)  NOT NULL,
    RecordPayload     CLOB           NOT NULL,
    PayloadHash       VARCHAR2(64)   NOT NULL,
    ReceivedAt        TIMESTAMP      NOT NULL
);

CREATE TABLE ORG02_DeliveryError (
    DeliveryErrorKey  NUMBER(10)     NOT NULL,
    DataDeliveryKey   NUMBER(10)     NOT NULL,
    RawRecordKey      NUMBER(12),
    ErrorTypeKey      NUMBER(2)      NOT NULL,
    ErrorMessage      VARCHAR2(400),
    OccurredAt        TIMESTAMP      NOT NULL
);

CREATE TABLE ORG02_ErrorType (
    ErrorTypeKey   NUMBER(2)     NOT NULL,
    ErrorTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG02_AccountType (
    AccountTypeKey   NUMBER(2)     NOT NULL,
    AccountTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG02_AccountStatus (
    AccountStatusKey   NUMBER(2)     NOT NULL,
    AccountStatusName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG02_EmployerAccount (
    EmployerAccountKey  NUMBER(7)     NOT NULL,
    SourcePlatformKey   NUMBER(4)     NOT NULL,
    EmployerKey         NUMBER(7),
    ExternalAccountId   VARCHAR2(50)  NOT NULL,
    AccountTypeKey      NUMBER(2)     NOT NULL,
    FirstSeenAt         TIMESTAMP     NOT NULL
);

CREATE TABLE ORG02_EmployerAccountVersion (
    EmployerAccountVersionKey  NUMBER(8)      NOT NULL,
    EmployerAccountKey         NUMBER(7)      NOT NULL,
    AccountName                VARCHAR2(200)  NOT NULL,
    DeclaredNIP                VARCHAR2(10),
    WebsiteURL                 VARCHAR2(200),
    AccountStatusKey           NUMBER(2)      NOT NULL,
    IsVerifiedByPlatform       NUMBER(1)      NOT NULL,
    ValidFrom                  TIMESTAMP      NOT NULL,
    ValidTo                    TIMESTAMP,
    IsCurrent                  NUMBER(1)      NOT NULL,
    RawRecordKey               NUMBER(12)
);

COMMENT ON TABLE ORG02_DeliveryMode IS 'Sposób, w jaki dane do nas trafiły.';
COMMENT ON COLUMN ORG02_DeliveryMode.DeliveryModeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG02_DeliveryMode.DeliveryModeName IS 'Nazwa sposobu dostawy';

COMMENT ON TABLE ORG02_DeliveryStatus IS 'Wynik dostawy.';
COMMENT ON COLUMN ORG02_DeliveryStatus.DeliveryStatusKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG02_DeliveryStatus.DeliveryStatusName IS 'Nazwa wyniku';

COMMENT ON TABLE ORG02_DataDelivery IS 'Jedna dostawa danych jednym endpointem.';
COMMENT ON COLUMN ORG02_DataDelivery.DataDeliveryKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG02_DataDelivery.APIEndpointKey IS 'Którym endpointem przyszły dane';
COMMENT ON COLUMN ORG02_DataDelivery.APIEnvironmentKey IS 'Którym środowiskiem (testowym czy produkcyjnym) pobraliśmy dane';
COMMENT ON COLUMN ORG02_DataDelivery.DeliveryModeKey IS 'Sposób dostawy';
COMMENT ON COLUMN ORG02_DataDelivery.DeliveryStatusKey IS 'Wynik dostawy';
COMMENT ON COLUMN ORG02_DataDelivery.StartedAt IS 'Początek';
COMMENT ON COLUMN ORG02_DataDelivery.FinishedAt IS 'Koniec';
COMMENT ON COLUMN ORG02_DataDelivery.RecordsReceived IS 'Ile rekordów przyszło';
COMMENT ON COLUMN ORG02_DataDelivery.RecordsAccepted IS 'Ile rekordów przyjęliśmy';

COMMENT ON TABLE ORG02_RawRecord IS 'Rekord dokładnie w takiej postaci, w jakiej przyszedł od platformy.';
COMMENT ON COLUMN ORG02_RawRecord.RawRecordKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG02_RawRecord.DataDeliveryKey IS 'Dostawa';
COMMENT ON COLUMN ORG02_RawRecord.ExternalRecordId IS 'Numer rekordu u platformy';
COMMENT ON COLUMN ORG02_RawRecord.RecordPayload IS 'Treść rekordu bez zmian (np. JSON)';
COMMENT ON COLUMN ORG02_RawRecord.PayloadHash IS 'Skrót SHA-256 treści – do wykrywania duplikatów';
COMMENT ON COLUMN ORG02_RawRecord.ReceivedAt IS 'Kiedy rekord przyszedł';

COMMENT ON TABLE ORG02_DeliveryError IS 'Błąd dostawy albo pojedynczego rekordu.';
COMMENT ON COLUMN ORG02_DeliveryError.DeliveryErrorKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG02_DeliveryError.DataDeliveryKey IS 'Dostawa';
COMMENT ON COLUMN ORG02_DeliveryError.RawRecordKey IS 'Którego rekordu dotyczy (puste = całej dostawy)';
COMMENT ON COLUMN ORG02_DeliveryError.ErrorTypeKey IS 'Rodzaj błędu';
COMMENT ON COLUMN ORG02_DeliveryError.ErrorMessage IS 'Treść błędu';
COMMENT ON COLUMN ORG02_DeliveryError.OccurredAt IS 'Kiedy wystąpił';

COMMENT ON TABLE ORG02_ErrorType IS 'Rodzaj błędu przy odbiorze danych.';
COMMENT ON COLUMN ORG02_ErrorType.ErrorTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG02_ErrorType.ErrorTypeName IS 'Nazwa rodzaju błędu';

COMMENT ON TABLE ORG02_AccountType IS 'Kto prowadzi konto.';
COMMENT ON COLUMN ORG02_AccountType.AccountTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG02_AccountType.AccountTypeName IS 'Nazwa rodzaju konta';

COMMENT ON TABLE ORG02_AccountStatus IS 'Stan konta na platformie.';
COMMENT ON COLUMN ORG02_AccountStatus.AccountStatusKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG02_AccountStatus.AccountStatusName IS 'Nazwa stanu';

COMMENT ON TABLE ORG02_EmployerAccount IS 'Konto firmy na jednej platformie – łączy firmę z platformą.';
COMMENT ON COLUMN ORG02_EmployerAccount.EmployerAccountKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG02_EmployerAccount.SourcePlatformKey IS 'Platforma';
COMMENT ON COLUMN ORG02_EmployerAccount.EmployerKey IS 'Firma, do której należy konto – aktualne powiązanie (dowody i historia: AccountEmployerLink); puste, dopóki nie ustalimy firmy';
COMMENT ON COLUMN ORG02_EmployerAccount.ExternalAccountId IS 'Numer konta w serwisie';
COMMENT ON COLUMN ORG02_EmployerAccount.AccountTypeKey IS 'Kto prowadzi konto';
COMMENT ON COLUMN ORG02_EmployerAccount.FirstSeenAt IS 'Kiedy pierwszy raz dostaliśmy to konto';

COMMENT ON TABLE ORG02_EmployerAccountVersion IS 'Wersja danych konta – każda zmiana to nowy wiersz, aktualny jest jeden.';
COMMENT ON COLUMN ORG02_EmployerAccountVersion.EmployerAccountVersionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG02_EmployerAccountVersion.EmployerAccountKey IS 'Konto';
COMMENT ON COLUMN ORG02_EmployerAccountVersion.AccountName IS 'Nazwa konta';
COMMENT ON COLUMN ORG02_EmployerAccountVersion.DeclaredNIP IS 'NIP wpisany przez właściciela konta (niesprawdzony)';
COMMENT ON COLUMN ORG02_EmployerAccountVersion.WebsiteURL IS 'Strona www podana w koncie';
COMMENT ON COLUMN ORG02_EmployerAccountVersion.AccountStatusKey IS 'Stan konta w tej wersji';
COMMENT ON COLUMN ORG02_EmployerAccountVersion.IsVerifiedByPlatform IS '1 = platforma sama sprawdziła firmę';
COMMENT ON COLUMN ORG02_EmployerAccountVersion.ValidFrom IS 'Od kiedy dane są takie';
COMMENT ON COLUMN ORG02_EmployerAccountVersion.ValidTo IS 'Do kiedy (puste = wersja aktualna)';
COMMENT ON COLUMN ORG02_EmployerAccountVersion.IsCurrent IS '1 = wersja aktualna';
COMMENT ON COLUMN ORG02_EmployerAccountVersion.RawRecordKey IS 'Rekord, z którego pochodzi ta wersja';

ALTER TABLE ORG02_DeliveryMode ADD CONSTRAINT ORG02_DeliveryMode_PK PRIMARY KEY (DeliveryModeKey);
ALTER TABLE ORG02_DeliveryMode ADD CONSTRAINT ORG02_DeliveryMode_DeliveryModeName_UN UNIQUE (DeliveryModeName);
ALTER TABLE ORG02_DeliveryStatus ADD CONSTRAINT ORG02_DeliveryStatus_PK PRIMARY KEY (DeliveryStatusKey);
ALTER TABLE ORG02_DeliveryStatus ADD CONSTRAINT ORG02_DeliveryStatus_DeliveryStatusName_UN UNIQUE (DeliveryStatusName);
ALTER TABLE ORG02_DataDelivery ADD CONSTRAINT ORG02_DataDelivery_PK PRIMARY KEY (DataDeliveryKey);
ALTER TABLE ORG02_DataDelivery ADD CONSTRAINT ORG02_DataDelivery_CK1 CHECK (RecordsAccepted <= RecordsReceived);
ALTER TABLE ORG02_DataDelivery ADD CONSTRAINT ORG02_DataDelivery_CK2 CHECK (FinishedAt IS NULL OR FinishedAt >= StartedAt);
ALTER TABLE ORG02_RawRecord ADD CONSTRAINT ORG02_RawRecord_PK PRIMARY KEY (RawRecordKey);
ALTER TABLE ORG02_DeliveryError ADD CONSTRAINT ORG02_DeliveryError_PK PRIMARY KEY (DeliveryErrorKey);
ALTER TABLE ORG02_ErrorType ADD CONSTRAINT ORG02_ErrorType_PK PRIMARY KEY (ErrorTypeKey);
ALTER TABLE ORG02_ErrorType ADD CONSTRAINT ORG02_ErrorType_ErrorTypeName_UN UNIQUE (ErrorTypeName);
ALTER TABLE ORG02_AccountType ADD CONSTRAINT ORG02_AccountType_PK PRIMARY KEY (AccountTypeKey);
ALTER TABLE ORG02_AccountType ADD CONSTRAINT ORG02_AccountType_AccountTypeName_UN UNIQUE (AccountTypeName);
ALTER TABLE ORG02_AccountStatus ADD CONSTRAINT ORG02_AccountStatus_PK PRIMARY KEY (AccountStatusKey);
ALTER TABLE ORG02_AccountStatus ADD CONSTRAINT ORG02_AccountStatus_AccountStatusName_UN UNIQUE (AccountStatusName);
ALTER TABLE ORG02_EmployerAccount ADD CONSTRAINT ORG02_EmployerAccount_PK PRIMARY KEY (EmployerAccountKey);
ALTER TABLE ORG02_EmployerAccount ADD CONSTRAINT ORG02_EmployerAccount_UN UNIQUE (SourcePlatformKey, ExternalAccountId);
ALTER TABLE ORG02_EmployerAccountVersion ADD CONSTRAINT ORG02_EmployerAccountVersion_PK PRIMARY KEY (EmployerAccountVersionKey);
ALTER TABLE ORG02_EmployerAccountVersion ADD CONSTRAINT ORG02_EmployerAccountVersion_IsVerifiedByPlatform_CK CHECK (IsVerifiedByPlatform IN (0, 1));
ALTER TABLE ORG02_EmployerAccountVersion ADD CONSTRAINT ORG02_EmployerAccountVersion_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG02_EmployerAccountVersion ADD CONSTRAINT ORG02_EmployerAccountVersion_CK1 CHECK (ValidTo IS NULL OR ValidTo > ValidFrom);
ALTER TABLE ORG02_EmployerAccountVersion ADD CONSTRAINT ORG02_EmployerAccountVersion_CK2 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);

ALTER TABLE ORG02_DataDelivery ADD CONSTRAINT ORG02_DataDelivery_DeliveryMode_FK FOREIGN KEY (DeliveryModeKey) REFERENCES ORG02_DeliveryMode (DeliveryModeKey);
ALTER TABLE ORG02_DataDelivery ADD CONSTRAINT ORG02_DataDelivery_DeliveryStatus_FK FOREIGN KEY (DeliveryStatusKey) REFERENCES ORG02_DeliveryStatus (DeliveryStatusKey);
ALTER TABLE ORG02_RawRecord ADD CONSTRAINT ORG02_RawRecord_DataDelivery_FK FOREIGN KEY (DataDeliveryKey) REFERENCES ORG02_DataDelivery (DataDeliveryKey);
ALTER TABLE ORG02_DeliveryError ADD CONSTRAINT ORG02_DeliveryError_DataDelivery_FK FOREIGN KEY (DataDeliveryKey) REFERENCES ORG02_DataDelivery (DataDeliveryKey);
ALTER TABLE ORG02_DeliveryError ADD CONSTRAINT ORG02_DeliveryError_RawRecord_FK FOREIGN KEY (RawRecordKey) REFERENCES ORG02_RawRecord (RawRecordKey);
ALTER TABLE ORG02_DeliveryError ADD CONSTRAINT ORG02_DeliveryError_ErrorType_FK FOREIGN KEY (ErrorTypeKey) REFERENCES ORG02_ErrorType (ErrorTypeKey);
ALTER TABLE ORG02_EmployerAccount ADD CONSTRAINT ORG02_EmployerAccount_AccountType_FK FOREIGN KEY (AccountTypeKey) REFERENCES ORG02_AccountType (AccountTypeKey);
ALTER TABLE ORG02_EmployerAccountVersion ADD CONSTRAINT ORG02_EmployerAccountVersion_EmployerAccount_FK FOREIGN KEY (EmployerAccountKey) REFERENCES ORG02_EmployerAccount (EmployerAccountKey);
ALTER TABLE ORG02_EmployerAccountVersion ADD CONSTRAINT ORG02_EmployerAccountVersion_AccountStatus_FK FOREIGN KEY (AccountStatusKey) REFERENCES ORG02_AccountStatus (AccountStatusKey);
ALTER TABLE ORG02_EmployerAccountVersion ADD CONSTRAINT ORG02_EmployerAccountVersion_RawRecord_FK FOREIGN KEY (RawRecordKey) REFERENCES ORG02_RawRecord (RawRecordKey);

-- Unikalne tylko w części wierszy, np. jeden aktualny wiersz (unikalny indeks funkcyjny).
CREATE UNIQUE INDEX ORG02_EmployerAccountVersion_UX ON ORG02_EmployerAccountVersion (CASE WHEN IsCurrent = 1 THEN EmployerAccountKey END);

-- Przykładowe wiersze: w słownikach to warianty, o które pytaliśmy („jakie mogą być warianty?”).
INSERT INTO ORG02_DeliveryMode (DeliveryModeKey, DeliveryModeName) VALUES (1, 'Pobranie według harmonogramu');
INSERT INTO ORG02_DeliveryMode (DeliveryModeKey, DeliveryModeName) VALUES (2, 'Powiadomienie od platformy (webhook)');
INSERT INTO ORG02_DeliveryMode (DeliveryModeKey, DeliveryModeName) VALUES (3, 'Plik z eksportem');
INSERT INTO ORG02_DeliveryMode (DeliveryModeKey, DeliveryModeName) VALUES (4, 'Ręczne doładowanie historii');
INSERT INTO ORG02_DeliveryStatus (DeliveryStatusKey, DeliveryStatusName) VALUES (1, 'W toku');
INSERT INTO ORG02_DeliveryStatus (DeliveryStatusKey, DeliveryStatusName) VALUES (2, 'Zakończona');
INSERT INTO ORG02_DeliveryStatus (DeliveryStatusKey, DeliveryStatusName) VALUES (3, 'Zakończona częściowo');
INSERT INTO ORG02_DeliveryStatus (DeliveryStatusKey, DeliveryStatusName) VALUES (4, 'Nieudana');
INSERT INTO ORG02_ErrorType (ErrorTypeKey, ErrorTypeName) VALUES (1, 'Brak wymaganego pola');
INSERT INTO ORG02_ErrorType (ErrorTypeKey, ErrorTypeName) VALUES (2, 'Zły format danych');
INSERT INTO ORG02_ErrorType (ErrorTypeKey, ErrorTypeName) VALUES (3, 'Odrzucony klucz API');
INSERT INTO ORG02_ErrorType (ErrorTypeKey, ErrorTypeName) VALUES (4, 'Przekroczony limit zapytań');
INSERT INTO ORG02_ErrorType (ErrorTypeKey, ErrorTypeName) VALUES (5, 'Brak odpowiedzi platformy');
INSERT INTO ORG02_ErrorType (ErrorTypeKey, ErrorTypeName) VALUES (6, 'Nieznana wersja API');
INSERT INTO ORG02_AccountType (AccountTypeKey, AccountTypeName) VALUES (1, 'Firma');
INSERT INTO ORG02_AccountType (AccountTypeKey, AccountTypeName) VALUES (2, 'Agencja rekrutacyjna');
INSERT INTO ORG02_AccountType (AccountTypeKey, AccountTypeName) VALUES (3, 'Osoba prywatna');
INSERT INTO ORG02_AccountType (AccountTypeKey, AccountTypeName) VALUES (4, 'Instytucja publiczna');
INSERT INTO ORG02_AccountStatus (AccountStatusKey, AccountStatusName) VALUES (1, 'Aktywne');
INSERT INTO ORG02_AccountStatus (AccountStatusKey, AccountStatusName) VALUES (2, 'Zawieszone przez platformę');
INSERT INTO ORG02_AccountStatus (AccountStatusKey, AccountStatusName) VALUES (3, 'Usunięte');
COMMIT;
