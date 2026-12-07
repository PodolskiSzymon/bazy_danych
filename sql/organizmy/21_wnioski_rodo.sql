-- Organizm 21: Wnioski RODO
-- Wnioski kandydatów o dostęp do danych albo ich usunięcie: zakres, terminy, stan i to, co zrobiliśmy.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.

CREATE TABLE ORG21_PrivacyRequestType (
    PrivacyRequestTypeKey   NUMBER(2)     NOT NULL,
    PrivacyRequestTypeName  VARCHAR2(50)  NOT NULL
);

CREATE TABLE ORG21_PrivacyRequest (
    PrivacyRequestKey      NUMBER(7)  NOT NULL,
    PrivacyRequestTypeKey  NUMBER(2)  NOT NULL,
    CandidatePseudonymKey  NUMBER(9)  NOT NULL,
    ReceivedAt             TIMESTAMP  NOT NULL,
    DueDate                DATE       NOT NULL,
    ExtendedDueDate        DATE
);

CREATE TABLE ORG21_PrivacyRequestStatusChange (
    PrivacyRequestStatusChangeKey  NUMBER(7)  NOT NULL,
    PrivacyRequestKey              NUMBER(7)  NOT NULL,
    PrivacyRequestStatusKey        NUMBER(2)  NOT NULL,
    SystemUserKey                  NUMBER(7),
    ChangedAt                      TIMESTAMP  NOT NULL,
    IsCurrent                      NUMBER(1)  NOT NULL
);

CREATE TABLE ORG21_PrivacyRequestStatus (
    PrivacyRequestStatusKey   NUMBER(2)     NOT NULL,
    PrivacyRequestStatusName  VARCHAR2(30)  NOT NULL
);

