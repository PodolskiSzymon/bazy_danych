-- Organizm 7: Weryfikacja zgłoszeń i nadużycia
-- Cztery sprawdzenia każdego zgłoszenia, ocena z wagą i wykrywanie fal fałszywych zgłoszeń.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.

CREATE TABLE ORG07_CheckType (
    CheckTypeKey   NUMBER(2)     NOT NULL,
    CheckTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG07_VerdictDecision (
    VerdictDecisionKey   NUMBER(1)     NOT NULL,
    VerdictDecisionName  VARCHAR2(20)  NOT NULL
);

CREATE TABLE ORG07_ReportCheck (
    ReportCheckKey        NUMBER(10)     NOT NULL,
    RecruitmentReportKey  NUMBER(9)      NOT NULL,
    CheckTypeKey          NUMBER(2)      NOT NULL,
    CheckResultKey        NUMBER(1)      NOT NULL,
    CheckedAt             TIMESTAMP      NOT NULL,
    CheckDetails          VARCHAR2(400)
);

CREATE TABLE ORG07_ReportVerdict (
    ReportVerdictKey      NUMBER(10)   NOT NULL,
    RecruitmentReportKey  NUMBER(9)    NOT NULL,
    VerdictDecisionKey    NUMBER(1)    NOT NULL,
    VerdictRuleSetKey     NUMBER(3)    NOT NULL,
    ReportWeight          NUMBER(3,2)  NOT NULL,
    DecidedAt             TIMESTAMP    NOT NULL,
    IsCurrent             NUMBER(1)    NOT NULL,
    AppUserKey            NUMBER(8)
);

CREATE TABLE ORG07_VerdictRuleSet (
    VerdictRuleSetKey  NUMBER(3)      NOT NULL,
    VersionLabel       VARCHAR2(20)   NOT NULL,
    RuleDescription    VARCHAR2(300)  NOT NULL,
    ValidFrom          DATE           NOT NULL,
    ValidTo            DATE,
    IsCurrent          NUMBER(1)      NOT NULL
);

CREATE TABLE ORG07_CheckResult (
    CheckResultKey   NUMBER(1)     NOT NULL,
    CheckResultName  VARCHAR2(30)  NOT NULL
);

CREATE TABLE ORG07_ReportDevice (
    ReportDeviceKey       NUMBER(9)  NOT NULL,
    RecruitmentReportKey  NUMBER(9)  NOT NULL,
    DeviceFingerprintKey  NUMBER(9)  NOT NULL
);

CREATE TABLE ORG07_DeviceFingerprint (
    DeviceFingerprintKey  NUMBER(9)     NOT NULL,
    FingerprintHash       VARCHAR2(64)  NOT NULL,
    FirstSeenAt           TIMESTAMP     NOT NULL,
    ExpiresAt             DATE          NOT NULL
);

CREATE TABLE ORG07_AlertType (
    AlertTypeKey   NUMBER(2)     NOT NULL,
    AlertTypeName  VARCHAR2(50)  NOT NULL
);

CREATE TABLE ORG07_AlertStatus (
    AlertStatusKey   NUMBER(2)     NOT NULL,
    AlertStatusName  VARCHAR2(30)  NOT NULL
);

CREATE TABLE ORG07_AbuseAlert (
    AbuseAlertKey  NUMBER(7)  NOT NULL,
    EmployerKey    NUMBER(7)  NOT NULL,
    AlertTypeKey   NUMBER(2)  NOT NULL,
    WindowStart    TIMESTAMP  NOT NULL,
    WindowEnd      TIMESTAMP  NOT NULL,
    DetectedAt     TIMESTAMP  NOT NULL,
    ReportCount    NUMBER(6)  NOT NULL
);

CREATE TABLE ORG07_AlertStatusChange (
    AlertStatusChangeKey  NUMBER(7)      NOT NULL,
    AbuseAlertKey         NUMBER(7)      NOT NULL,
    AlertStatusKey        NUMBER(2)      NOT NULL,
    ChangedAt             TIMESTAMP      NOT NULL,
    ChangeComment         VARCHAR2(300),
    AppUserKey            NUMBER(8),
    IsCurrent             NUMBER(1)      NOT NULL
);

CREATE TABLE ORG07_AlertReport (
    AlertReportKey        NUMBER(8)  NOT NULL,
    AbuseAlertKey         NUMBER(7)  NOT NULL,
    RecruitmentReportKey  NUMBER(9)  NOT NULL
);

COMMENT ON TABLE ORG07_CheckType IS 'Rodzaj sprawdzenia.';
COMMENT ON COLUMN ORG07_CheckType.CheckTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG07_CheckType.CheckTypeName IS 'Nazwa sprawdzenia';

COMMENT ON TABLE ORG07_VerdictDecision IS 'Decyzja o zgłoszeniu.';
COMMENT ON COLUMN ORG07_VerdictDecision.VerdictDecisionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG07_VerdictDecision.VerdictDecisionName IS 'Nazwa decyzji';

COMMENT ON TABLE ORG07_ReportCheck IS 'Wynik jednego sprawdzenia jednego zgłoszenia.';
COMMENT ON COLUMN ORG07_ReportCheck.ReportCheckKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG07_ReportCheck.RecruitmentReportKey IS 'Zgłoszenie';
COMMENT ON COLUMN ORG07_ReportCheck.CheckTypeKey IS 'Rodzaj sprawdzenia';
COMMENT ON COLUMN ORG07_ReportCheck.CheckResultKey IS 'Wynik';
COMMENT ON COLUMN ORG07_ReportCheck.CheckedAt IS 'Kiedy sprawdzono';
COMMENT ON COLUMN ORG07_ReportCheck.CheckDetails IS 'Szczegóły, np. „aplikacja 34 dni temu”';

COMMENT ON TABLE ORG07_ReportVerdict IS 'Ocena zgłoszenia – każda ponowna ocena to nowy wiersz, aktualna jest jedna.';
COMMENT ON COLUMN ORG07_ReportVerdict.ReportVerdictKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG07_ReportVerdict.RecruitmentReportKey IS 'Zgłoszenie';
COMMENT ON COLUMN ORG07_ReportVerdict.VerdictDecisionKey IS 'Decyzja';
COMMENT ON COLUMN ORG07_ReportVerdict.VerdictRuleSetKey IS 'Według której wersji reguł';
COMMENT ON COLUMN ORG07_ReportVerdict.ReportWeight IS 'Waga od 0 do 1';
COMMENT ON COLUMN ORG07_ReportVerdict.DecidedAt IS 'Kiedy oceniono';
COMMENT ON COLUMN ORG07_ReportVerdict.IsCurrent IS '1 = ocena aktualna';
COMMENT ON COLUMN ORG07_ReportVerdict.AppUserKey IS 'Kto ocenił (puste = program)';

COMMENT ON TABLE ORG07_VerdictRuleSet IS 'Wersja reguł oceny zgłoszeń – wybierana z listy; aktualna jest jedna.';
COMMENT ON COLUMN ORG07_VerdictRuleSet.VerdictRuleSetKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG07_VerdictRuleSet.VersionLabel IS 'Wersja, np. 1.0';
COMMENT ON COLUMN ORG07_VerdictRuleSet.RuleDescription IS 'Co mówią reguły';
COMMENT ON COLUMN ORG07_VerdictRuleSet.ValidFrom IS 'Od kiedy obowiązują';
COMMENT ON COLUMN ORG07_VerdictRuleSet.ValidTo IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG07_VerdictRuleSet.IsCurrent IS '1 = reguły używane teraz';

COMMENT ON TABLE ORG07_CheckResult IS 'Wynik sprawdzenia.';
COMMENT ON COLUMN ORG07_CheckResult.CheckResultKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG07_CheckResult.CheckResultName IS 'Nazwa wyniku';

COMMENT ON TABLE ORG07_ReportDevice IS 'Urządzenie, z którego wysłano zgłoszenie – tabela łącząca.';
COMMENT ON COLUMN ORG07_ReportDevice.ReportDeviceKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG07_ReportDevice.RecruitmentReportKey IS 'Zgłoszenie';
COMMENT ON COLUMN ORG07_ReportDevice.DeviceFingerprintKey IS 'Urządzenie';

COMMENT ON TABLE ORG07_DeviceFingerprint IS 'Urządzenie zapisane tylko jako skrót cech.';
COMMENT ON COLUMN ORG07_DeviceFingerprint.DeviceFingerprintKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG07_DeviceFingerprint.FingerprintHash IS 'Skrót cech urządzenia (bez samych cech)';
COMMENT ON COLUMN ORG07_DeviceFingerprint.FirstSeenAt IS 'Kiedy pierwszy raz';
COMMENT ON COLUMN ORG07_DeviceFingerprint.ExpiresAt IS 'Kiedy usunąć – dane osobowe trzymamy krótko';

COMMENT ON TABLE ORG07_AlertType IS 'Rodzaj podejrzanego wzorca.';
COMMENT ON COLUMN ORG07_AlertType.AlertTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG07_AlertType.AlertTypeName IS 'Nazwa wzorca';

COMMENT ON TABLE ORG07_AlertStatus IS 'Stan alertu.';
COMMENT ON COLUMN ORG07_AlertStatus.AlertStatusKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG07_AlertStatus.AlertStatusName IS 'Nazwa stanu';

COMMENT ON TABLE ORG07_AbuseAlert IS 'Alert o podejrzanej fali zgłoszeń dotyczącej jednej firmy.';
COMMENT ON COLUMN ORG07_AbuseAlert.AbuseAlertKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG07_AbuseAlert.EmployerKey IS 'Firma';
COMMENT ON COLUMN ORG07_AbuseAlert.AlertTypeKey IS 'Rodzaj wzorca';
COMMENT ON COLUMN ORG07_AbuseAlert.WindowStart IS 'Początek okresu fali';
COMMENT ON COLUMN ORG07_AbuseAlert.WindowEnd IS 'Koniec okresu fali';
COMMENT ON COLUMN ORG07_AbuseAlert.DetectedAt IS 'Kiedy wykryto';
COMMENT ON COLUMN ORG07_AbuseAlert.ReportCount IS 'Ile zgłoszeń w fali';

COMMENT ON TABLE ORG07_AlertStatusChange IS 'Zmiana stanu alertu – historia z autorem; aktualny stan jest jeden.';
COMMENT ON COLUMN ORG07_AlertStatusChange.AlertStatusChangeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG07_AlertStatusChange.AbuseAlertKey IS 'Alert';
COMMENT ON COLUMN ORG07_AlertStatusChange.AlertStatusKey IS 'Nowy stan';
COMMENT ON COLUMN ORG07_AlertStatusChange.ChangedAt IS 'Kiedy';
COMMENT ON COLUMN ORG07_AlertStatusChange.ChangeComment IS 'Uzasadnienie';
COMMENT ON COLUMN ORG07_AlertStatusChange.AppUserKey IS 'Kto zmienił (puste = program)';
COMMENT ON COLUMN ORG07_AlertStatusChange.IsCurrent IS '1 = stan aktualny';

COMMENT ON TABLE ORG07_AlertReport IS 'Zgłoszenie objęte alertem – tabela łącząca.';
COMMENT ON COLUMN ORG07_AlertReport.AlertReportKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG07_AlertReport.AbuseAlertKey IS 'Alert';
COMMENT ON COLUMN ORG07_AlertReport.RecruitmentReportKey IS 'Zgłoszenie';

ALTER TABLE ORG07_CheckType ADD CONSTRAINT ORG07_CheckType_PK PRIMARY KEY (CheckTypeKey);
ALTER TABLE ORG07_CheckType ADD CONSTRAINT ORG07_CheckType_CheckTypeName_UN UNIQUE (CheckTypeName);
ALTER TABLE ORG07_VerdictDecision ADD CONSTRAINT ORG07_VerdictDecision_PK PRIMARY KEY (VerdictDecisionKey);
ALTER TABLE ORG07_VerdictDecision ADD CONSTRAINT ORG07_VerdictDecision_VerdictDecisionName_UN UNIQUE (VerdictDecisionName);
ALTER TABLE ORG07_ReportCheck ADD CONSTRAINT ORG07_ReportCheck_PK PRIMARY KEY (ReportCheckKey);
ALTER TABLE ORG07_ReportVerdict ADD CONSTRAINT ORG07_ReportVerdict_PK PRIMARY KEY (ReportVerdictKey);
ALTER TABLE ORG07_ReportVerdict ADD CONSTRAINT ORG07_ReportVerdict_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG07_ReportVerdict ADD CONSTRAINT ORG07_ReportVerdict_CK1 CHECK (ReportWeight BETWEEN 0 AND 1);
ALTER TABLE ORG07_VerdictRuleSet ADD CONSTRAINT ORG07_VerdictRuleSet_PK PRIMARY KEY (VerdictRuleSetKey);
ALTER TABLE ORG07_VerdictRuleSet ADD CONSTRAINT ORG07_VerdictRuleSet_VersionLabel_UN UNIQUE (VersionLabel);
ALTER TABLE ORG07_VerdictRuleSet ADD CONSTRAINT ORG07_VerdictRuleSet_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG07_VerdictRuleSet ADD CONSTRAINT ORG07_VerdictRuleSet_CK1 CHECK (ValidTo IS NULL OR ValidTo >= ValidFrom);
ALTER TABLE ORG07_VerdictRuleSet ADD CONSTRAINT ORG07_VerdictRuleSet_CK2 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG07_CheckResult ADD CONSTRAINT ORG07_CheckResult_PK PRIMARY KEY (CheckResultKey);
ALTER TABLE ORG07_CheckResult ADD CONSTRAINT ORG07_CheckResult_CheckResultName_UN UNIQUE (CheckResultName);
ALTER TABLE ORG07_ReportDevice ADD CONSTRAINT ORG07_ReportDevice_PK PRIMARY KEY (ReportDeviceKey);
ALTER TABLE ORG07_ReportDevice ADD CONSTRAINT ORG07_ReportDevice_RecruitmentReportKey_UN UNIQUE (RecruitmentReportKey);
ALTER TABLE ORG07_DeviceFingerprint ADD CONSTRAINT ORG07_DeviceFingerprint_PK PRIMARY KEY (DeviceFingerprintKey);
ALTER TABLE ORG07_DeviceFingerprint ADD CONSTRAINT ORG07_DeviceFingerprint_FingerprintHash_UN UNIQUE (FingerprintHash);
ALTER TABLE ORG07_AlertType ADD CONSTRAINT ORG07_AlertType_PK PRIMARY KEY (AlertTypeKey);
ALTER TABLE ORG07_AlertType ADD CONSTRAINT ORG07_AlertType_AlertTypeName_UN UNIQUE (AlertTypeName);
ALTER TABLE ORG07_AlertStatus ADD CONSTRAINT ORG07_AlertStatus_PK PRIMARY KEY (AlertStatusKey);
ALTER TABLE ORG07_AlertStatus ADD CONSTRAINT ORG07_AlertStatus_AlertStatusName_UN UNIQUE (AlertStatusName);
ALTER TABLE ORG07_AbuseAlert ADD CONSTRAINT ORG07_AbuseAlert_PK PRIMARY KEY (AbuseAlertKey);
ALTER TABLE ORG07_AbuseAlert ADD CONSTRAINT ORG07_AbuseAlert_CK1 CHECK (WindowEnd >= WindowStart);
ALTER TABLE ORG07_AlertStatusChange ADD CONSTRAINT ORG07_AlertStatusChange_PK PRIMARY KEY (AlertStatusChangeKey);
ALTER TABLE ORG07_AlertStatusChange ADD CONSTRAINT ORG07_AlertStatusChange_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG07_AlertReport ADD CONSTRAINT ORG07_AlertReport_PK PRIMARY KEY (AlertReportKey);
ALTER TABLE ORG07_AlertReport ADD CONSTRAINT ORG07_AlertReport_UN UNIQUE (AbuseAlertKey, RecruitmentReportKey);

ALTER TABLE ORG07_ReportCheck ADD CONSTRAINT ORG07_ReportCheck_CheckType_FK FOREIGN KEY (CheckTypeKey) REFERENCES ORG07_CheckType (CheckTypeKey);
ALTER TABLE ORG07_ReportCheck ADD CONSTRAINT ORG07_ReportCheck_CheckResult_FK FOREIGN KEY (CheckResultKey) REFERENCES ORG07_CheckResult (CheckResultKey);
ALTER TABLE ORG07_ReportVerdict ADD CONSTRAINT ORG07_ReportVerdict_VerdictDecision_FK FOREIGN KEY (VerdictDecisionKey) REFERENCES ORG07_VerdictDecision (VerdictDecisionKey);
ALTER TABLE ORG07_ReportVerdict ADD CONSTRAINT ORG07_ReportVerdict_VerdictRuleSet_FK FOREIGN KEY (VerdictRuleSetKey) REFERENCES ORG07_VerdictRuleSet (VerdictRuleSetKey);
ALTER TABLE ORG07_ReportDevice ADD CONSTRAINT ORG07_ReportDevice_DeviceFingerprint_FK FOREIGN KEY (DeviceFingerprintKey) REFERENCES ORG07_DeviceFingerprint (DeviceFingerprintKey);
ALTER TABLE ORG07_AbuseAlert ADD CONSTRAINT ORG07_AbuseAlert_AlertType_FK FOREIGN KEY (AlertTypeKey) REFERENCES ORG07_AlertType (AlertTypeKey);
ALTER TABLE ORG07_AlertStatusChange ADD CONSTRAINT ORG07_AlertStatusChange_AbuseAlert_FK FOREIGN KEY (AbuseAlertKey) REFERENCES ORG07_AbuseAlert (AbuseAlertKey);
ALTER TABLE ORG07_AlertStatusChange ADD CONSTRAINT ORG07_AlertStatusChange_AlertStatus_FK FOREIGN KEY (AlertStatusKey) REFERENCES ORG07_AlertStatus (AlertStatusKey);
ALTER TABLE ORG07_AlertReport ADD CONSTRAINT ORG07_AlertReport_AbuseAlert_FK FOREIGN KEY (AbuseAlertKey) REFERENCES ORG07_AbuseAlert (AbuseAlertKey);

-- Unikalne tylko w części wierszy, np. jeden aktualny wiersz (unikalny indeks funkcyjny).
CREATE UNIQUE INDEX ORG07_ReportVerdict_UX ON ORG07_ReportVerdict (CASE WHEN IsCurrent = 1 THEN RecruitmentReportKey END);
CREATE UNIQUE INDEX ORG07_VerdictRuleSet_UX ON ORG07_VerdictRuleSet (CASE WHEN IsCurrent = 1 THEN 1 END);
CREATE UNIQUE INDEX ORG07_AlertStatusChange_UX ON ORG07_AlertStatusChange (CASE WHEN IsCurrent = 1 THEN AbuseAlertKey END);

-- Przykładowe wiersze: w słownikach to warianty, o które pytaliśmy („jakie mogą być warianty?”).
INSERT INTO ORG07_CheckType (CheckTypeKey, CheckTypeName) VALUES (1, 'Człowiek czy bot (Cloudflare)');
INSERT INTO ORG07_CheckType (CheckTypeKey, CheckTypeName) VALUES (2, 'Dowód aplikacji');
INSERT INTO ORG07_CheckType (CheckTypeKey, CheckTypeName) VALUES (3, 'Odcisk urządzenia');
INSERT INTO ORG07_CheckType (CheckTypeKey, CheckTypeName) VALUES (4, 'Fala zgłoszeń');
INSERT INTO ORG07_VerdictDecision (VerdictDecisionKey, VerdictDecisionName) VALUES (1, 'Przyjęte');
INSERT INTO ORG07_VerdictDecision (VerdictDecisionKey, VerdictDecisionName) VALUES (2, 'Do moderacji');
INSERT INTO ORG07_VerdictDecision (VerdictDecisionKey, VerdictDecisionName) VALUES (3, 'Odrzucone');
INSERT INTO ORG07_CheckResult (CheckResultKey, CheckResultName) VALUES (1, 'Pozytywny');
INSERT INTO ORG07_CheckResult (CheckResultKey, CheckResultName) VALUES (2, 'Negatywny');
INSERT INTO ORG07_CheckResult (CheckResultKey, CheckResultName) VALUES (3, 'Nie dało się sprawdzić');
INSERT INTO ORG07_CheckResult (CheckResultKey, CheckResultName) VALUES (4, 'Za wcześnie');
INSERT INTO ORG07_VerdictRuleSet (VerdictRuleSetKey, VersionLabel, RuleDescription, ValidFrom, ValidTo, IsCurrent) VALUES (1, '1.0', 'Cztery sprawdzenia; przyjęte, gdy wszystkie są pozytywne', DATE '2026-11-01', NULL, 1);
INSERT INTO ORG07_AlertType (AlertTypeKey, AlertTypeName) VALUES (1, 'Fala negatywnych zgłoszeń');
INSERT INTO ORG07_AlertType (AlertTypeKey, AlertTypeName) VALUES (2, 'Fala pozytywnych zgłoszeń od samej firmy');
INSERT INTO ORG07_AlertType (AlertTypeKey, AlertTypeName) VALUES (3, 'Jedno urządzenie, wiele kont');
INSERT INTO ORG07_AlertType (AlertTypeKey, AlertTypeName) VALUES (4, 'Zgłoszenia bez potwierdzonej aplikacji');
INSERT INTO ORG07_AlertStatus (AlertStatusKey, AlertStatusName) VALUES (1, 'Nowy');
INSERT INTO ORG07_AlertStatus (AlertStatusKey, AlertStatusName) VALUES (2, 'W moderacji');
INSERT INTO ORG07_AlertStatus (AlertStatusKey, AlertStatusName) VALUES (3, 'Potwierdzone nadużycie');
INSERT INTO ORG07_AlertStatus (AlertStatusKey, AlertStatusName) VALUES (4, 'Fałszywy alarm');
COMMIT;
