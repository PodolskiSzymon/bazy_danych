-- Organizm 24: Zapytania do AI: pamięć i koszty
-- Każde zapytanie do modelu AI: którym modelem, jakim poleceniem, ile tokenów i ile kosztowało – z pamięcią odpowiedzi.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.

CREATE TABLE ORG24_AIProvider (
    AIProviderKey   NUMBER(2)     NOT NULL,
    AIProviderName  VARCHAR2(60)  NOT NULL
);

CREATE TABLE ORG24_AIModel (
    AIModelKey     NUMBER(3)     NOT NULL,
    AIProviderKey  NUMBER(2)     NOT NULL,
    AIModelName    VARCHAR2(80)  NOT NULL,
    IsActive       NUMBER(1)     NOT NULL
);

CREATE TABLE ORG24_AIModelPrice (
    AIModelPriceKey   NUMBER(4)    NOT NULL,
    AIModelKey        NUMBER(3)    NOT NULL,
    InputPricePer1M   NUMBER(8,4)  NOT NULL,
    OutputPricePer1M  NUMBER(8,4)  NOT NULL,
    CurrencyKey       NUMBER(3)    NOT NULL,
    ValidFrom         DATE         NOT NULL,
    ValidTo           DATE,
    IsCurrent         NUMBER(1)    NOT NULL
);

CREATE TABLE ORG24_PromptVersion (
    PromptVersionKey  NUMBER(4)     NOT NULL,
    SystemProgramKey  NUMBER(2)     NOT NULL,
    PromptName        VARCHAR2(80)  NOT NULL,
    VersionLabel      VARCHAR2(20)  NOT NULL,
    PromptText        CLOB          NOT NULL,
    ValidFrom         DATE          NOT NULL,
    ValidTo           DATE,
    IsCurrent         NUMBER(1)     NOT NULL
);

CREATE TABLE ORG24_AIResponseCache (
    AIResponseCacheKey  NUMBER(10)    NOT NULL,
    AIModelKey          NUMBER(3)     NOT NULL,
    PromptVersionKey    NUMBER(4)     NOT NULL,
    InputHash           VARCHAR2(64)  NOT NULL,
    ResponseText        CLOB          NOT NULL,
    CreatedAt           TIMESTAMP     NOT NULL,
    HitCount            NUMBER(9)     NOT NULL
);