CREATE TABLE ORG21_DataCategory (
    DataCategoryKey   NUMBER(2)     NOT NULL,
    DataCategoryName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG21_PrivacyRequestScope (
    PrivacyRequestScopeKey  NUMBER(7)  NOT NULL,
    PrivacyRequestKey       NUMBER(7)  NOT NULL,
    DataCategoryKey         NUMBER(2)  NOT NULL
);

CREATE TABLE ORG21_PrivacyAction (
    PrivacyActionKey        NUMBER(8)   NOT NULL,
    PrivacyRequestScopeKey  NUMBER(7)   NOT NULL,
    PrivacyActionTypeKey    NUMBER(2)   NOT NULL,
    TaskQueueItemKey        NUMBER(11),
    AffectedRowCount        NUMBER(9)   NOT NULL,
    DoneAt                  TIMESTAMP   NOT NULL
);

CREATE TABLE ORG21_PrivacyActionType (
    PrivacyActionTypeKey   NUMBER(2)     NOT NULL,
    PrivacyActionTypeName  VARCHAR2(40)  NOT NULL
);

COMMENT ON TABLE ORG21_PrivacyRequestType IS 'Rodzaj wniosku – jedno prawo z RODO.';
COMMENT ON COLUMN ORG21_PrivacyRequestType.PrivacyRequestTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG21_PrivacyRequestType.PrivacyRequestTypeName IS 'Nazwa rodzaju wniosku';

COMMENT ON TABLE ORG21_PrivacyRequest IS 'Wniosek RODO jednej osoby, przekazany przez platformę.';
COMMENT ON COLUMN ORG21_PrivacyRequest.PrivacyRequestKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG21_PrivacyRequest.PrivacyRequestTypeKey IS 'Rodzaj wniosku';
COMMENT ON COLUMN ORG21_PrivacyRequest.CandidatePseudonymKey IS 'Kto składa wniosek – znamy go tylko z pseudonimu';
COMMENT ON COLUMN ORG21_PrivacyRequest.ReceivedAt IS 'Kiedy wniosek wpłynął';
COMMENT ON COLUMN ORG21_PrivacyRequest.DueDate IS 'Termin odpowiedzi – miesiąc od wpływu';
COMMENT ON COLUMN ORG21_PrivacyRequest.ExtendedDueDate IS 'Termin przedłużony (najwyżej o dwa miesiące)';

COMMENT ON TABLE ORG21_PrivacyRequestStatusChange IS 'Stan wniosku – każda zmiana to nowy wiersz, aktualny jest jeden.';
COMMENT ON COLUMN ORG21_PrivacyRequestStatusChange.PrivacyRequestStatusChangeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG21_PrivacyRequestStatusChange.PrivacyRequestKey IS 'Wniosek';
COMMENT ON COLUMN ORG21_PrivacyRequestStatusChange.PrivacyRequestStatusKey IS 'Stan';
COMMENT ON COLUMN ORG21_PrivacyRequestStatusChange.SystemUserKey IS 'Kto zmienił stan (puste = program)';
COMMENT ON COLUMN ORG21_PrivacyRequestStatusChange.ChangedAt IS 'Kiedy';
COMMENT ON COLUMN ORG21_PrivacyRequestStatusChange.IsCurrent IS '1 = stan aktualny';

COMMENT ON TABLE ORG21_PrivacyRequestStatus IS 'Stan wniosku.';
COMMENT ON COLUMN ORG21_PrivacyRequestStatus.PrivacyRequestStatusKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG21_PrivacyRequestStatus.PrivacyRequestStatusName IS 'Nazwa stanu';

COMMENT ON TABLE ORG21_DataCategory IS 'Kategoria danych o kandydacie – na liście są tylko te, które naprawdę mamy.';
COMMENT ON COLUMN ORG21_DataCategory.DataCategoryKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG21_DataCategory.DataCategoryName IS 'Nazwa kategorii';

COMMENT ON TABLE ORG21_PrivacyRequestScope IS 'Zakres wniosku – których kategorii danych dotyczy; tabela łącząca.';
COMMENT ON COLUMN ORG21_PrivacyRequestScope.PrivacyRequestScopeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG21_PrivacyRequestScope.PrivacyRequestKey IS 'Wniosek';
COMMENT ON COLUMN ORG21_PrivacyRequestScope.DataCategoryKey IS 'Kategoria danych';

COMMENT ON TABLE ORG21_PrivacyAction IS 'Co zrobiliśmy w ramach wniosku – jeden wiersz na działanie.';
COMMENT ON COLUMN ORG21_PrivacyAction.PrivacyActionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG21_PrivacyAction.PrivacyRequestScopeKey IS 'Której kategorii z zakresu wniosku dotyczy';
COMMENT ON COLUMN ORG21_PrivacyAction.PrivacyActionTypeKey IS 'Co zrobiono';
COMMENT ON COLUMN ORG21_PrivacyAction.TaskQueueItemKey IS 'Zlecenie dla programu, który jest właścicielem danych';
COMMENT ON COLUMN ORG21_PrivacyAction.AffectedRowCount IS 'Ilu wierszy dotyczyło';
COMMENT ON COLUMN ORG21_PrivacyAction.DoneAt IS 'Kiedy zrobiono';

COMMENT ON TABLE ORG21_PrivacyActionType IS 'Rodzaj działania przy wniosku RODO.';
COMMENT ON COLUMN ORG21_PrivacyActionType.PrivacyActionTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG21_PrivacyActionType.PrivacyActionTypeName IS 'Nazwa działania';

ALTER TABLE ORG21_PrivacyRequestType ADD CONSTRAINT ORG21_PrivacyRequestType_PK PRIMARY KEY (PrivacyRequestTypeKey);
ALTER TABLE ORG21_PrivacyRequestType ADD CONSTRAINT ORG21_PrivacyRequestType_PrivacyRequestTypeName_UN UNIQUE (PrivacyRequestTypeName);
ALTER TABLE ORG21_PrivacyRequest ADD CONSTRAINT ORG21_PrivacyRequest_PK PRIMARY KEY (PrivacyRequestKey);
ALTER TABLE ORG21_PrivacyRequest ADD CONSTRAINT ORG21_PrivacyRequest_CK1 CHECK (DueDate >= TRUNC(ReceivedAt));
ALTER TABLE ORG21_PrivacyRequest ADD CONSTRAINT ORG21_PrivacyRequest_CK2 CHECK (ExtendedDueDate IS NULL OR ExtendedDueDate > DueDate);
ALTER TABLE ORG21_PrivacyRequestStatusChange ADD CONSTRAINT ORG21_PrivacyRequestStatusChange_PK PRIMARY KEY (PrivacyRequestStatusChangeKey);
ALTER TABLE ORG21_PrivacyRequestStatusChange ADD CONSTRAINT ORG21_PrivacyRequestStatusChange_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG21_PrivacyRequestStatus ADD CONSTRAINT ORG21_PrivacyRequestStatus_PK PRIMARY KEY (PrivacyRequestStatusKey);
ALTER TABLE ORG21_PrivacyRequestStatus ADD CONSTRAINT ORG21_PrivacyRequestStatus_PrivacyRequestStatusName_UN UNIQUE (PrivacyRequestStatusName);
ALTER TABLE ORG21_DataCategory ADD CONSTRAINT ORG21_DataCategory_PK PRIMARY KEY (DataCategoryKey);
ALTER TABLE ORG21_DataCategory ADD CONSTRAINT ORG21_DataCategory_DataCategoryName_UN UNIQUE (DataCategoryName);
ALTER TABLE ORG21_PrivacyRequestScope ADD CONSTRAINT ORG21_PrivacyRequestScope_PK PRIMARY KEY (PrivacyRequestScopeKey);
ALTER TABLE ORG21_PrivacyRequestScope ADD CONSTRAINT ORG21_PrivacyRequestScope_UN UNIQUE (PrivacyRequestKey, DataCategoryKey);
ALTER TABLE ORG21_PrivacyAction ADD CONSTRAINT ORG21_PrivacyAction_PK PRIMARY KEY (PrivacyActionKey);
ALTER TABLE ORG21_PrivacyAction ADD CONSTRAINT ORG21_PrivacyAction_CK1 CHECK (AffectedRowCount >= 0);
ALTER TABLE ORG21_PrivacyActionType ADD CONSTRAINT ORG21_PrivacyActionType_PK PRIMARY KEY (PrivacyActionTypeKey);
ALTER TABLE ORG21_PrivacyActionType ADD CONSTRAINT ORG21_PrivacyActionType_PrivacyActionTypeName_UN UNIQUE (PrivacyActionTypeName);

ALTER TABLE ORG21_PrivacyRequest ADD CONSTRAINT ORG21_PrivacyRequest_PrivacyRequestType_FK FOREIGN KEY (PrivacyRequestTypeKey) REFERENCES ORG21_PrivacyRequestType (PrivacyRequestTypeKey);
ALTER TABLE ORG21_PrivacyRequestStatusChange ADD CONSTRAINT ORG21_PrivacyRequestStatusChange_PrivacyRequest_FK FOREIGN KEY (PrivacyRequestKey) REFERENCES ORG21_PrivacyRequest (PrivacyRequestKey);
ALTER TABLE ORG21_PrivacyRequestStatusChange ADD CONSTRAINT ORG21_PrivacyRequestStatusChange_PrivacyRequestStatus_FK FOREIGN KEY (PrivacyRequestStatusKey) REFERENCES ORG21_PrivacyRequestStatus (PrivacyRequestStatusKey);
ALTER TABLE ORG21_PrivacyRequestScope ADD CONSTRAINT ORG21_PrivacyRequestScope_PrivacyRequest_FK FOREIGN KEY (PrivacyRequestKey) REFERENCES ORG21_PrivacyRequest (PrivacyRequestKey);
ALTER TABLE ORG21_PrivacyRequestScope ADD CONSTRAINT ORG21_PrivacyRequestScope_DataCategory_FK FOREIGN KEY (DataCategoryKey) REFERENCES ORG21_DataCategory (DataCategoryKey);
ALTER TABLE ORG21_PrivacyAction ADD CONSTRAINT ORG21_PrivacyAction_PrivacyRequestScope_FK FOREIGN KEY (PrivacyRequestScopeKey) REFERENCES ORG21_PrivacyRequestScope (PrivacyRequestScopeKey);
ALTER TABLE ORG21_PrivacyAction ADD CONSTRAINT ORG21_PrivacyAction_PrivacyActionType_FK FOREIGN KEY (PrivacyActionTypeKey) REFERENCES ORG21_PrivacyActionType (PrivacyActionTypeKey);

-- Unikalne tylko w części wierszy, np. jeden aktualny wiersz (unikalny indeks funkcyjny).
CREATE UNIQUE INDEX ORG21_PrivacyRequestStatusChange_UX ON ORG21_PrivacyRequestStatusChange (CASE WHEN IsCurrent = 1 THEN PrivacyRequestKey END);

-- Przykładowe wiersze: w słownikach to warianty, o które pytaliśmy („jakie mogą być warianty?”).
INSERT INTO ORG21_PrivacyRequestType (PrivacyRequestTypeKey, PrivacyRequestTypeName) VALUES (1, 'Dostęp do danych (art. 15)');
INSERT INTO ORG21_PrivacyRequestType (PrivacyRequestTypeKey, PrivacyRequestTypeName) VALUES (2, 'Sprostowanie danych (art. 16)');
INSERT INTO ORG21_PrivacyRequestType (PrivacyRequestTypeKey, PrivacyRequestTypeName) VALUES (3, 'Usunięcie danych (art. 17)');
INSERT INTO ORG21_PrivacyRequestType (PrivacyRequestTypeKey, PrivacyRequestTypeName) VALUES (4, 'Ograniczenie przetwarzania (art. 18)');
INSERT INTO ORG21_PrivacyRequestType (PrivacyRequestTypeKey, PrivacyRequestTypeName) VALUES (5, 'Przeniesienie danych (art. 20)');
INSERT INTO ORG21_PrivacyRequestType (PrivacyRequestTypeKey, PrivacyRequestTypeName) VALUES (6, 'Sprzeciw (art. 21)');
INSERT INTO ORG21_PrivacyRequestStatus (PrivacyRequestStatusKey, PrivacyRequestStatusName) VALUES (1, 'Przyjęty');
INSERT INTO ORG21_PrivacyRequestStatus (PrivacyRequestStatusKey, PrivacyRequestStatusName) VALUES (2, 'W realizacji');
INSERT INTO ORG21_PrivacyRequestStatus (PrivacyRequestStatusKey, PrivacyRequestStatusName) VALUES (3, 'Zrealizowany');
INSERT INTO ORG21_PrivacyRequestStatus (PrivacyRequestStatusKey, PrivacyRequestStatusName) VALUES (4, 'Odrzucony');
INSERT INTO ORG21_DataCategory (DataCategoryKey, DataCategoryName) VALUES (1, 'Pseudonim');
INSERT INTO ORG21_DataCategory (DataCategoryKey, DataCategoryName) VALUES (2, 'Aplikacje');
INSERT INTO ORG21_DataCategory (DataCategoryKey, DataCategoryName) VALUES (3, 'Zgody');
INSERT INTO ORG21_DataCategory (DataCategoryKey, DataCategoryName) VALUES (4, 'Przypomnienia');
INSERT INTO ORG21_DataCategory (DataCategoryKey, DataCategoryName) VALUES (5, 'Zgłoszenia wyniku rekrutacji');
INSERT INTO ORG21_DataCategory (DataCategoryKey, DataCategoryName) VALUES (6, 'Skrót cech urządzenia');
INSERT INTO ORG21_PrivacyActionType (PrivacyActionTypeKey, PrivacyActionTypeName) VALUES (1, 'Wydano kopię danych');
INSERT INTO ORG21_PrivacyActionType (PrivacyActionTypeKey, PrivacyActionTypeName) VALUES (2, 'Usunięto dane');
INSERT INTO ORG21_PrivacyActionType (PrivacyActionTypeKey, PrivacyActionTypeName) VALUES (3, 'Zanonimizowano dane');
INSERT INTO ORG21_PrivacyActionType (PrivacyActionTypeKey, PrivacyActionTypeName) VALUES (4, 'Poprawiono dane');
INSERT INTO ORG21_PrivacyActionType (PrivacyActionTypeKey, PrivacyActionTypeName) VALUES (5, 'Wstrzymano przetwarzanie');
COMMIT;
