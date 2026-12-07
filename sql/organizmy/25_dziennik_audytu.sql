-- Organizm 25: Dziennik audytu
-- Kto (człowiek albo program), kiedy i na czym coś zrobił – dziennik, którego nikt nie poprawia.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.

CREATE TABLE ORG25_AuditActionType (
    AuditActionTypeKey   NUMBER(2)     NOT NULL,
    AuditActionTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG25_AuditedObjectType (
    AuditedObjectTypeKey   NUMBER(2)      NOT NULL,
    AuditedObjectTypeName  VARCHAR2(40)   NOT NULL,
    ObjectTableName        VARCHAR2(128)  NOT NULL
);

CREATE TABLE ORG25_UserSession (
    UserSessionKey  NUMBER(9)     NOT NULL,
    SystemUserKey   NUMBER(7)     NOT NULL,
    StartedAt       TIMESTAMP     NOT NULL,
    EndedAt         TIMESTAMP,
    IsSuccessful    NUMBER(1)     NOT NULL,
    ClientHash      VARCHAR2(64)  NOT NULL
);

CREATE TABLE ORG25_AuditEntry (
    AuditEntryKey         NUMBER(12)      NOT NULL,
    OccurredAt            TIMESTAMP       NOT NULL,
    AuditActionTypeKey    NUMBER(2)       NOT NULL,
    UserSessionKey        NUMBER(9),
    SystemProgramKey      NUMBER(2),
    AuditedObjectTypeKey  NUMBER(2),
    ObjectKey             NUMBER(12),
    ChangeDescription     VARCHAR2(1000)
);

COMMENT ON TABLE ORG25_AuditActionType IS 'Rodzaj działania zapisanego w dzienniku.';
COMMENT ON COLUMN ORG25_AuditActionType.AuditActionTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG25_AuditActionType.AuditActionTypeName IS 'Nazwa rodzaju działania';

COMMENT ON TABLE ORG25_AuditedObjectType IS 'Rodzaj obiektu, którego dotyczy wpis, i tabela, w której leży.';
COMMENT ON COLUMN ORG25_AuditedObjectType.AuditedObjectTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG25_AuditedObjectType.AuditedObjectTypeName IS 'Nazwa rodzaju obiektu';
COMMENT ON COLUMN ORG25_AuditedObjectType.ObjectTableName IS 'Tabela, w której leży obiekt';

COMMENT ON TABLE ORG25_UserSession IS 'Sesja logowania – także nieudana próba (flaga 0).';
COMMENT ON COLUMN ORG25_UserSession.UserSessionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG25_UserSession.SystemUserKey IS 'Kto się logował';
COMMENT ON COLUMN ORG25_UserSession.StartedAt IS 'Początek';
COMMENT ON COLUMN ORG25_UserSession.EndedAt IS 'Koniec (puste = trwa)';
COMMENT ON COLUMN ORG25_UserSession.IsSuccessful IS '1 = zalogowano, 0 = nieudana próba';
COMMENT ON COLUMN ORG25_UserSession.ClientHash IS 'Skrót przeglądarki i adresu IP – samego adresu nie zapisujemy';

COMMENT ON TABLE ORG25_AuditEntry IS 'Wpis w dzienniku audytu – tylko dopisujemy, nikt go nie poprawia.';
COMMENT ON COLUMN ORG25_AuditEntry.AuditEntryKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG25_AuditEntry.OccurredAt IS 'Kiedy';
COMMENT ON COLUMN ORG25_AuditEntry.AuditActionTypeKey IS 'Rodzaj działania';
COMMENT ON COLUMN ORG25_AuditEntry.UserSessionKey IS 'Sesja człowieka, który to zrobił';
COMMENT ON COLUMN ORG25_AuditEntry.SystemProgramKey IS 'Program, który to zrobił';
COMMENT ON COLUMN ORG25_AuditEntry.AuditedObjectTypeKey IS 'Rodzaj obiektu';
COMMENT ON COLUMN ORG25_AuditEntry.ObjectKey IS 'Numer wiersza obiektu (bez klucza obcego)';
COMMENT ON COLUMN ORG25_AuditEntry.ChangeDescription IS 'Co zrobiono, np. „ocena zgłoszenia: Odrzucone”';

ALTER TABLE ORG25_AuditActionType ADD CONSTRAINT ORG25_AuditActionType_PK PRIMARY KEY (AuditActionTypeKey);
ALTER TABLE ORG25_AuditActionType ADD CONSTRAINT ORG25_AuditActionType_AuditActionTypeName_UN UNIQUE (AuditActionTypeName);
ALTER TABLE ORG25_AuditedObjectType ADD CONSTRAINT ORG25_AuditedObjectType_PK PRIMARY KEY (AuditedObjectTypeKey);
ALTER TABLE ORG25_AuditedObjectType ADD CONSTRAINT ORG25_AuditedObjectType_AuditedObjectTypeName_UN UNIQUE (AuditedObjectTypeName);
ALTER TABLE ORG25_UserSession ADD CONSTRAINT ORG25_UserSession_PK PRIMARY KEY (UserSessionKey);
ALTER TABLE ORG25_UserSession ADD CONSTRAINT ORG25_UserSession_IsSuccessful_CK CHECK (IsSuccessful IN (0, 1));
ALTER TABLE ORG25_UserSession ADD CONSTRAINT ORG25_UserSession_CK1 CHECK (EndedAt IS NULL OR EndedAt >= StartedAt);
ALTER TABLE ORG25_AuditEntry ADD CONSTRAINT ORG25_AuditEntry_PK PRIMARY KEY (AuditEntryKey);
ALTER TABLE ORG25_AuditEntry ADD CONSTRAINT ORG25_AuditEntry_CK1 CHECK (NVL2(UserSessionKey, 1, 0) + NVL2(SystemProgramKey, 1, 0) = 1);
ALTER TABLE ORG25_AuditEntry ADD CONSTRAINT ORG25_AuditEntry_CK2 CHECK ((AuditedObjectTypeKey IS NULL AND ObjectKey IS NULL) OR (AuditedObjectTypeKey IS NOT NULL AND ObjectKey IS NOT NULL));

ALTER TABLE ORG25_AuditEntry ADD CONSTRAINT ORG25_AuditEntry_AuditActionType_FK FOREIGN KEY (AuditActionTypeKey) REFERENCES ORG25_AuditActionType (AuditActionTypeKey);
ALTER TABLE ORG25_AuditEntry ADD CONSTRAINT ORG25_AuditEntry_UserSession_FK FOREIGN KEY (UserSessionKey) REFERENCES ORG25_UserSession (UserSessionKey);
ALTER TABLE ORG25_AuditEntry ADD CONSTRAINT ORG25_AuditEntry_AuditedObjectType_FK FOREIGN KEY (AuditedObjectTypeKey) REFERENCES ORG25_AuditedObjectType (AuditedObjectTypeKey);

-- Przykładowe wiersze: w słownikach to warianty, o które pytaliśmy („jakie mogą być warianty?”).
INSERT INTO ORG25_AuditActionType (AuditActionTypeKey, AuditActionTypeName) VALUES (1, 'Logowanie');
INSERT INTO ORG25_AuditActionType (AuditActionTypeKey, AuditActionTypeName) VALUES (2, 'Odczyt danych osobowych');
INSERT INTO ORG25_AuditActionType (AuditActionTypeKey, AuditActionTypeName) VALUES (3, 'Zmiana danych');
INSERT INTO ORG25_AuditActionType (AuditActionTypeKey, AuditActionTypeName) VALUES (4, 'Usunięcie lub anonimizacja');
INSERT INTO ORG25_AuditActionType (AuditActionTypeKey, AuditActionTypeName) VALUES (5, 'Eksport danych');
INSERT INTO ORG25_AuditActionType (AuditActionTypeKey, AuditActionTypeName) VALUES (6, 'Zmiana uprawnień');
INSERT INTO ORG25_AuditedObjectType (AuditedObjectTypeKey, AuditedObjectTypeName, ObjectTableName) VALUES (1, 'Publikacja wyniku firmy', 'ORG18_PublishedScore');
INSERT INTO ORG25_AuditedObjectType (AuditedObjectTypeKey, AuditedObjectTypeName, ObjectTableName) VALUES (2, 'Ocena zgłoszenia', 'ORG15_ReportVerdict');
INSERT INTO ORG25_AuditedObjectType (AuditedObjectTypeKey, AuditedObjectTypeName, ObjectTableName) VALUES (3, 'Decyzja moderatora', 'ORG20_ModeratorDecision');
INSERT INTO ORG25_AuditedObjectType (AuditedObjectTypeKey, AuditedObjectTypeName, ObjectTableName) VALUES (4, 'Wniosek RODO', 'ORG21_PrivacyRequest');
INSERT INTO ORG25_AuditedObjectType (AuditedObjectTypeKey, AuditedObjectTypeName, ObjectTableName) VALUES (5, 'Wartość parametru', 'ORG23_ParameterValue');
INSERT INTO ORG25_AuditedObjectType (AuditedObjectTypeKey, AuditedObjectTypeName, ObjectTableName) VALUES (6, 'Konto użytkownika', 'ORG19_SystemUser');
COMMIT;