CREATE TABLE ORG24_AIUsageLog (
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

CREATE TABLE ORG24_AIBudget (
    AIBudgetKey       NUMBER(5)     NOT NULL,
    BudgetMonth       DATE          NOT NULL,
    SystemProgramKey  NUMBER(2),
    BudgetAmount      NUMBER(10,2)  NOT NULL,
    CurrencyKey       NUMBER(3)     NOT NULL
);

COMMENT ON TABLE ORG24_AIProvider IS 'Dostawca modeli AI.';
COMMENT ON COLUMN ORG24_AIProvider.AIProviderKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG24_AIProvider.AIProviderName IS 'Nazwa dostawcy';

COMMENT ON TABLE ORG24_AIModel IS 'Model AI jednego dostawcy.';
COMMENT ON COLUMN ORG24_AIModel.AIModelKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG24_AIModel.AIProviderKey IS 'Dostawca';
COMMENT ON COLUMN ORG24_AIModel.AIModelName IS 'Nazwa modelu u dostawcy';
COMMENT ON COLUMN ORG24_AIModel.IsActive IS '1 = model w użyciu';

COMMENT ON TABLE ORG24_AIModelPrice IS 'Cena modelu – zmienia się w czasie, aktualna jest jedna.';
COMMENT ON COLUMN ORG24_AIModelPrice.AIModelPriceKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG24_AIModelPrice.AIModelKey IS 'Model';
COMMENT ON COLUMN ORG24_AIModelPrice.InputPricePer1M IS 'Cena za milion tokenów wysłanych';
COMMENT ON COLUMN ORG24_AIModelPrice.OutputPricePer1M IS 'Cena za milion tokenów odpowiedzi';
COMMENT ON COLUMN ORG24_AIModelPrice.CurrencyKey IS 'Waluta (słownik z organizmu 9)';
COMMENT ON COLUMN ORG24_AIModelPrice.ValidFrom IS 'Od kiedy';
COMMENT ON COLUMN ORG24_AIModelPrice.ValidTo IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG24_AIModelPrice.IsCurrent IS '1 = cena aktualna';

COMMENT ON TABLE ORG24_PromptVersion IS 'Wersja polecenia, które program wysyła do modelu.';
COMMENT ON COLUMN ORG24_PromptVersion.PromptVersionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG24_PromptVersion.SystemProgramKey IS 'Program, który wysyła polecenie';
COMMENT ON COLUMN ORG24_PromptVersion.PromptName IS 'Do czego służy, np. „Wymagania z treści ogłoszenia”';
COMMENT ON COLUMN ORG24_PromptVersion.VersionLabel IS 'Wersja, np. 1.1';
COMMENT ON COLUMN ORG24_PromptVersion.PromptText IS 'Pełna treść polecenia';
COMMENT ON COLUMN ORG24_PromptVersion.ValidFrom IS 'Od kiedy';
COMMENT ON COLUMN ORG24_PromptVersion.ValidTo IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG24_PromptVersion.IsCurrent IS '1 = wersja w użyciu';

COMMENT ON TABLE ORG24_AIResponseCache IS 'Pamięć odpowiedzi: ta sama treść, model i wersja polecenia = ta sama odpowiedź bez opłaty.';
COMMENT ON COLUMN ORG24_AIResponseCache.AIResponseCacheKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG24_AIResponseCache.AIModelKey IS 'Model';
COMMENT ON COLUMN ORG24_AIResponseCache.PromptVersionKey IS 'Wersja polecenia';
COMMENT ON COLUMN ORG24_AIResponseCache.InputHash IS 'Skrót treści wysłanej do modelu';
COMMENT ON COLUMN ORG24_AIResponseCache.ResponseText IS 'Odpowiedź modelu';
COMMENT ON COLUMN ORG24_AIResponseCache.CreatedAt IS 'Kiedy zapisano';
COMMENT ON COLUMN ORG24_AIResponseCache.HitCount IS 'Ile razy odpowiedź wzięto z pamięci';

COMMENT ON TABLE ORG24_AIUsageLog IS 'Jedno zapytanie do AI: tokeny i koszt. Odpowiedź z pamięci nic nie kosztuje.';
COMMENT ON COLUMN ORG24_AIUsageLog.AIUsageLogKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG24_AIUsageLog.AIModelKey IS 'Model';
COMMENT ON COLUMN ORG24_AIUsageLog.PromptVersionKey IS 'Wersja polecenia (z niej wiadomo, który program pytał)';
COMMENT ON COLUMN ORG24_AIUsageLog.AIResponseCacheKey IS 'Odpowiedź w pamięci – wzięta z niej albo do niej zapisana';
COMMENT ON COLUMN ORG24_AIUsageLog.CalledAt IS 'Kiedy';
COMMENT ON COLUMN ORG24_AIUsageLog.InputTokens IS 'Tokeny wysłane';
COMMENT ON COLUMN ORG24_AIUsageLog.OutputTokens IS 'Tokeny odpowiedzi';
COMMENT ON COLUMN ORG24_AIUsageLog.WasCacheHit IS '1 = odpowiedź z pamięci, bez opłaty';
COMMENT ON COLUMN ORG24_AIUsageLog.CostAmount IS 'Koszt zapytania';
COMMENT ON COLUMN ORG24_AIUsageLog.CurrencyKey IS 'Waluta kosztu';

COMMENT ON TABLE ORG24_AIBudget IS 'Budżet na zapytania do AI na miesiąc – dla całego systemu albo jednego programu.';
COMMENT ON COLUMN ORG24_AIBudget.AIBudgetKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG24_AIBudget.BudgetMonth IS 'Miesiąc – pierwszy dzień miesiąca';
COMMENT ON COLUMN ORG24_AIBudget.SystemProgramKey IS 'Program (puste = cały system)';
COMMENT ON COLUMN ORG24_AIBudget.BudgetAmount IS 'Kwota';
COMMENT ON COLUMN ORG24_AIBudget.CurrencyKey IS 'Waluta';

ALTER TABLE ORG24_AIProvider ADD CONSTRAINT ORG24_AIProvider_PK PRIMARY KEY (AIProviderKey);
ALTER TABLE ORG24_AIProvider ADD CONSTRAINT ORG24_AIProvider_AIProviderName_UN UNIQUE (AIProviderName);
ALTER TABLE ORG24_AIModel ADD CONSTRAINT ORG24_AIModel_PK PRIMARY KEY (AIModelKey);
ALTER TABLE ORG24_AIModel ADD CONSTRAINT ORG24_AIModel_UN UNIQUE (AIProviderKey, AIModelName);
ALTER TABLE ORG24_AIModel ADD CONSTRAINT ORG24_AIModel_IsActive_CK CHECK (IsActive IN (0, 1));
ALTER TABLE ORG24_AIModelPrice ADD CONSTRAINT ORG24_AIModelPrice_PK PRIMARY KEY (AIModelPriceKey);
ALTER TABLE ORG24_AIModelPrice ADD CONSTRAINT ORG24_AIModelPrice_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG24_AIModelPrice ADD CONSTRAINT ORG24_AIModelPrice_CK1 CHECK (InputPricePer1M >= 0 AND OutputPricePer1M >= 0);
ALTER TABLE ORG24_AIModelPrice ADD CONSTRAINT ORG24_AIModelPrice_CK2 CHECK (ValidTo IS NULL OR ValidTo >= ValidFrom);
ALTER TABLE ORG24_AIModelPrice ADD CONSTRAINT ORG24_AIModelPrice_CK3 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG24_PromptVersion ADD CONSTRAINT ORG24_PromptVersion_PK PRIMARY KEY (PromptVersionKey);
ALTER TABLE ORG24_PromptVersion ADD CONSTRAINT ORG24_PromptVersion_UN UNIQUE (SystemProgramKey, PromptName, VersionLabel);
ALTER TABLE ORG24_PromptVersion ADD CONSTRAINT ORG24_PromptVersion_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG24_PromptVersion ADD CONSTRAINT ORG24_PromptVersion_CK1 CHECK (ValidTo IS NULL OR ValidTo >= ValidFrom);
ALTER TABLE ORG24_PromptVersion ADD CONSTRAINT ORG24_PromptVersion_CK2 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG24_AIResponseCache ADD CONSTRAINT ORG24_AIResponseCache_PK PRIMARY KEY (AIResponseCacheKey);
ALTER TABLE ORG24_AIResponseCache ADD CONSTRAINT ORG24_AIResponseCache_UN UNIQUE (AIModelKey, PromptVersionKey, InputHash);
ALTER TABLE ORG24_AIResponseCache ADD CONSTRAINT ORG24_AIResponseCache_CK1 CHECK (HitCount >= 0);
ALTER TABLE ORG24_AIUsageLog ADD CONSTRAINT ORG24_AIUsageLog_PK PRIMARY KEY (AIUsageLogKey);
ALTER TABLE ORG24_AIUsageLog ADD CONSTRAINT ORG24_AIUsageLog_WasCacheHit_CK CHECK (WasCacheHit IN (0, 1));
ALTER TABLE ORG24_AIUsageLog ADD CONSTRAINT ORG24_AIUsageLog_CK1 CHECK (InputTokens >= 0 AND OutputTokens >= 0 AND CostAmount >= 0);
ALTER TABLE ORG24_AIUsageLog ADD CONSTRAINT ORG24_AIUsageLog_CK2 CHECK (WasCacheHit = 0 OR (InputTokens = 0 AND OutputTokens = 0 AND CostAmount = 0));
ALTER TABLE ORG24_AIUsageLog ADD CONSTRAINT ORG24_AIUsageLog_CK3 CHECK (WasCacheHit = 0 OR AIResponseCacheKey IS NOT NULL);
ALTER TABLE ORG24_AIBudget ADD CONSTRAINT ORG24_AIBudget_PK PRIMARY KEY (AIBudgetKey);
ALTER TABLE ORG24_AIBudget ADD CONSTRAINT ORG24_AIBudget_UN UNIQUE (BudgetMonth, SystemProgramKey);
ALTER TABLE ORG24_AIBudget ADD CONSTRAINT ORG24_AIBudget_CK1 CHECK (BudgetMonth = TRUNC(BudgetMonth, 'MM'));
ALTER TABLE ORG24_AIBudget ADD CONSTRAINT ORG24_AIBudget_CK2 CHECK (BudgetAmount > 0);

ALTER TABLE ORG24_AIModel ADD CONSTRAINT ORG24_AIModel_AIProvider_FK FOREIGN KEY (AIProviderKey) REFERENCES ORG24_AIProvider (AIProviderKey);
ALTER TABLE ORG24_AIModelPrice ADD CONSTRAINT ORG24_AIModelPrice_AIModel_FK FOREIGN KEY (AIModelKey) REFERENCES ORG24_AIModel (AIModelKey);
ALTER TABLE ORG24_AIResponseCache ADD CONSTRAINT ORG24_AIResponseCache_AIModel_FK FOREIGN KEY (AIModelKey) REFERENCES ORG24_AIModel (AIModelKey);
ALTER TABLE ORG24_AIResponseCache ADD CONSTRAINT ORG24_AIResponseCache_PromptVersion_FK FOREIGN KEY (PromptVersionKey) REFERENCES ORG24_PromptVersion (PromptVersionKey);
ALTER TABLE ORG24_AIUsageLog ADD CONSTRAINT ORG24_AIUsageLog_AIModel_FK FOREIGN KEY (AIModelKey) REFERENCES ORG24_AIModel (AIModelKey);
ALTER TABLE ORG24_AIUsageLog ADD CONSTRAINT ORG24_AIUsageLog_PromptVersion_FK FOREIGN KEY (PromptVersionKey) REFERENCES ORG24_PromptVersion (PromptVersionKey);
ALTER TABLE ORG24_AIUsageLog ADD CONSTRAINT ORG24_AIUsageLog_AIResponseCache_FK FOREIGN KEY (AIResponseCacheKey) REFERENCES ORG24_AIResponseCache (AIResponseCacheKey);

-- Unikalne tylko w części wierszy, np. jeden aktualny wiersz (unikalny indeks funkcyjny).
CREATE UNIQUE INDEX ORG24_AIModelPrice_UX ON ORG24_AIModelPrice (CASE WHEN IsCurrent = 1 THEN AIModelKey END);
CREATE UNIQUE INDEX ORG24_PromptVersion_UX ON ORG24_PromptVersion (CASE WHEN IsCurrent = 1 THEN SystemProgramKey END, CASE WHEN IsCurrent = 1 THEN PromptName END);

-- Przykładowe wiersze: w słownikach to warianty, o które pytaliśmy („jakie mogą być warianty?”).
INSERT INTO ORG24_AIProvider (AIProviderKey, AIProviderName) VALUES (1, 'Dostawca A (usługa w chmurze)');
INSERT INTO ORG24_AIProvider (AIProviderKey, AIProviderName) VALUES (2, 'Dostawca B (usługa w chmurze)');
INSERT INTO ORG24_AIProvider (AIProviderKey, AIProviderName) VALUES (3, 'Model uruchamiany na naszym serwerze');
COMMIT;
