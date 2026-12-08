-- Cały model naraz: wszystkie organizmy i klucze obce między nimi – do Data Modeler.

-- Organizm 1: Źródło danych: platforma, API i endpointy
-- Skąd i jak przychodzą dane: platforma, jej kanały API, wersje i endpointy – aż do pojedynczego pola w odpowiedzi.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Wersja do Oracle SQL Developer Data Modeler (File → Import → DDL File): bez przykładowych wierszy
-- i bez indeksów warunkowych (nie są potrzebne do diagramu).
-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.

CREATE TABLE ORG01_PlatformType (
    PlatformTypeKey   NUMBER(2)     NOT NULL,
    PlatformTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG01_PlatformClassification (
    PlatformClassificationKey  NUMBER(5)  NOT NULL,
    SourcePlatformKey          NUMBER(4)  NOT NULL,
    PlatformTypeKey            NUMBER(2)  NOT NULL,
    IsMainType                 NUMBER(1)  NOT NULL
);

CREATE TABLE ORG01_SourcePlatform (
    SourcePlatformKey   NUMBER(4)      NOT NULL,
    SourcePlatformName  VARCHAR2(50)   NOT NULL,
    MainHomePage        VARCHAR2(100)  NOT NULL,
    AddedDate           DATE           NOT NULL
);

CREATE TABLE ORG01_PlatformDomain (
    PlatformDomainKey  NUMBER(5)      NOT NULL,
    SourcePlatformKey  NUMBER(4)      NOT NULL,
    DomainName         VARCHAR2(100)  NOT NULL,
    IsMainDomain       NUMBER(1)      NOT NULL,
    ValidFrom          DATE           NOT NULL,
    ValidTo            DATE,
    IsCurrent          NUMBER(1)      NOT NULL
);

CREATE TABLE ORG01_PlatformMarket (
    PlatformMarketKey  NUMBER(5)  NOT NULL,
    SourcePlatformKey  NUMBER(4)  NOT NULL,
    CountryKey         NUMBER(3)  NOT NULL,
    ValidFrom          DATE,
    ValidTo            DATE,
    IsCurrent          NUMBER(1)  NOT NULL
);

CREATE TABLE ORG01_PartnerAgreement (
    PartnerAgreementKey         NUMBER(4)  NOT NULL,
    SourcePlatformKey           NUMBER(4)  NOT NULL,
    AgreementStatusKey          NUMBER(2)  NOT NULL,
    SignedDate                  DATE,
    ValidFrom                   DATE       NOT NULL,
    ValidTo                     DATE,
    IsCurrent                   NUMBER(1)  NOT NULL,
    HasDataProcessingAgreement  NUMBER(1)  NOT NULL
);

CREATE TABLE ORG01_AgreementStatus (
    AgreementStatusKey   NUMBER(2)     NOT NULL,
    AgreementStatusName  VARCHAR2(30)  NOT NULL
);

CREATE TABLE ORG01_Country (
    CountryKey   NUMBER(3)     NOT NULL,
    CountryCode  CHAR(2)       NOT NULL,
    CountryName  VARCHAR2(60)  NOT NULL
);

CREATE TABLE ORG01_APIType (
    APITypeKey   NUMBER(2)     NOT NULL,
    APITypeName  VARCHAR2(20)  NOT NULL
);

CREATE TABLE ORG01_DataFormat (
    DataFormatKey   NUMBER(2)     NOT NULL,
    DataFormatName  VARCHAR2(15)  NOT NULL,
    MimeType        VARCHAR2(60)  NOT NULL
);

CREATE TABLE ORG01_AuthMethod (
    AuthMethodKey   NUMBER(2)     NOT NULL,
    AuthMethodName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG01_PlatformAPI (
    PlatformAPIKey     NUMBER(5)      NOT NULL,
    SourcePlatformKey  NUMBER(4)      NOT NULL,
    APITypeKey         NUMBER(2)      NOT NULL,
    DataFormatKey      NUMBER(2)      NOT NULL,
    AuthMethodKey      NUMBER(2)      NOT NULL,
    APIDirectionKey    NUMBER(1)      NOT NULL,
    PlatformAPIName    VARCHAR2(60)   NOT NULL,
    DocumentationURL   VARCHAR2(200)
);

CREATE TABLE ORG01_APIDirection (
    APIDirectionKey   NUMBER(1)     NOT NULL,
    APIDirectionName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG01_APIVersion (
    APIVersionKey   NUMBER(5)     NOT NULL,
    PlatformAPIKey  NUMBER(5)     NOT NULL,
    VersionLabel    VARCHAR2(10)  NOT NULL,
    ReleaseDate     DATE          NOT NULL,
    RetirementDate  DATE,
    IsInUse         NUMBER(1)     NOT NULL
);

CREATE TABLE ORG01_EnvironmentType (
    EnvironmentTypeKey   NUMBER(1)     NOT NULL,
    EnvironmentTypeName  VARCHAR2(30)  NOT NULL
);

CREATE TABLE ORG01_APIEnvironment (
    APIEnvironmentKey      NUMBER(5)      NOT NULL,
    APIVersionKey          NUMBER(5)      NOT NULL,
    EnvironmentTypeKey     NUMBER(1)      NOT NULL,
    BaseURL                VARCHAR2(200)  NOT NULL,
    RequestLimitPerMinute  NUMBER(6)
);

CREATE TABLE ORG01_HTTPMethod (
    HTTPMethodKey   NUMBER(2)     NOT NULL,
    HTTPMethodName  VARCHAR2(10)  NOT NULL
);

CREATE TABLE ORG01_DataSubject (
    DataSubjectKey   NUMBER(2)     NOT NULL,
    DataSubjectName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG01_APIEndpoint (
    APIEndpointKey       NUMBER(6)      NOT NULL,
    APIVersionKey        NUMBER(5)      NOT NULL,
    HTTPMethodKey        NUMBER(2)      NOT NULL,
    DataSubjectKey       NUMBER(2)      NOT NULL,
    EndpointPath         VARCHAR2(200)  NOT NULL,
    IsPaginated          NUMBER(1)      NOT NULL,
    EndpointDescription  VARCHAR2(300)
);

CREATE TABLE ORG01_EndpointResponse (
    EndpointResponseKey  NUMBER(7)      NOT NULL,
    APIEndpointKey       NUMBER(6)      NOT NULL,
    HTTPStatusCode       CHAR(3)        NOT NULL,
    DataFormatKey        NUMBER(2)      NOT NULL,
    IsErrorResponse      NUMBER(1)      NOT NULL,
    ResponseDescription  VARCHAR2(200)
);

CREATE TABLE ORG01_FieldDataType (
    FieldDataTypeKey   NUMBER(2)     NOT NULL,
    FieldDataTypeName  VARCHAR2(30)  NOT NULL
);

CREATE TABLE ORG01_EndpointData (
    EndpointDataKey      NUMBER(8)      NOT NULL,
    EndpointResponseKey  NUMBER(7)      NOT NULL,
    DataName             VARCHAR2(50)   NOT NULL,
    DataPath             VARCHAR2(200)  NOT NULL,
    FieldDataTypeKey     NUMBER(2)      NOT NULL,
    IsRequired           NUMBER(1)      NOT NULL,
    ExampleValue         VARCHAR2(200)
);

CREATE TABLE ORG01_CanonicalField (
    CanonicalFieldKey          NUMBER(4)      NOT NULL,
    CanonicalFieldName         VARCHAR2(60)   NOT NULL,
    DataSubjectKey             NUMBER(2)      NOT NULL,
    CanonicalFieldDescription  VARCHAR2(300)
);

CREATE TABLE ORG01_FieldMapping (
    FieldMappingKey     NUMBER(8)      NOT NULL,
    EndpointDataKey     NUMBER(8)      NOT NULL,
    CanonicalFieldKey   NUMBER(4)      NOT NULL,
    TransformationRule  VARCHAR2(300)
);

COMMENT ON TABLE ORG01_PlatformType IS 'Rodzaj platformy – czym w szerszym kontekście jest źródło ofert.';
COMMENT ON COLUMN ORG01_PlatformType.PlatformTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_PlatformType.PlatformTypeName IS 'Nazwa rodzaju platformy';

COMMENT ON TABLE ORG01_PlatformClassification IS 'Rodzaj platformy – jedna platforma bywa kilku rodzajów naraz; tabela łącząca platformy z rodzajami.';
COMMENT ON COLUMN ORG01_PlatformClassification.PlatformClassificationKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_PlatformClassification.SourcePlatformKey IS 'Platforma';
COMMENT ON COLUMN ORG01_PlatformClassification.PlatformTypeKey IS 'Rodzaj';
COMMENT ON COLUMN ORG01_PlatformClassification.IsMainType IS '1 = rodzaj główny, 0 = dodatkowy';

COMMENT ON TABLE ORG01_SourcePlatform IS 'Platforma, z której pochodzą dane, np. pracuj.pl albo OLX – ta sama tabela co na schemacie z zajęć.';
COMMENT ON COLUMN ORG01_SourcePlatform.SourcePlatformKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_SourcePlatform.SourcePlatformName IS 'Nazwa platformy, np. pracuj.pl';
COMMENT ON COLUMN ORG01_SourcePlatform.MainHomePage IS 'Adres strony głównej';
COMMENT ON COLUMN ORG01_SourcePlatform.AddedDate IS 'Kiedy dodaliśmy platformę jako źródło';

COMMENT ON TABLE ORG01_PlatformDomain IS 'Adres, pod którym działa platforma – z historią: adres może przestać działać albo przejść do innej platformy.';
COMMENT ON COLUMN ORG01_PlatformDomain.PlatformDomainKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_PlatformDomain.SourcePlatformKey IS 'Platforma';
COMMENT ON COLUMN ORG01_PlatformDomain.DomainName IS 'Domena, np. it.pracuj.pl';
COMMENT ON COLUMN ORG01_PlatformDomain.IsMainDomain IS '1 = główny adres platformy';
COMMENT ON COLUMN ORG01_PlatformDomain.ValidFrom IS 'Od kiedy adres należy do platformy';
COMMENT ON COLUMN ORG01_PlatformDomain.ValidTo IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG01_PlatformDomain.IsCurrent IS '1 = adres aktualny, 0 = już nie';

COMMENT ON TABLE ORG01_PlatformMarket IS 'Kraj, w którym platforma publikuje oferty – przypisanie w czasie: platforma wchodzi do kraju i z niego wychodzi.';
COMMENT ON COLUMN ORG01_PlatformMarket.PlatformMarketKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_PlatformMarket.SourcePlatformKey IS 'Platforma';
COMMENT ON COLUMN ORG01_PlatformMarket.CountryKey IS 'Kraj';
COMMENT ON COLUMN ORG01_PlatformMarket.ValidFrom IS 'Od kiedy platforma działa w tym kraju (puste = nie wiemy)';
COMMENT ON COLUMN ORG01_PlatformMarket.ValidTo IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG01_PlatformMarket.IsCurrent IS '1 = platforma działa tu teraz';

COMMENT ON TABLE ORG01_PartnerAgreement IS 'Etap umowy o współpracy z platformą. Każdy etap to nowy wiersz, aktualny jest jeden.';
COMMENT ON COLUMN ORG01_PartnerAgreement.PartnerAgreementKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_PartnerAgreement.SourcePlatformKey IS 'Platforma';
COMMENT ON COLUMN ORG01_PartnerAgreement.AgreementStatusKey IS 'Etap umowy';
COMMENT ON COLUMN ORG01_PartnerAgreement.SignedDate IS 'Data podpisania';
COMMENT ON COLUMN ORG01_PartnerAgreement.ValidFrom IS 'Od kiedy obowiązuje';
COMMENT ON COLUMN ORG01_PartnerAgreement.ValidTo IS 'Do kiedy obowiązuje (puste = bez końca)';
COMMENT ON COLUMN ORG01_PartnerAgreement.IsCurrent IS '1 = etap aktualny';
COMMENT ON COLUMN ORG01_PartnerAgreement.HasDataProcessingAgreement IS '1 = podpisano umowę powierzenia danych osobowych (RODO)';

COMMENT ON TABLE ORG01_AgreementStatus IS 'Etap umowy z platformą.';
COMMENT ON COLUMN ORG01_AgreementStatus.AgreementStatusKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_AgreementStatus.AgreementStatusName IS 'Nazwa etapu umowy';

COMMENT ON TABLE ORG01_Country IS 'Kraj – słownik używany też w organizmach 3 i 4.';
COMMENT ON COLUMN ORG01_Country.CountryKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_Country.CountryCode IS 'Kod kraju ISO 3166, np. PL';
COMMENT ON COLUMN ORG01_Country.CountryName IS 'Nazwa kraju';

COMMENT ON TABLE ORG01_APIType IS 'Rodzaj API – jak na schemacie z zajęć.';
COMMENT ON COLUMN ORG01_APIType.APITypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_APIType.APITypeName IS 'Nazwa rodzaju API';

COMMENT ON TABLE ORG01_DataFormat IS 'Format danych – jak na schemacie z zajęć, z typem MIME.';
COMMENT ON COLUMN ORG01_DataFormat.DataFormatKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_DataFormat.DataFormatName IS 'Nazwa formatu';
COMMENT ON COLUMN ORG01_DataFormat.MimeType IS 'Typ MIME, np. application/json';

COMMENT ON TABLE ORG01_AuthMethod IS 'Sposób uwierzytelnienia przy połączeniu z API.';
COMMENT ON COLUMN ORG01_AuthMethod.AuthMethodKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_AuthMethod.AuthMethodName IS 'Nazwa sposobu uwierzytelnienia';

COMMENT ON TABLE ORG01_PlatformAPI IS 'Kanał wymiany danych z jedną platformą – tabela ze schematu z zajęć, rozszerzona.';
COMMENT ON COLUMN ORG01_PlatformAPI.PlatformAPIKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_PlatformAPI.SourcePlatformKey IS 'Platforma, do której należy API';
COMMENT ON COLUMN ORG01_PlatformAPI.APITypeKey IS 'Rodzaj API';
COMMENT ON COLUMN ORG01_PlatformAPI.DataFormatKey IS 'Format domyślny';
COMMENT ON COLUMN ORG01_PlatformAPI.AuthMethodKey IS 'Jak się uwierzytelniamy';
COMMENT ON COLUMN ORG01_PlatformAPI.APIDirectionKey IS 'Kto zaczyna przesyłanie danych';
COMMENT ON COLUMN ORG01_PlatformAPI.PlatformAPIName IS 'Nazwa API, np. „Partner API”';
COMMENT ON COLUMN ORG01_PlatformAPI.DocumentationURL IS 'Adres dokumentacji API';

COMMENT ON TABLE ORG01_APIDirection IS 'Kierunek przesyłania danych.';
COMMENT ON COLUMN ORG01_APIDirection.APIDirectionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_APIDirection.APIDirectionName IS 'Nazwa kierunku';

COMMENT ON TABLE ORG01_APIVersion IS 'Wersja API. Endpointy różnią się między wersjami, a stare wersje platforma wyłącza.';
COMMENT ON COLUMN ORG01_APIVersion.APIVersionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_APIVersion.PlatformAPIKey IS 'API, którego to wersja';
COMMENT ON COLUMN ORG01_APIVersion.VersionLabel IS 'Oznaczenie wersji, np. v2';
COMMENT ON COLUMN ORG01_APIVersion.ReleaseDate IS 'Kiedy wersja weszła';
COMMENT ON COLUMN ORG01_APIVersion.RetirementDate IS 'Kiedy platforma wyłączy tę wersję';
COMMENT ON COLUMN ORG01_APIVersion.IsInUse IS '1 = z tej wersji korzysta teraz nasz program';

COMMENT ON TABLE ORG01_EnvironmentType IS 'Rodzaj środowiska API.';
COMMENT ON COLUMN ORG01_EnvironmentType.EnvironmentTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_EnvironmentType.EnvironmentTypeName IS 'Nazwa środowiska';

COMMENT ON TABLE ORG01_APIEnvironment IS 'Środowisko danej wersji API z własnym adresem i limitem zapytań.';
COMMENT ON COLUMN ORG01_APIEnvironment.APIEnvironmentKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_APIEnvironment.APIVersionKey IS 'Wersja API';
COMMENT ON COLUMN ORG01_APIEnvironment.EnvironmentTypeKey IS 'Rodzaj środowiska';
COMMENT ON COLUMN ORG01_APIEnvironment.BaseURL IS 'Adres bazowy bez wersji, np. https://api.platforma.example – wersja jest w ścieżce endpointu';
COMMENT ON COLUMN ORG01_APIEnvironment.RequestLimitPerMinute IS 'Ile zapytań na minutę pozwala platforma';

COMMENT ON TABLE ORG01_HTTPMethod IS 'Metoda HTTP endpointu.';
COMMENT ON COLUMN ORG01_HTTPMethod.HTTPMethodKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_HTTPMethod.HTTPMethodName IS 'Nazwa metody';

COMMENT ON TABLE ORG01_DataSubject IS 'Czego dotyczą dane z endpointu – łączy endpointy z dalszymi organizmami.';
COMMENT ON COLUMN ORG01_DataSubject.DataSubjectKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_DataSubject.DataSubjectName IS 'Nazwa rodzaju danych';

COMMENT ON TABLE ORG01_APIEndpoint IS 'Jedno zapytanie w danej wersji API.';
COMMENT ON COLUMN ORG01_APIEndpoint.APIEndpointKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_APIEndpoint.APIVersionKey IS 'Wersja API';
COMMENT ON COLUMN ORG01_APIEndpoint.HTTPMethodKey IS 'Metoda HTTP';
COMMENT ON COLUMN ORG01_APIEndpoint.DataSubjectKey IS 'Czego dotyczą zwracane dane';
COMMENT ON COLUMN ORG01_APIEndpoint.EndpointPath IS 'Ścieżka, np. /v2/jobs';
COMMENT ON COLUMN ORG01_APIEndpoint.IsPaginated IS '1 = wyniki są dzielone na strony';
COMMENT ON COLUMN ORG01_APIEndpoint.EndpointDescription IS 'Co robi endpoint';

COMMENT ON TABLE ORG01_EndpointResponse IS 'Jedna możliwa odpowiedź endpointu: kod HTTP i format.';
COMMENT ON COLUMN ORG01_EndpointResponse.EndpointResponseKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_EndpointResponse.APIEndpointKey IS 'Endpoint';
COMMENT ON COLUMN ORG01_EndpointResponse.HTTPStatusCode IS 'Kod odpowiedzi HTTP, np. 200, 404, 429 – tekst, bo to kod, a nie liczba';
COMMENT ON COLUMN ORG01_EndpointResponse.DataFormatKey IS 'Format tej odpowiedzi';
COMMENT ON COLUMN ORG01_EndpointResponse.IsErrorResponse IS '1 = odpowiedź z błędem';
COMMENT ON COLUMN ORG01_EndpointResponse.ResponseDescription IS 'Kiedy pojawia się ta odpowiedź';

COMMENT ON TABLE ORG01_FieldDataType IS 'Typ danych pola w odpowiedzi.';
COMMENT ON COLUMN ORG01_FieldDataType.FieldDataTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_FieldDataType.FieldDataTypeName IS 'Nazwa typu';

COMMENT ON TABLE ORG01_EndpointData IS 'Jedno pole w odpowiedzi endpointu – odpowiednik PlatformAPIData ze schematu z zajęć.';
COMMENT ON COLUMN ORG01_EndpointData.EndpointDataKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_EndpointData.EndpointResponseKey IS 'Odpowiedź, w której jest pole';
COMMENT ON COLUMN ORG01_EndpointData.DataName IS 'Nazwa pola u platformy, np. salary_from';
COMMENT ON COLUMN ORG01_EndpointData.DataPath IS 'Pełna ścieżka pola, np. salary.from – kropka oddziela pole zagnieżdżone';
COMMENT ON COLUMN ORG01_EndpointData.FieldDataTypeKey IS 'Typ danych pola';
COMMENT ON COLUMN ORG01_EndpointData.IsRequired IS '1 = platforma zawsze podaje to pole';
COMMENT ON COLUMN ORG01_EndpointData.ExampleValue IS 'Przykładowa wartość';

COMMENT ON TABLE ORG01_CanonicalField IS 'Nasza jedna nazwa danej, niezależna od platformy.';
COMMENT ON COLUMN ORG01_CanonicalField.CanonicalFieldKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_CanonicalField.CanonicalFieldName IS 'Nazwa, np. „Wynagrodzenie od”';
COMMENT ON COLUMN ORG01_CanonicalField.DataSubjectKey IS 'Czego dotyczy';
COMMENT ON COLUMN ORG01_CanonicalField.CanonicalFieldDescription IS 'Opis';

COMMENT ON TABLE ORG01_FieldMapping IS 'Przypisanie pola platformy do naszej nazwy, z regułą przeliczenia.';
COMMENT ON COLUMN ORG01_FieldMapping.FieldMappingKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG01_FieldMapping.EndpointDataKey IS 'Pole platformy';
COMMENT ON COLUMN ORG01_FieldMapping.CanonicalFieldKey IS 'Nasza nazwa';
COMMENT ON COLUMN ORG01_FieldMapping.TransformationRule IS 'Jak przeliczyć wartość, np. „grosze na złote: /100”';

ALTER TABLE ORG01_PlatformType ADD CONSTRAINT ORG01_PlatformType_PK PRIMARY KEY (PlatformTypeKey);
ALTER TABLE ORG01_PlatformType ADD CONSTRAINT ORG01_PlatformType_PlatformTypeName_UN UNIQUE (PlatformTypeName);
ALTER TABLE ORG01_PlatformClassification ADD CONSTRAINT ORG01_PlatformClassification_PK PRIMARY KEY (PlatformClassificationKey);
ALTER TABLE ORG01_PlatformClassification ADD CONSTRAINT ORG01_PlatformClassification_UN UNIQUE (SourcePlatformKey, PlatformTypeKey);
ALTER TABLE ORG01_PlatformClassification ADD CONSTRAINT ORG01_PlatformClassification_IsMainType_CK CHECK (IsMainType IN (0, 1));
ALTER TABLE ORG01_SourcePlatform ADD CONSTRAINT ORG01_SourcePlatform_PK PRIMARY KEY (SourcePlatformKey);
ALTER TABLE ORG01_SourcePlatform ADD CONSTRAINT ORG01_SourcePlatform_SourcePlatformName_UN UNIQUE (SourcePlatformName);
ALTER TABLE ORG01_PlatformDomain ADD CONSTRAINT ORG01_PlatformDomain_PK PRIMARY KEY (PlatformDomainKey);
ALTER TABLE ORG01_PlatformDomain ADD CONSTRAINT ORG01_PlatformDomain_IsMainDomain_CK CHECK (IsMainDomain IN (0, 1));
ALTER TABLE ORG01_PlatformDomain ADD CONSTRAINT ORG01_PlatformDomain_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG01_PlatformDomain ADD CONSTRAINT ORG01_PlatformDomain_CK1 CHECK (ValidTo IS NULL OR ValidTo >= ValidFrom);
ALTER TABLE ORG01_PlatformDomain ADD CONSTRAINT ORG01_PlatformDomain_CK2 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG01_PlatformMarket ADD CONSTRAINT ORG01_PlatformMarket_PK PRIMARY KEY (PlatformMarketKey);
ALTER TABLE ORG01_PlatformMarket ADD CONSTRAINT ORG01_PlatformMarket_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG01_PlatformMarket ADD CONSTRAINT ORG01_PlatformMarket_CK1 CHECK (ValidTo IS NULL OR ValidTo >= ValidFrom);
ALTER TABLE ORG01_PlatformMarket ADD CONSTRAINT ORG01_PlatformMarket_CK2 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG01_PartnerAgreement ADD CONSTRAINT ORG01_PartnerAgreement_PK PRIMARY KEY (PartnerAgreementKey);
ALTER TABLE ORG01_PartnerAgreement ADD CONSTRAINT ORG01_PartnerAgreement_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG01_PartnerAgreement ADD CONSTRAINT ORG01_PartnerAgreement_HasDataProcessingAgreement_CK CHECK (HasDataProcessingAgreement IN (0, 1));
ALTER TABLE ORG01_PartnerAgreement ADD CONSTRAINT ORG01_PartnerAgreement_CK1 CHECK (ValidTo IS NULL OR ValidTo >= ValidFrom);
ALTER TABLE ORG01_PartnerAgreement ADD CONSTRAINT ORG01_PartnerAgreement_CK2 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG01_AgreementStatus ADD CONSTRAINT ORG01_AgreementStatus_PK PRIMARY KEY (AgreementStatusKey);
ALTER TABLE ORG01_AgreementStatus ADD CONSTRAINT ORG01_AgreementStatus_AgreementStatusName_UN UNIQUE (AgreementStatusName);
ALTER TABLE ORG01_Country ADD CONSTRAINT ORG01_Country_PK PRIMARY KEY (CountryKey);
ALTER TABLE ORG01_Country ADD CONSTRAINT ORG01_Country_CountryCode_UN UNIQUE (CountryCode);
ALTER TABLE ORG01_Country ADD CONSTRAINT ORG01_Country_CK1 CHECK (REGEXP_LIKE(CountryCode, '^[A-Z]{2}$'));
ALTER TABLE ORG01_APIType ADD CONSTRAINT ORG01_APIType_PK PRIMARY KEY (APITypeKey);
ALTER TABLE ORG01_APIType ADD CONSTRAINT ORG01_APIType_APITypeName_UN UNIQUE (APITypeName);
ALTER TABLE ORG01_DataFormat ADD CONSTRAINT ORG01_DataFormat_PK PRIMARY KEY (DataFormatKey);
ALTER TABLE ORG01_DataFormat ADD CONSTRAINT ORG01_DataFormat_DataFormatName_UN UNIQUE (DataFormatName);
ALTER TABLE ORG01_DataFormat ADD CONSTRAINT ORG01_DataFormat_MimeType_UN UNIQUE (MimeType);
ALTER TABLE ORG01_AuthMethod ADD CONSTRAINT ORG01_AuthMethod_PK PRIMARY KEY (AuthMethodKey);
ALTER TABLE ORG01_AuthMethod ADD CONSTRAINT ORG01_AuthMethod_AuthMethodName_UN UNIQUE (AuthMethodName);
ALTER TABLE ORG01_PlatformAPI ADD CONSTRAINT ORG01_PlatformAPI_PK PRIMARY KEY (PlatformAPIKey);
ALTER TABLE ORG01_APIDirection ADD CONSTRAINT ORG01_APIDirection_PK PRIMARY KEY (APIDirectionKey);
ALTER TABLE ORG01_APIDirection ADD CONSTRAINT ORG01_APIDirection_APIDirectionName_UN UNIQUE (APIDirectionName);
ALTER TABLE ORG01_APIVersion ADD CONSTRAINT ORG01_APIVersion_PK PRIMARY KEY (APIVersionKey);
ALTER TABLE ORG01_APIVersion ADD CONSTRAINT ORG01_APIVersion_UN UNIQUE (PlatformAPIKey, VersionLabel);
ALTER TABLE ORG01_APIVersion ADD CONSTRAINT ORG01_APIVersion_IsInUse_CK CHECK (IsInUse IN (0, 1));
ALTER TABLE ORG01_APIVersion ADD CONSTRAINT ORG01_APIVersion_CK1 CHECK (RetirementDate IS NULL OR RetirementDate >= ReleaseDate);
ALTER TABLE ORG01_EnvironmentType ADD CONSTRAINT ORG01_EnvironmentType_PK PRIMARY KEY (EnvironmentTypeKey);
ALTER TABLE ORG01_EnvironmentType ADD CONSTRAINT ORG01_EnvironmentType_EnvironmentTypeName_UN UNIQUE (EnvironmentTypeName);
ALTER TABLE ORG01_APIEnvironment ADD CONSTRAINT ORG01_APIEnvironment_PK PRIMARY KEY (APIEnvironmentKey);
ALTER TABLE ORG01_APIEnvironment ADD CONSTRAINT ORG01_APIEnvironment_UN UNIQUE (APIVersionKey, EnvironmentTypeKey);
ALTER TABLE ORG01_HTTPMethod ADD CONSTRAINT ORG01_HTTPMethod_PK PRIMARY KEY (HTTPMethodKey);
ALTER TABLE ORG01_HTTPMethod ADD CONSTRAINT ORG01_HTTPMethod_HTTPMethodName_UN UNIQUE (HTTPMethodName);
ALTER TABLE ORG01_DataSubject ADD CONSTRAINT ORG01_DataSubject_PK PRIMARY KEY (DataSubjectKey);
ALTER TABLE ORG01_DataSubject ADD CONSTRAINT ORG01_DataSubject_DataSubjectName_UN UNIQUE (DataSubjectName);
ALTER TABLE ORG01_APIEndpoint ADD CONSTRAINT ORG01_APIEndpoint_PK PRIMARY KEY (APIEndpointKey);
ALTER TABLE ORG01_APIEndpoint ADD CONSTRAINT ORG01_APIEndpoint_UN UNIQUE (APIVersionKey, HTTPMethodKey, EndpointPath);
ALTER TABLE ORG01_APIEndpoint ADD CONSTRAINT ORG01_APIEndpoint_IsPaginated_CK CHECK (IsPaginated IN (0, 1));
ALTER TABLE ORG01_EndpointResponse ADD CONSTRAINT ORG01_EndpointResponse_PK PRIMARY KEY (EndpointResponseKey);
ALTER TABLE ORG01_EndpointResponse ADD CONSTRAINT ORG01_EndpointResponse_UN UNIQUE (APIEndpointKey, HTTPStatusCode, DataFormatKey);
ALTER TABLE ORG01_EndpointResponse ADD CONSTRAINT ORG01_EndpointResponse_IsErrorResponse_CK CHECK (IsErrorResponse IN (0, 1));
ALTER TABLE ORG01_EndpointResponse ADD CONSTRAINT ORG01_EndpointResponse_CK1 CHECK (REGEXP_LIKE(HTTPStatusCode, '^[1-5][0-9]{2}$'));
ALTER TABLE ORG01_FieldDataType ADD CONSTRAINT ORG01_FieldDataType_PK PRIMARY KEY (FieldDataTypeKey);
ALTER TABLE ORG01_FieldDataType ADD CONSTRAINT ORG01_FieldDataType_FieldDataTypeName_UN UNIQUE (FieldDataTypeName);
ALTER TABLE ORG01_EndpointData ADD CONSTRAINT ORG01_EndpointData_PK PRIMARY KEY (EndpointDataKey);
ALTER TABLE ORG01_EndpointData ADD CONSTRAINT ORG01_EndpointData_UN UNIQUE (EndpointResponseKey, DataPath);
ALTER TABLE ORG01_EndpointData ADD CONSTRAINT ORG01_EndpointData_IsRequired_CK CHECK (IsRequired IN (0, 1));
ALTER TABLE ORG01_CanonicalField ADD CONSTRAINT ORG01_CanonicalField_PK PRIMARY KEY (CanonicalFieldKey);
ALTER TABLE ORG01_CanonicalField ADD CONSTRAINT ORG01_CanonicalField_CanonicalFieldName_UN UNIQUE (CanonicalFieldName);
ALTER TABLE ORG01_FieldMapping ADD CONSTRAINT ORG01_FieldMapping_PK PRIMARY KEY (FieldMappingKey);
ALTER TABLE ORG01_FieldMapping ADD CONSTRAINT ORG01_FieldMapping_UN UNIQUE (EndpointDataKey, CanonicalFieldKey);

ALTER TABLE ORG01_PlatformClassification ADD CONSTRAINT ORG01_PlatformClassification_SourcePlatform_FK FOREIGN KEY (SourcePlatformKey) REFERENCES ORG01_SourcePlatform (SourcePlatformKey);
ALTER TABLE ORG01_PlatformClassification ADD CONSTRAINT ORG01_PlatformClassification_PlatformType_FK FOREIGN KEY (PlatformTypeKey) REFERENCES ORG01_PlatformType (PlatformTypeKey);
ALTER TABLE ORG01_PlatformDomain ADD CONSTRAINT ORG01_PlatformDomain_SourcePlatform_FK FOREIGN KEY (SourcePlatformKey) REFERENCES ORG01_SourcePlatform (SourcePlatformKey);
ALTER TABLE ORG01_PlatformMarket ADD CONSTRAINT ORG01_PlatformMarket_SourcePlatform_FK FOREIGN KEY (SourcePlatformKey) REFERENCES ORG01_SourcePlatform (SourcePlatformKey);
ALTER TABLE ORG01_PlatformMarket ADD CONSTRAINT ORG01_PlatformMarket_Country_FK FOREIGN KEY (CountryKey) REFERENCES ORG01_Country (CountryKey);
ALTER TABLE ORG01_PartnerAgreement ADD CONSTRAINT ORG01_PartnerAgreement_SourcePlatform_FK FOREIGN KEY (SourcePlatformKey) REFERENCES ORG01_SourcePlatform (SourcePlatformKey);
ALTER TABLE ORG01_PartnerAgreement ADD CONSTRAINT ORG01_PartnerAgreement_AgreementStatus_FK FOREIGN KEY (AgreementStatusKey) REFERENCES ORG01_AgreementStatus (AgreementStatusKey);
ALTER TABLE ORG01_PlatformAPI ADD CONSTRAINT ORG01_PlatformAPI_SourcePlatform_FK FOREIGN KEY (SourcePlatformKey) REFERENCES ORG01_SourcePlatform (SourcePlatformKey);
ALTER TABLE ORG01_PlatformAPI ADD CONSTRAINT ORG01_PlatformAPI_APIType_FK FOREIGN KEY (APITypeKey) REFERENCES ORG01_APIType (APITypeKey);
ALTER TABLE ORG01_PlatformAPI ADD CONSTRAINT ORG01_PlatformAPI_DataFormat_FK FOREIGN KEY (DataFormatKey) REFERENCES ORG01_DataFormat (DataFormatKey);
ALTER TABLE ORG01_PlatformAPI ADD CONSTRAINT ORG01_PlatformAPI_AuthMethod_FK FOREIGN KEY (AuthMethodKey) REFERENCES ORG01_AuthMethod (AuthMethodKey);
ALTER TABLE ORG01_PlatformAPI ADD CONSTRAINT ORG01_PlatformAPI_APIDirection_FK FOREIGN KEY (APIDirectionKey) REFERENCES ORG01_APIDirection (APIDirectionKey);
ALTER TABLE ORG01_APIVersion ADD CONSTRAINT ORG01_APIVersion_PlatformAPI_FK FOREIGN KEY (PlatformAPIKey) REFERENCES ORG01_PlatformAPI (PlatformAPIKey);
ALTER TABLE ORG01_APIEnvironment ADD CONSTRAINT ORG01_APIEnvironment_APIVersion_FK FOREIGN KEY (APIVersionKey) REFERENCES ORG01_APIVersion (APIVersionKey);
ALTER TABLE ORG01_APIEnvironment ADD CONSTRAINT ORG01_APIEnvironment_EnvironmentType_FK FOREIGN KEY (EnvironmentTypeKey) REFERENCES ORG01_EnvironmentType (EnvironmentTypeKey);
ALTER TABLE ORG01_APIEndpoint ADD CONSTRAINT ORG01_APIEndpoint_APIVersion_FK FOREIGN KEY (APIVersionKey) REFERENCES ORG01_APIVersion (APIVersionKey);
ALTER TABLE ORG01_APIEndpoint ADD CONSTRAINT ORG01_APIEndpoint_HTTPMethod_FK FOREIGN KEY (HTTPMethodKey) REFERENCES ORG01_HTTPMethod (HTTPMethodKey);
ALTER TABLE ORG01_APIEndpoint ADD CONSTRAINT ORG01_APIEndpoint_DataSubject_FK FOREIGN KEY (DataSubjectKey) REFERENCES ORG01_DataSubject (DataSubjectKey);
ALTER TABLE ORG01_EndpointResponse ADD CONSTRAINT ORG01_EndpointResponse_APIEndpoint_FK FOREIGN KEY (APIEndpointKey) REFERENCES ORG01_APIEndpoint (APIEndpointKey);
ALTER TABLE ORG01_EndpointResponse ADD CONSTRAINT ORG01_EndpointResponse_DataFormat_FK FOREIGN KEY (DataFormatKey) REFERENCES ORG01_DataFormat (DataFormatKey);
ALTER TABLE ORG01_EndpointData ADD CONSTRAINT ORG01_EndpointData_EndpointResponse_FK FOREIGN KEY (EndpointResponseKey) REFERENCES ORG01_EndpointResponse (EndpointResponseKey);
ALTER TABLE ORG01_EndpointData ADD CONSTRAINT ORG01_EndpointData_FieldDataType_FK FOREIGN KEY (FieldDataTypeKey) REFERENCES ORG01_FieldDataType (FieldDataTypeKey);
ALTER TABLE ORG01_CanonicalField ADD CONSTRAINT ORG01_CanonicalField_DataSubject_FK FOREIGN KEY (DataSubjectKey) REFERENCES ORG01_DataSubject (DataSubjectKey);
ALTER TABLE ORG01_FieldMapping ADD CONSTRAINT ORG01_FieldMapping_EndpointData_FK FOREIGN KEY (EndpointDataKey) REFERENCES ORG01_EndpointData (EndpointDataKey);
ALTER TABLE ORG01_FieldMapping ADD CONSTRAINT ORG01_FieldMapping_CanonicalField_FK FOREIGN KEY (CanonicalFieldKey) REFERENCES ORG01_CanonicalField (CanonicalFieldKey);

-- Organizm 2: Odbiór danych i konto firmy
-- Każda dostawa danych z surowymi rekordami i błędami oraz konto firmy na platformie z historią jego danych.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Wersja do Oracle SQL Developer Data Modeler (File → Import → DDL File): bez przykładowych wierszy
-- i bez indeksów warunkowych (nie są potrzebne do diagramu).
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

-- Organizm 3: Firma z rejestrów i powiązanie kont
-- Prawdziwa firma z rejestrów publicznych i to, które konta na platformach do niej należą.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Wersja do Oracle SQL Developer Data Modeler (File → Import → DDL File): bez przykładowych wierszy
-- i bez indeksów warunkowych (nie są potrzebne do diagramu).
-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.

CREATE TABLE ORG03_LegalForm (
    LegalFormKey        NUMBER(2)     NOT NULL,
    LegalFormName       VARCHAR2(60)  NOT NULL,
    LegalFormShortName  VARCHAR2(20),
    LegalFormCode       CHAR(3)
);

CREATE TABLE ORG03_PKDClassification (
    PKDClassificationKey   NUMBER(1)     NOT NULL,
    PKDClassificationName  VARCHAR2(20)  NOT NULL,
    ValidFrom              DATE          NOT NULL
);

CREATE TABLE ORG03_PKDCode (
    PKDCodeKey            NUMBER(4)      NOT NULL,
    PKDSymbol             VARCHAR2(7)    NOT NULL,
    PKDName               VARCHAR2(250)  NOT NULL,
    PKDClassificationKey  NUMBER(1)      NOT NULL
);

CREATE TABLE ORG03_EmployerIdentifier (
    EmployerIdentifierKey  NUMBER(8)     NOT NULL,
    EmployerKey            NUMBER(7)     NOT NULL,
    IdentifierTypeKey      NUMBER(2)     NOT NULL,
    IdentifierValue        VARCHAR2(30)  NOT NULL,
    IsChecksumValid        NUMBER(1)     NOT NULL
);

CREATE TABLE ORG03_Employer (
    EmployerKey        NUMBER(7)      NOT NULL,
    OfficialName       VARCHAR2(250)  NOT NULL,
    LegalFormKey       NUMBER(2)      NOT NULL,
    CountryKey         NUMBER(3)      NOT NULL,
    EmployerStatusKey  NUMBER(2)      NOT NULL,
    RegistrationDate   DATE
);

CREATE TABLE ORG03_EmployerPKD (
    EmployerPKDKey  NUMBER(8)  NOT NULL,
    EmployerKey     NUMBER(7)  NOT NULL,
    PKDCodeKey      NUMBER(4)  NOT NULL,
    IsMainActivity  NUMBER(1)  NOT NULL,
    ValidFrom       DATE,
    ValidTo         DATE,
    IsCurrent       NUMBER(1)  NOT NULL
);

CREATE TABLE ORG03_IdentifierType (
    IdentifierTypeKey   NUMBER(2)     NOT NULL,
    IdentifierTypeName  VARCHAR2(40)  NOT NULL,
    ValueFormat         VARCHAR2(60)  NOT NULL
);

CREATE TABLE ORG03_RegistryCheck (
    RegistryCheckKey   NUMBER(9)      NOT NULL,
    EmployerKey        NUMBER(7)      NOT NULL,
    PublicRegistryKey  NUMBER(2)      NOT NULL,
    CheckedAt          TIMESTAMP      NOT NULL,
    WasFound           NUMBER(1)      NOT NULL,
    ReportedStatusKey  NUMBER(2),
    ReportedName       VARCHAR2(250)
);

CREATE TABLE ORG03_EmployerStatus (
    EmployerStatusKey   NUMBER(2)     NOT NULL,
    EmployerStatusName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG03_PublicRegistry (
    PublicRegistryKey   NUMBER(2)     NOT NULL,
    PublicRegistryName  VARCHAR2(60)  NOT NULL,
    IdentifierTypeKey   NUMBER(2)     NOT NULL,
    DailyQueryLimit     NUMBER(7)
);

CREATE TABLE ORG03_MatchMethod (
    MatchMethodKey   NUMBER(2)     NOT NULL,
    MatchMethodName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG03_LinkEvidence (
    LinkEvidenceKey         NUMBER(8)      NOT NULL,
    AccountEmployerLinkKey  NUMBER(8)      NOT NULL,
    EvidenceTypeKey         NUMBER(2)      NOT NULL,
    EvidenceValue           VARCHAR2(250)  NOT NULL
);

CREATE TABLE ORG03_AccountEmployerLink (
    AccountEmployerLinkKey  NUMBER(8)    NOT NULL,
    EmployerAccountKey      NUMBER(7)    NOT NULL,
    EmployerKey             NUMBER(7)    NOT NULL,
    MatchMethodKey          NUMBER(2)    NOT NULL,
    MatchConfidence         NUMBER(3,2)  NOT NULL,
    LinkedAt                TIMESTAMP    NOT NULL,
    UnlinkedAt              TIMESTAMP,
    IsActive                NUMBER(1)    NOT NULL
);

CREATE TABLE ORG03_AgencyClient (
    AgencyClientKey    NUMBER(6)  NOT NULL,
    AgencyEmployerKey  NUMBER(7)  NOT NULL,
    ClientEmployerKey  NUMBER(7)  NOT NULL,
    ValidFrom          DATE       NOT NULL,
    ValidTo            DATE,
    IsActive           NUMBER(1)  NOT NULL
);

CREATE TABLE ORG03_EvidenceType (
    EvidenceTypeKey   NUMBER(2)     NOT NULL,
    EvidenceTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG03_LinkChange (
    LinkChangeKey           NUMBER(8)      NOT NULL,
    AccountEmployerLinkKey  NUMBER(8)      NOT NULL,
    LinkChangeTypeKey       NUMBER(2)      NOT NULL,
    ChangedAt               TIMESTAMP      NOT NULL,
    ChangeReason            VARCHAR2(300),
    AppUserKey              NUMBER(8)
);

CREATE TABLE ORG03_LinkChangeType (
    LinkChangeTypeKey   NUMBER(2)     NOT NULL,
    LinkChangeTypeName  VARCHAR2(40)  NOT NULL
);

COMMENT ON TABLE ORG03_LegalForm IS 'Forma prawna podmiotu.';
COMMENT ON COLUMN ORG03_LegalForm.LegalFormKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_LegalForm.LegalFormName IS 'Pełna nazwa formy prawnej';
COMMENT ON COLUMN ORG03_LegalForm.LegalFormShortName IS 'Skrót, np. sp. z o.o.';
COMMENT ON COLUMN ORG03_LegalForm.LegalFormCode IS 'Kod szczególnej formy prawnej z rejestru REGON, np. 117 – tekst, bo kody zaczynają się od zera (019, 048, 099)';

COMMENT ON TABLE ORG03_PKDClassification IS 'Wersja klasyfikacji PKD – wybierana z listy, a nie wpisywana.';
COMMENT ON COLUMN ORG03_PKDClassification.PKDClassificationKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_PKDClassification.PKDClassificationName IS 'Nazwa klasyfikacji';
COMMENT ON COLUMN ORG03_PKDClassification.ValidFrom IS 'Od kiedy obowiązuje';

COMMENT ON TABLE ORG03_PKDCode IS 'Rodzaj działalności z klasyfikacji PKD.';
COMMENT ON COLUMN ORG03_PKDCode.PKDCodeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_PKDCode.PKDSymbol IS 'Symbol, np. 52.10.B';
COMMENT ON COLUMN ORG03_PKDCode.PKDName IS 'Nazwa działalności';
COMMENT ON COLUMN ORG03_PKDCode.PKDClassificationKey IS 'Wersja klasyfikacji';

COMMENT ON TABLE ORG03_EmployerIdentifier IS 'Numer identyfikacyjny firmy – NIP, REGON, KRS albo numer zagraniczny.';
COMMENT ON COLUMN ORG03_EmployerIdentifier.EmployerIdentifierKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_EmployerIdentifier.EmployerKey IS 'Firma';
COMMENT ON COLUMN ORG03_EmployerIdentifier.IdentifierTypeKey IS 'Rodzaj numeru';
COMMENT ON COLUMN ORG03_EmployerIdentifier.IdentifierValue IS 'Numer – tekst, bo może zaczynać się od zera';
COMMENT ON COLUMN ORG03_EmployerIdentifier.IsChecksumValid IS '1 = numer przeszedł kontrolę sumy kontrolnej';

COMMENT ON TABLE ORG03_Employer IS 'Podmiot prawny – jeden wiersz to jedna prawdziwa firma. Dla niego liczymy Trust Score.';
COMMENT ON COLUMN ORG03_Employer.EmployerKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_Employer.OfficialName IS 'Nazwa urzędowa';
COMMENT ON COLUMN ORG03_Employer.LegalFormKey IS 'Forma prawna';
COMMENT ON COLUMN ORG03_Employer.CountryKey IS 'Kraj rejestracji';
COMMENT ON COLUMN ORG03_Employer.EmployerStatusKey IS 'Aktualny status';
COMMENT ON COLUMN ORG03_Employer.RegistrationDate IS 'Data wpisu do rejestru';

COMMENT ON TABLE ORG03_EmployerPKD IS 'Rodzaj działalności firmy – przypisanie w czasie firmy do kodu PKD.';
COMMENT ON COLUMN ORG03_EmployerPKD.EmployerPKDKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_EmployerPKD.EmployerKey IS 'Firma';
COMMENT ON COLUMN ORG03_EmployerPKD.PKDCodeKey IS 'Kod PKD';
COMMENT ON COLUMN ORG03_EmployerPKD.IsMainActivity IS '1 = działalność główna';
COMMENT ON COLUMN ORG03_EmployerPKD.ValidFrom IS 'Od kiedy firma prowadzi tę działalność (puste = nie wiemy)';
COMMENT ON COLUMN ORG03_EmployerPKD.ValidTo IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG03_EmployerPKD.IsCurrent IS '1 = działalność prowadzona teraz';

COMMENT ON TABLE ORG03_IdentifierType IS 'Rodzaj numeru identyfikacyjnego.';
COMMENT ON COLUMN ORG03_IdentifierType.IdentifierTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_IdentifierType.IdentifierTypeName IS 'Nazwa rodzaju numeru';
COMMENT ON COLUMN ORG03_IdentifierType.ValueFormat IS 'Jak wygląda poprawny numer';

COMMENT ON TABLE ORG03_RegistryCheck IS 'Jedno sprawdzenie firmy w jednym rejestrze. Nowe sprawdzenie to nowy wiersz.';
COMMENT ON COLUMN ORG03_RegistryCheck.RegistryCheckKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_RegistryCheck.EmployerKey IS 'Firma';
COMMENT ON COLUMN ORG03_RegistryCheck.PublicRegistryKey IS 'Rejestr';
COMMENT ON COLUMN ORG03_RegistryCheck.CheckedAt IS 'Kiedy sprawdzono';
COMMENT ON COLUMN ORG03_RegistryCheck.WasFound IS '1 = rejestr znalazł firmę';
COMMENT ON COLUMN ORG03_RegistryCheck.ReportedStatusKey IS 'Status podany przez rejestr';
COMMENT ON COLUMN ORG03_RegistryCheck.ReportedName IS 'Nazwa podana przez rejestr';

COMMENT ON TABLE ORG03_EmployerStatus IS 'Status firmy w rejestrze.';
COMMENT ON COLUMN ORG03_EmployerStatus.EmployerStatusKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_EmployerStatus.EmployerStatusName IS 'Nazwa statusu';

COMMENT ON TABLE ORG03_PublicRegistry IS 'Rejestr państwowy, w którym sprawdzamy firmy.';
COMMENT ON COLUMN ORG03_PublicRegistry.PublicRegistryKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_PublicRegistry.PublicRegistryName IS 'Nazwa rejestru';
COMMENT ON COLUMN ORG03_PublicRegistry.IdentifierTypeKey IS 'Po jakim numerze pytamy rejestr';
COMMENT ON COLUMN ORG03_PublicRegistry.DailyQueryLimit IS 'Ile zapytań dziennie pozwala rejestr';

COMMENT ON TABLE ORG03_MatchMethod IS 'Sposób, w jaki dopasowaliśmy konto do firmy.';
COMMENT ON COLUMN ORG03_MatchMethod.MatchMethodKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_MatchMethod.MatchMethodName IS 'Nazwa sposobu dopasowania';

COMMENT ON TABLE ORG03_LinkEvidence IS 'Dowód, na którym opiera się powiązanie.';
COMMENT ON COLUMN ORG03_LinkEvidence.LinkEvidenceKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_LinkEvidence.AccountEmployerLinkKey IS 'Powiązanie';
COMMENT ON COLUMN ORG03_LinkEvidence.EvidenceTypeKey IS 'Rodzaj dowodu';
COMMENT ON COLUMN ORG03_LinkEvidence.EvidenceValue IS 'Treść dowodu, np. „ten sam NIP w koncie i w KRS”';

COMMENT ON TABLE ORG03_AccountEmployerLink IS 'Powiązanie konta na platformie z firmą z rejestru – przypisanie w czasie; aktywne jest najwyżej jedno na konto.';
COMMENT ON COLUMN ORG03_AccountEmployerLink.AccountEmployerLinkKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_AccountEmployerLink.EmployerAccountKey IS 'Konto';
COMMENT ON COLUMN ORG03_AccountEmployerLink.EmployerKey IS 'Firma';
COMMENT ON COLUMN ORG03_AccountEmployerLink.MatchMethodKey IS 'Sposób dopasowania';
COMMENT ON COLUMN ORG03_AccountEmployerLink.MatchConfidence IS 'Pewność od 0 do 1';
COMMENT ON COLUMN ORG03_AccountEmployerLink.LinkedAt IS 'Kiedy połączono';
COMMENT ON COLUMN ORG03_AccountEmployerLink.UnlinkedAt IS 'Kiedy cofnięto (puste = obowiązuje)';
COMMENT ON COLUMN ORG03_AccountEmployerLink.IsActive IS '1 = powiązanie obowiązuje';

COMMENT ON TABLE ORG03_AgencyClient IS 'Agencja rekrutacyjna i firma, dla której rekrutuje – dwa klucze do tej samej tabeli, przypisanie w czasie.';
COMMENT ON COLUMN ORG03_AgencyClient.AgencyClientKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_AgencyClient.AgencyEmployerKey IS 'Agencja rekrutacyjna';
COMMENT ON COLUMN ORG03_AgencyClient.ClientEmployerKey IS 'Firma, dla której agencja rekrutuje';
COMMENT ON COLUMN ORG03_AgencyClient.ValidFrom IS 'Od kiedy';
COMMENT ON COLUMN ORG03_AgencyClient.ValidTo IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG03_AgencyClient.IsActive IS '1 = współpraca trwa';

COMMENT ON TABLE ORG03_EvidenceType IS 'Rodzaj dowodu powiązania.';
COMMENT ON COLUMN ORG03_EvidenceType.EvidenceTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_EvidenceType.EvidenceTypeName IS 'Nazwa rodzaju dowodu';

COMMENT ON TABLE ORG03_LinkChange IS 'Zmiana powiązania – historia połączeń i rozłączeń, z autorem.';
COMMENT ON COLUMN ORG03_LinkChange.LinkChangeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_LinkChange.AccountEmployerLinkKey IS 'Powiązanie';
COMMENT ON COLUMN ORG03_LinkChange.LinkChangeTypeKey IS 'Co zmieniono';
COMMENT ON COLUMN ORG03_LinkChange.ChangedAt IS 'Kiedy';
COMMENT ON COLUMN ORG03_LinkChange.ChangeReason IS 'Dlaczego';
COMMENT ON COLUMN ORG03_LinkChange.AppUserKey IS 'Kto zmienił (puste = program)';

COMMENT ON TABLE ORG03_LinkChangeType IS 'Rodzaj zmiany powiązania.';
COMMENT ON COLUMN ORG03_LinkChangeType.LinkChangeTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG03_LinkChangeType.LinkChangeTypeName IS 'Nazwa rodzaju zmiany';

ALTER TABLE ORG03_LegalForm ADD CONSTRAINT ORG03_LegalForm_PK PRIMARY KEY (LegalFormKey);
ALTER TABLE ORG03_LegalForm ADD CONSTRAINT ORG03_LegalForm_LegalFormName_UN UNIQUE (LegalFormName);
ALTER TABLE ORG03_LegalForm ADD CONSTRAINT ORG03_LegalForm_LegalFormCode_UN UNIQUE (LegalFormCode);
ALTER TABLE ORG03_LegalForm ADD CONSTRAINT ORG03_LegalForm_CK1 CHECK (REGEXP_LIKE(LegalFormCode, '^[0-9]{3}$'));
ALTER TABLE ORG03_PKDClassification ADD CONSTRAINT ORG03_PKDClassification_PK PRIMARY KEY (PKDClassificationKey);
ALTER TABLE ORG03_PKDClassification ADD CONSTRAINT ORG03_PKDClassification_PKDClassificationName_UN UNIQUE (PKDClassificationName);
ALTER TABLE ORG03_PKDCode ADD CONSTRAINT ORG03_PKDCode_PK PRIMARY KEY (PKDCodeKey);
ALTER TABLE ORG03_PKDCode ADD CONSTRAINT ORG03_PKDCode_UN UNIQUE (PKDSymbol, PKDClassificationKey);
ALTER TABLE ORG03_PKDCode ADD CONSTRAINT ORG03_PKDCode_CK1 CHECK (REGEXP_LIKE(PKDSymbol, '^[0-9]{2}\.[0-9]{2}\.[A-Z]$'));
ALTER TABLE ORG03_EmployerIdentifier ADD CONSTRAINT ORG03_EmployerIdentifier_PK PRIMARY KEY (EmployerIdentifierKey);
ALTER TABLE ORG03_EmployerIdentifier ADD CONSTRAINT ORG03_EmployerIdentifier_UN UNIQUE (IdentifierTypeKey, IdentifierValue);
ALTER TABLE ORG03_EmployerIdentifier ADD CONSTRAINT ORG03_EmployerIdentifier_IsChecksumValid_CK CHECK (IsChecksumValid IN (0, 1));
ALTER TABLE ORG03_Employer ADD CONSTRAINT ORG03_Employer_PK PRIMARY KEY (EmployerKey);
ALTER TABLE ORG03_EmployerPKD ADD CONSTRAINT ORG03_EmployerPKD_PK PRIMARY KEY (EmployerPKDKey);
ALTER TABLE ORG03_EmployerPKD ADD CONSTRAINT ORG03_EmployerPKD_IsMainActivity_CK CHECK (IsMainActivity IN (0, 1));
ALTER TABLE ORG03_EmployerPKD ADD CONSTRAINT ORG03_EmployerPKD_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG03_EmployerPKD ADD CONSTRAINT ORG03_EmployerPKD_CK1 CHECK (ValidTo IS NULL OR ValidTo >= ValidFrom);
ALTER TABLE ORG03_EmployerPKD ADD CONSTRAINT ORG03_EmployerPKD_CK2 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG03_IdentifierType ADD CONSTRAINT ORG03_IdentifierType_PK PRIMARY KEY (IdentifierTypeKey);
ALTER TABLE ORG03_IdentifierType ADD CONSTRAINT ORG03_IdentifierType_IdentifierTypeName_UN UNIQUE (IdentifierTypeName);
ALTER TABLE ORG03_RegistryCheck ADD CONSTRAINT ORG03_RegistryCheck_PK PRIMARY KEY (RegistryCheckKey);
ALTER TABLE ORG03_RegistryCheck ADD CONSTRAINT ORG03_RegistryCheck_WasFound_CK CHECK (WasFound IN (0, 1));
ALTER TABLE ORG03_EmployerStatus ADD CONSTRAINT ORG03_EmployerStatus_PK PRIMARY KEY (EmployerStatusKey);
ALTER TABLE ORG03_EmployerStatus ADD CONSTRAINT ORG03_EmployerStatus_EmployerStatusName_UN UNIQUE (EmployerStatusName);
ALTER TABLE ORG03_PublicRegistry ADD CONSTRAINT ORG03_PublicRegistry_PK PRIMARY KEY (PublicRegistryKey);
ALTER TABLE ORG03_PublicRegistry ADD CONSTRAINT ORG03_PublicRegistry_PublicRegistryName_UN UNIQUE (PublicRegistryName);
ALTER TABLE ORG03_MatchMethod ADD CONSTRAINT ORG03_MatchMethod_PK PRIMARY KEY (MatchMethodKey);
ALTER TABLE ORG03_MatchMethod ADD CONSTRAINT ORG03_MatchMethod_MatchMethodName_UN UNIQUE (MatchMethodName);
ALTER TABLE ORG03_LinkEvidence ADD CONSTRAINT ORG03_LinkEvidence_PK PRIMARY KEY (LinkEvidenceKey);
ALTER TABLE ORG03_AccountEmployerLink ADD CONSTRAINT ORG03_AccountEmployerLink_PK PRIMARY KEY (AccountEmployerLinkKey);
ALTER TABLE ORG03_AccountEmployerLink ADD CONSTRAINT ORG03_AccountEmployerLink_IsActive_CK CHECK (IsActive IN (0, 1));
ALTER TABLE ORG03_AccountEmployerLink ADD CONSTRAINT ORG03_AccountEmployerLink_CK1 CHECK (MatchConfidence BETWEEN 0 AND 1);
ALTER TABLE ORG03_AccountEmployerLink ADD CONSTRAINT ORG03_AccountEmployerLink_CK2 CHECK (UnlinkedAt IS NULL OR UnlinkedAt >= LinkedAt);
ALTER TABLE ORG03_AccountEmployerLink ADD CONSTRAINT ORG03_AccountEmployerLink_CK3 CHECK (IsActive = 1 OR UnlinkedAt IS NOT NULL);
ALTER TABLE ORG03_AgencyClient ADD CONSTRAINT ORG03_AgencyClient_PK PRIMARY KEY (AgencyClientKey);
ALTER TABLE ORG03_AgencyClient ADD CONSTRAINT ORG03_AgencyClient_UN UNIQUE (AgencyEmployerKey, ClientEmployerKey, ValidFrom);
ALTER TABLE ORG03_AgencyClient ADD CONSTRAINT ORG03_AgencyClient_IsActive_CK CHECK (IsActive IN (0, 1));
ALTER TABLE ORG03_AgencyClient ADD CONSTRAINT ORG03_AgencyClient_CK1 CHECK (AgencyEmployerKey <> ClientEmployerKey);
ALTER TABLE ORG03_AgencyClient ADD CONSTRAINT ORG03_AgencyClient_CK2 CHECK (ValidTo IS NULL OR ValidTo >= ValidFrom);
ALTER TABLE ORG03_AgencyClient ADD CONSTRAINT ORG03_AgencyClient_CK3 CHECK (IsActive = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG03_EvidenceType ADD CONSTRAINT ORG03_EvidenceType_PK PRIMARY KEY (EvidenceTypeKey);
ALTER TABLE ORG03_EvidenceType ADD CONSTRAINT ORG03_EvidenceType_EvidenceTypeName_UN UNIQUE (EvidenceTypeName);
ALTER TABLE ORG03_LinkChange ADD CONSTRAINT ORG03_LinkChange_PK PRIMARY KEY (LinkChangeKey);
ALTER TABLE ORG03_LinkChangeType ADD CONSTRAINT ORG03_LinkChangeType_PK PRIMARY KEY (LinkChangeTypeKey);
ALTER TABLE ORG03_LinkChangeType ADD CONSTRAINT ORG03_LinkChangeType_LinkChangeTypeName_UN UNIQUE (LinkChangeTypeName);

ALTER TABLE ORG03_PKDCode ADD CONSTRAINT ORG03_PKDCode_PKDClassification_FK FOREIGN KEY (PKDClassificationKey) REFERENCES ORG03_PKDClassification (PKDClassificationKey);
ALTER TABLE ORG03_EmployerIdentifier ADD CONSTRAINT ORG03_EmployerIdentifier_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG03_EmployerIdentifier ADD CONSTRAINT ORG03_EmployerIdentifier_IdentifierType_FK FOREIGN KEY (IdentifierTypeKey) REFERENCES ORG03_IdentifierType (IdentifierTypeKey);
ALTER TABLE ORG03_Employer ADD CONSTRAINT ORG03_Employer_LegalForm_FK FOREIGN KEY (LegalFormKey) REFERENCES ORG03_LegalForm (LegalFormKey);
ALTER TABLE ORG03_Employer ADD CONSTRAINT ORG03_Employer_EmployerStatus_FK FOREIGN KEY (EmployerStatusKey) REFERENCES ORG03_EmployerStatus (EmployerStatusKey);
ALTER TABLE ORG03_EmployerPKD ADD CONSTRAINT ORG03_EmployerPKD_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG03_EmployerPKD ADD CONSTRAINT ORG03_EmployerPKD_PKDCode_FK FOREIGN KEY (PKDCodeKey) REFERENCES ORG03_PKDCode (PKDCodeKey);
ALTER TABLE ORG03_RegistryCheck ADD CONSTRAINT ORG03_RegistryCheck_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG03_RegistryCheck ADD CONSTRAINT ORG03_RegistryCheck_PublicRegistry_FK FOREIGN KEY (PublicRegistryKey) REFERENCES ORG03_PublicRegistry (PublicRegistryKey);
ALTER TABLE ORG03_RegistryCheck ADD CONSTRAINT ORG03_RegistryCheck_EmployerStatus_FK FOREIGN KEY (ReportedStatusKey) REFERENCES ORG03_EmployerStatus (EmployerStatusKey);
ALTER TABLE ORG03_PublicRegistry ADD CONSTRAINT ORG03_PublicRegistry_IdentifierType_FK FOREIGN KEY (IdentifierTypeKey) REFERENCES ORG03_IdentifierType (IdentifierTypeKey);
ALTER TABLE ORG03_LinkEvidence ADD CONSTRAINT ORG03_LinkEvidence_AccountEmployerLink_FK FOREIGN KEY (AccountEmployerLinkKey) REFERENCES ORG03_AccountEmployerLink (AccountEmployerLinkKey);
ALTER TABLE ORG03_LinkEvidence ADD CONSTRAINT ORG03_LinkEvidence_EvidenceType_FK FOREIGN KEY (EvidenceTypeKey) REFERENCES ORG03_EvidenceType (EvidenceTypeKey);
ALTER TABLE ORG03_AccountEmployerLink ADD CONSTRAINT ORG03_AccountEmployerLink_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG03_AccountEmployerLink ADD CONSTRAINT ORG03_AccountEmployerLink_MatchMethod_FK FOREIGN KEY (MatchMethodKey) REFERENCES ORG03_MatchMethod (MatchMethodKey);
ALTER TABLE ORG03_AgencyClient ADD CONSTRAINT ORG03_AgencyClient_AgencyEmployerKey_FK FOREIGN KEY (AgencyEmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG03_AgencyClient ADD CONSTRAINT ORG03_AgencyClient_ClientEmployerKey_FK FOREIGN KEY (ClientEmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG03_LinkChange ADD CONSTRAINT ORG03_LinkChange_AccountEmployerLink_FK FOREIGN KEY (AccountEmployerLinkKey) REFERENCES ORG03_AccountEmployerLink (AccountEmployerLinkKey);
ALTER TABLE ORG03_LinkChange ADD CONSTRAINT ORG03_LinkChange_LinkChangeType_FK FOREIGN KEY (LinkChangeTypeKey) REFERENCES ORG03_LinkChangeType (LinkChangeTypeKey);

-- Organizm 4: Ogłoszenie i warunki pracy
-- Ogłoszenie z poziomami, trybami i miejscami pracy oraz widełki wynagrodzenia i benefity.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Wersja do Oracle SQL Developer Data Modeler (File → Import → DDL File): bez przykładowych wierszy
-- i bez indeksów warunkowych (nie są potrzebne do diagramu).
-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.

CREATE TABLE ORG04_PostingStatus (
    PostingStatusKey   NUMBER(2)     NOT NULL,
    PostingStatusName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG04_SeniorityLevel (
    SeniorityLevelKey   NUMBER(2)     NOT NULL,
    SeniorityLevelName  VARCHAR2(40)  NOT NULL,
    SeniorityRank       NUMBER(2)     NOT NULL
);

CREATE TABLE ORG04_JobPosting (
    JobPostingKey       NUMBER(9)      NOT NULL,
    EmployerAccountKey  NUMBER(7)      NOT NULL,
    ExternalPostingId   VARCHAR2(50)   NOT NULL,
    PostingTitle        VARCHAR2(200)  NOT NULL,
    PostingStatusKey    NUMBER(2)      NOT NULL,
    VacancyCount        NUMBER(3),
    PublishedDate       DATE           NOT NULL,
    ExpiryDate          DATE,
    RawRecordKey        NUMBER(12)
);

CREATE TABLE ORG04_PostingSeniority (
    PostingSeniorityKey  NUMBER(9)  NOT NULL,
    JobPostingKey        NUMBER(9)  NOT NULL,
    SeniorityLevelKey    NUMBER(2)  NOT NULL
);

CREATE TABLE ORG04_WorkMode (
    WorkModeKey   NUMBER(2)     NOT NULL,
    WorkModeName  VARCHAR2(30)  NOT NULL
);

CREATE TABLE ORG04_PostingWorkMode (
    PostingWorkModeKey  NUMBER(9)  NOT NULL,
    JobPostingKey       NUMBER(9)  NOT NULL,
    WorkModeKey         NUMBER(2)  NOT NULL
);

CREATE TABLE ORG04_PostingLocation (
    PostingLocationKey  NUMBER(9)  NOT NULL,
    JobPostingKey       NUMBER(9)  NOT NULL,
    LocationKey         NUMBER(6)  NOT NULL,
    IsMainLocation      NUMBER(1)  NOT NULL
);

CREATE TABLE ORG04_Location (
    LocationKey  NUMBER(6)     NOT NULL,
    CityName     VARCHAR2(80)  NOT NULL,
    SIMCCode     CHAR(7),
    RegionKey    NUMBER(3),
    CountryKey   NUMBER(3)     NOT NULL
);

CREATE TABLE ORG04_Region (
    RegionKey   NUMBER(3)     NOT NULL,
    RegionName  VARCHAR2(80)  NOT NULL,
    RegionCode  CHAR(2),
    CountryKey  NUMBER(3)     NOT NULL
);

CREATE TABLE ORG04_Currency (
    CurrencyKey   NUMBER(3)     NOT NULL,
    CurrencyCode  CHAR(3)       NOT NULL,
    CurrencyName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG04_ContractType (
    ContractTypeKey   NUMBER(2)     NOT NULL,
    ContractTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG04_SalaryPeriod (
    SalaryPeriodKey   NUMBER(2)     NOT NULL,
    SalaryPeriodName  VARCHAR2(20)  NOT NULL
);

CREATE TABLE ORG04_PostingSalary (
    PostingSalaryKey  NUMBER(9)     NOT NULL,
    JobPostingKey     NUMBER(9)     NOT NULL,
    ContractTypeKey   NUMBER(2)     NOT NULL,
    SalaryFrom        NUMBER(10,2),
    SalaryTo          NUMBER(10,2),
    CurrencyKey       NUMBER(3),
    SalaryPeriodKey   NUMBER(2),
    IsGross           NUMBER(1),
    ValidFrom         TIMESTAMP     NOT NULL,
    ValidTo           TIMESTAMP,
    IsCurrent         NUMBER(1)     NOT NULL
);

CREATE TABLE ORG04_PostingBenefit (
    PostingBenefitKey  NUMBER(9)  NOT NULL,
    JobPostingKey      NUMBER(9)  NOT NULL,
    BenefitKey         NUMBER(4)  NOT NULL
);

CREATE TABLE ORG04_Benefit (
    BenefitKey          NUMBER(4)     NOT NULL,
    BenefitName         VARCHAR2(80)  NOT NULL,
    BenefitCategoryKey  NUMBER(2)     NOT NULL
);

CREATE TABLE ORG04_BenefitCategory (
    BenefitCategoryKey   NUMBER(2)     NOT NULL,
    BenefitCategoryName  VARCHAR2(30)  NOT NULL
);

COMMENT ON TABLE ORG04_PostingStatus IS 'Stan ogłoszenia.';
COMMENT ON COLUMN ORG04_PostingStatus.PostingStatusKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_PostingStatus.PostingStatusName IS 'Nazwa stanu';

COMMENT ON TABLE ORG04_SeniorityLevel IS 'Poziom stanowiska.';
COMMENT ON COLUMN ORG04_SeniorityLevel.SeniorityLevelKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_SeniorityLevel.SeniorityLevelName IS 'Nazwa poziomu';
COMMENT ON COLUMN ORG04_SeniorityLevel.SeniorityRank IS 'Kolejność poziomów (1 = najniższy)';

COMMENT ON TABLE ORG04_JobPosting IS 'Ogłoszenie o pracę opublikowane przez konto na platformie.';
COMMENT ON COLUMN ORG04_JobPosting.JobPostingKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_JobPosting.EmployerAccountKey IS 'Konto, które opublikowało ogłoszenie';
COMMENT ON COLUMN ORG04_JobPosting.ExternalPostingId IS 'Numer ogłoszenia w serwisie';
COMMENT ON COLUMN ORG04_JobPosting.PostingTitle IS 'Tytuł (aktualny)';
COMMENT ON COLUMN ORG04_JobPosting.PostingStatusKey IS 'Stan ogłoszenia';
COMMENT ON COLUMN ORG04_JobPosting.VacancyCount IS 'Ilu osób szuka';
COMMENT ON COLUMN ORG04_JobPosting.PublishedDate IS 'Data pierwszej publikacji';
COMMENT ON COLUMN ORG04_JobPosting.ExpiryDate IS 'Planowana data końca';
COMMENT ON COLUMN ORG04_JobPosting.RawRecordKey IS 'Rekord, z którego powstało ogłoszenie';

COMMENT ON TABLE ORG04_PostingSeniority IS 'Poziom stanowiska w ogłoszeniu – tabela łącząca, bo ogłoszenie bywa dla kilku poziomów naraz.';
COMMENT ON COLUMN ORG04_PostingSeniority.PostingSeniorityKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_PostingSeniority.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG04_PostingSeniority.SeniorityLevelKey IS 'Poziom';

COMMENT ON TABLE ORG04_WorkMode IS 'Tryb pracy.';
COMMENT ON COLUMN ORG04_WorkMode.WorkModeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_WorkMode.WorkModeName IS 'Nazwa trybu pracy';

COMMENT ON TABLE ORG04_PostingWorkMode IS 'Tryb pracy w ogłoszeniu – tabela łącząca, bo ogłoszenie daje kilka trybów do wyboru.';
COMMENT ON COLUMN ORG04_PostingWorkMode.PostingWorkModeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_PostingWorkMode.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG04_PostingWorkMode.WorkModeKey IS 'Tryb pracy';

COMMENT ON TABLE ORG04_PostingLocation IS 'Miejsce pracy w ogłoszeniu – tabela łącząca ogłoszenia z miejscowościami.';
COMMENT ON COLUMN ORG04_PostingLocation.PostingLocationKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_PostingLocation.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG04_PostingLocation.LocationKey IS 'Miejscowość';
COMMENT ON COLUMN ORG04_PostingLocation.IsMainLocation IS '1 = główne miejsce pracy';

COMMENT ON TABLE ORG04_Location IS 'Miejscowość – z urzędowym kodem TERYT, gdy leży w Polsce.';
COMMENT ON COLUMN ORG04_Location.LocationKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_Location.CityName IS 'Nazwa miejscowości';
COMMENT ON COLUMN ORG04_Location.SIMCCode IS 'Identyfikator miejscowości z rejestru TERYT (SIMC), np. 0950463 – Kraków (puste za granicą)';
COMMENT ON COLUMN ORG04_Location.RegionKey IS 'Województwo albo region (puste, gdy nie wiemy)';
COMMENT ON COLUMN ORG04_Location.CountryKey IS 'Kraj';

COMMENT ON TABLE ORG04_Region IS 'Województwo albo region – wybierane z listy, a nie wpisywane.';
COMMENT ON COLUMN ORG04_Region.RegionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_Region.RegionName IS 'Nazwa, np. małopolskie';
COMMENT ON COLUMN ORG04_Region.RegionCode IS 'Kod województwa z rejestru TERYT, np. 12 (puste za granicą)';
COMMENT ON COLUMN ORG04_Region.CountryKey IS 'Kraj';

COMMENT ON TABLE ORG04_Currency IS 'Waluta.';
COMMENT ON COLUMN ORG04_Currency.CurrencyKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_Currency.CurrencyCode IS 'Kod waluty ISO 4217, np. PLN';
COMMENT ON COLUMN ORG04_Currency.CurrencyName IS 'Nazwa waluty';

COMMENT ON TABLE ORG04_ContractType IS 'Rodzaj umowy.';
COMMENT ON COLUMN ORG04_ContractType.ContractTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_ContractType.ContractTypeName IS 'Nazwa rodzaju umowy';

COMMENT ON TABLE ORG04_SalaryPeriod IS 'Okres, za który podano kwotę.';
COMMENT ON COLUMN ORG04_SalaryPeriod.SalaryPeriodKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_SalaryPeriod.SalaryPeriodName IS 'Nazwa okresu';

COMMENT ON TABLE ORG04_PostingSalary IS 'Umowa z widełkami w ogłoszeniu – kilka umów na ogłoszenie, z historią zmian.';
COMMENT ON COLUMN ORG04_PostingSalary.PostingSalaryKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_PostingSalary.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG04_PostingSalary.ContractTypeKey IS 'Rodzaj umowy';
COMMENT ON COLUMN ORG04_PostingSalary.SalaryFrom IS 'Widełki od (puste = nie podano)';
COMMENT ON COLUMN ORG04_PostingSalary.SalaryTo IS 'Widełki do';
COMMENT ON COLUMN ORG04_PostingSalary.CurrencyKey IS 'Waluta (puste, gdy brak kwoty)';
COMMENT ON COLUMN ORG04_PostingSalary.SalaryPeriodKey IS 'Za jaki okres (puste, gdy brak kwoty)';
COMMENT ON COLUMN ORG04_PostingSalary.IsGross IS '1 = kwota brutto, 0 = netto';
COMMENT ON COLUMN ORG04_PostingSalary.ValidFrom IS 'Od kiedy ogłoszenie podawało te warunki';
COMMENT ON COLUMN ORG04_PostingSalary.ValidTo IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG04_PostingSalary.IsCurrent IS '1 = warunki aktualne';

COMMENT ON TABLE ORG04_PostingBenefit IS 'Benefit w ogłoszeniu – tabela łącząca ogłoszenia z benefitami.';
COMMENT ON COLUMN ORG04_PostingBenefit.PostingBenefitKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_PostingBenefit.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG04_PostingBenefit.BenefitKey IS 'Benefit';

COMMENT ON TABLE ORG04_Benefit IS 'Dodatek do pracy, np. prywatna opieka medyczna.';
COMMENT ON COLUMN ORG04_Benefit.BenefitKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_Benefit.BenefitName IS 'Nazwa benefitu';
COMMENT ON COLUMN ORG04_Benefit.BenefitCategoryKey IS 'Grupa benefitu';

COMMENT ON TABLE ORG04_BenefitCategory IS 'Grupa benefitów.';
COMMENT ON COLUMN ORG04_BenefitCategory.BenefitCategoryKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG04_BenefitCategory.BenefitCategoryName IS 'Nazwa grupy';

ALTER TABLE ORG04_PostingStatus ADD CONSTRAINT ORG04_PostingStatus_PK PRIMARY KEY (PostingStatusKey);
ALTER TABLE ORG04_PostingStatus ADD CONSTRAINT ORG04_PostingStatus_PostingStatusName_UN UNIQUE (PostingStatusName);
ALTER TABLE ORG04_SeniorityLevel ADD CONSTRAINT ORG04_SeniorityLevel_PK PRIMARY KEY (SeniorityLevelKey);
ALTER TABLE ORG04_SeniorityLevel ADD CONSTRAINT ORG04_SeniorityLevel_SeniorityLevelName_UN UNIQUE (SeniorityLevelName);
ALTER TABLE ORG04_JobPosting ADD CONSTRAINT ORG04_JobPosting_PK PRIMARY KEY (JobPostingKey);
ALTER TABLE ORG04_JobPosting ADD CONSTRAINT ORG04_JobPosting_UN UNIQUE (EmployerAccountKey, ExternalPostingId);
ALTER TABLE ORG04_JobPosting ADD CONSTRAINT ORG04_JobPosting_CK1 CHECK (ExpiryDate IS NULL OR ExpiryDate >= PublishedDate);
ALTER TABLE ORG04_JobPosting ADD CONSTRAINT ORG04_JobPosting_CK2 CHECK (VacancyCount > 0);
ALTER TABLE ORG04_PostingSeniority ADD CONSTRAINT ORG04_PostingSeniority_PK PRIMARY KEY (PostingSeniorityKey);
ALTER TABLE ORG04_PostingSeniority ADD CONSTRAINT ORG04_PostingSeniority_UN UNIQUE (JobPostingKey, SeniorityLevelKey);
ALTER TABLE ORG04_WorkMode ADD CONSTRAINT ORG04_WorkMode_PK PRIMARY KEY (WorkModeKey);
ALTER TABLE ORG04_WorkMode ADD CONSTRAINT ORG04_WorkMode_WorkModeName_UN UNIQUE (WorkModeName);
ALTER TABLE ORG04_PostingWorkMode ADD CONSTRAINT ORG04_PostingWorkMode_PK PRIMARY KEY (PostingWorkModeKey);
ALTER TABLE ORG04_PostingWorkMode ADD CONSTRAINT ORG04_PostingWorkMode_UN UNIQUE (JobPostingKey, WorkModeKey);
ALTER TABLE ORG04_PostingLocation ADD CONSTRAINT ORG04_PostingLocation_PK PRIMARY KEY (PostingLocationKey);
ALTER TABLE ORG04_PostingLocation ADD CONSTRAINT ORG04_PostingLocation_UN UNIQUE (JobPostingKey, LocationKey);
ALTER TABLE ORG04_PostingLocation ADD CONSTRAINT ORG04_PostingLocation_IsMainLocation_CK CHECK (IsMainLocation IN (0, 1));
ALTER TABLE ORG04_Location ADD CONSTRAINT ORG04_Location_PK PRIMARY KEY (LocationKey);
ALTER TABLE ORG04_Location ADD CONSTRAINT ORG04_Location_SIMCCode_UN UNIQUE (SIMCCode);
ALTER TABLE ORG04_Location ADD CONSTRAINT ORG04_Location_CK1 CHECK (REGEXP_LIKE(SIMCCode, '^[0-9]{7}$'));
ALTER TABLE ORG04_Region ADD CONSTRAINT ORG04_Region_PK PRIMARY KEY (RegionKey);
ALTER TABLE ORG04_Region ADD CONSTRAINT ORG04_Region_UN1 UNIQUE (CountryKey, RegionName);
ALTER TABLE ORG04_Region ADD CONSTRAINT ORG04_Region_UN2 UNIQUE (CountryKey, RegionCode);
ALTER TABLE ORG04_Region ADD CONSTRAINT ORG04_Region_CK1 CHECK (REGEXP_LIKE(RegionCode, '^[0-9]{2}$'));
ALTER TABLE ORG04_Currency ADD CONSTRAINT ORG04_Currency_PK PRIMARY KEY (CurrencyKey);
ALTER TABLE ORG04_Currency ADD CONSTRAINT ORG04_Currency_CurrencyCode_UN UNIQUE (CurrencyCode);
ALTER TABLE ORG04_Currency ADD CONSTRAINT ORG04_Currency_CK1 CHECK (REGEXP_LIKE(CurrencyCode, '^[A-Z]{3}$'));
ALTER TABLE ORG04_ContractType ADD CONSTRAINT ORG04_ContractType_PK PRIMARY KEY (ContractTypeKey);
ALTER TABLE ORG04_ContractType ADD CONSTRAINT ORG04_ContractType_ContractTypeName_UN UNIQUE (ContractTypeName);
ALTER TABLE ORG04_SalaryPeriod ADD CONSTRAINT ORG04_SalaryPeriod_PK PRIMARY KEY (SalaryPeriodKey);
ALTER TABLE ORG04_SalaryPeriod ADD CONSTRAINT ORG04_SalaryPeriod_SalaryPeriodName_UN UNIQUE (SalaryPeriodName);
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_PK PRIMARY KEY (PostingSalaryKey);
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_IsGross_CK CHECK (IsGross IN (0, 1));
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_CK1 CHECK (SalaryFrom IS NULL OR SalaryTo IS NULL OR SalaryFrom <= SalaryTo);
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_CK2 CHECK (SalaryFrom >= 0 AND SalaryTo >= 0);
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_CK3 CHECK ((SalaryFrom IS NULL AND SalaryTo IS NULL) OR (CurrencyKey IS NOT NULL AND SalaryPeriodKey IS NOT NULL));
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_CK4 CHECK (ValidTo IS NULL OR ValidTo > ValidFrom);
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_CK5 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG04_PostingBenefit ADD CONSTRAINT ORG04_PostingBenefit_PK PRIMARY KEY (PostingBenefitKey);
ALTER TABLE ORG04_PostingBenefit ADD CONSTRAINT ORG04_PostingBenefit_UN UNIQUE (JobPostingKey, BenefitKey);
ALTER TABLE ORG04_Benefit ADD CONSTRAINT ORG04_Benefit_PK PRIMARY KEY (BenefitKey);
ALTER TABLE ORG04_Benefit ADD CONSTRAINT ORG04_Benefit_BenefitName_UN UNIQUE (BenefitName);
ALTER TABLE ORG04_BenefitCategory ADD CONSTRAINT ORG04_BenefitCategory_PK PRIMARY KEY (BenefitCategoryKey);
ALTER TABLE ORG04_BenefitCategory ADD CONSTRAINT ORG04_BenefitCategory_BenefitCategoryName_UN UNIQUE (BenefitCategoryName);

ALTER TABLE ORG04_JobPosting ADD CONSTRAINT ORG04_JobPosting_PostingStatus_FK FOREIGN KEY (PostingStatusKey) REFERENCES ORG04_PostingStatus (PostingStatusKey);
ALTER TABLE ORG04_PostingSeniority ADD CONSTRAINT ORG04_PostingSeniority_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG04_PostingSeniority ADD CONSTRAINT ORG04_PostingSeniority_SeniorityLevel_FK FOREIGN KEY (SeniorityLevelKey) REFERENCES ORG04_SeniorityLevel (SeniorityLevelKey);
ALTER TABLE ORG04_PostingWorkMode ADD CONSTRAINT ORG04_PostingWorkMode_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG04_PostingWorkMode ADD CONSTRAINT ORG04_PostingWorkMode_WorkMode_FK FOREIGN KEY (WorkModeKey) REFERENCES ORG04_WorkMode (WorkModeKey);
ALTER TABLE ORG04_PostingLocation ADD CONSTRAINT ORG04_PostingLocation_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG04_PostingLocation ADD CONSTRAINT ORG04_PostingLocation_Location_FK FOREIGN KEY (LocationKey) REFERENCES ORG04_Location (LocationKey);
ALTER TABLE ORG04_Location ADD CONSTRAINT ORG04_Location_Region_FK FOREIGN KEY (RegionKey) REFERENCES ORG04_Region (RegionKey);
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_ContractType_FK FOREIGN KEY (ContractTypeKey) REFERENCES ORG04_ContractType (ContractTypeKey);
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_Currency_FK FOREIGN KEY (CurrencyKey) REFERENCES ORG04_Currency (CurrencyKey);
ALTER TABLE ORG04_PostingSalary ADD CONSTRAINT ORG04_PostingSalary_SalaryPeriod_FK FOREIGN KEY (SalaryPeriodKey) REFERENCES ORG04_SalaryPeriod (SalaryPeriodKey);
ALTER TABLE ORG04_PostingBenefit ADD CONSTRAINT ORG04_PostingBenefit_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG04_PostingBenefit ADD CONSTRAINT ORG04_PostingBenefit_Benefit_FK FOREIGN KEY (BenefitKey) REFERENCES ORG04_Benefit (BenefitKey);
ALTER TABLE ORG04_Benefit ADD CONSTRAINT ORG04_Benefit_BenefitCategory_FK FOREIGN KEY (BenefitCategoryKey) REFERENCES ORG04_BenefitCategory (BenefitCategoryKey);

-- Organizm 5: Treść, wymagania, historia i powtórki ogłoszeń
-- Wymagania i obowiązki, wersje treści i zdarzenia ogłoszenia, podobne ogłoszenia i ich rodziny.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Wersja do Oracle SQL Developer Data Modeler (File → Import → DDL File): bez przykładowych wierszy
-- i bez indeksów warunkowych (nie są potrzebne do diagramu).
-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.

CREATE TABLE ORG05_RequirementLevel (
    RequirementLevelKey   NUMBER(1)     NOT NULL,
    RequirementLevelName  VARCHAR2(20)  NOT NULL
);

CREATE TABLE ORG05_PostingResponsibility (
    PostingResponsibilityKey  NUMBER(9)      NOT NULL,
    JobPostingKey             NUMBER(9)      NOT NULL,
    ResponsibilityText        VARCHAR2(400)  NOT NULL,
    ExtractionMethodKey       NUMBER(2)      NOT NULL
);

CREATE TABLE ORG05_ProficiencyLevel (
    ProficiencyLevelKey   NUMBER(3)     NOT NULL,
    ProficiencyLevelName  VARCHAR2(40)  NOT NULL,
    SkillCategoryKey      NUMBER(2)     NOT NULL,
    ProficiencyRank       NUMBER(2)     NOT NULL
);

CREATE TABLE ORG05_PostingRequirement (
    PostingRequirementKey  NUMBER(9)  NOT NULL,
    JobPostingKey          NUMBER(9)  NOT NULL,
    SkillKey               NUMBER(5)  NOT NULL,
    RequirementLevelKey    NUMBER(1)  NOT NULL,
    ProficiencyLevelKey    NUMBER(3),
    MinYearsExperience     NUMBER(2),
    ExtractionMethodKey    NUMBER(2)  NOT NULL
);

CREATE TABLE ORG05_ExtractionMethod (
    ExtractionMethodKey   NUMBER(2)     NOT NULL,
    ExtractionMethodName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG05_SkillCategory (
    SkillCategoryKey   NUMBER(2)     NOT NULL,
    SkillCategoryName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG05_Skill (
    SkillKey          NUMBER(5)     NOT NULL,
    SkillName         VARCHAR2(80)  NOT NULL,
    SkillCategoryKey  NUMBER(2)     NOT NULL
);

CREATE TABLE ORG05_SkillSynonym (
    SkillSynonymKey  NUMBER(6)     NOT NULL,
    SkillKey         NUMBER(5)     NOT NULL,
    SynonymText      VARCHAR2(80)  NOT NULL
);

CREATE TABLE ORG05_EventSource (
    EventSourceKey   NUMBER(1)     NOT NULL,
    EventSourceName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG05_PostingEventType (
    PostingEventTypeKey   NUMBER(2)     NOT NULL,
    PostingEventTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG05_PostingEvent (
    PostingEventKey      NUMBER(10)  NOT NULL,
    JobPostingKey        NUMBER(9)   NOT NULL,
    PostingEventTypeKey  NUMBER(2)   NOT NULL,
    EventSourceKey       NUMBER(1)   NOT NULL,
    OccurredAt           TIMESTAMP   NOT NULL,
    DataDeliveryKey      NUMBER(10),
    AppUserKey           NUMBER(8)
);

CREATE TABLE ORG05_PostingVersion (
    PostingVersionKey  NUMBER(9)      NOT NULL,
    JobPostingKey      NUMBER(9)      NOT NULL,
    VersionNumber      NUMBER(3)      NOT NULL,
    VersionTitle       VARCHAR2(200)  NOT NULL,
    OriginalText       CLOB           NOT NULL,
    CleanText          CLOB,
    TextHash           VARCHAR2(64)   NOT NULL,
    ValidFrom          TIMESTAMP      NOT NULL,
    ValidTo            TIMESTAMP,
    IsCurrent          NUMBER(1)      NOT NULL
);

CREATE TABLE ORG05_BoilerplatePattern (
    BoilerplatePatternKey  NUMBER(6)       NOT NULL,
    BoilerplateTypeKey     NUMBER(2)       NOT NULL,
    PatternText            VARCHAR2(1000)  NOT NULL,
    EmployerKey            NUMBER(7)
);

CREATE TABLE ORG05_VersionBoilerplate (
    VersionBoilerplateKey  NUMBER(10)  NOT NULL,
    PostingVersionKey      NUMBER(9)   NOT NULL,
    BoilerplatePatternKey  NUMBER(6)   NOT NULL
);

CREATE TABLE ORG05_BoilerplateType (
    BoilerplateTypeKey   NUMBER(2)     NOT NULL,
    BoilerplateTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG05_SimilarityType (
    SimilarityTypeKey   NUMBER(2)     NOT NULL,
    SimilarityTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG05_SimilarityMethod (
    SimilarityMethodKey   NUMBER(2)     NOT NULL,
    SimilarityMethodName  VARCHAR2(60)  NOT NULL
);

CREATE TABLE ORG05_SimilarityMethodVersion (
    SimilarityMethodVersionKey  NUMBER(3)     NOT NULL,
    SimilarityMethodKey         NUMBER(2)     NOT NULL,
    VersionLabel                VARCHAR2(20)  NOT NULL,
    ValidFrom                   DATE          NOT NULL,
    ValidTo                     DATE,
    IsCurrent                   NUMBER(1)     NOT NULL
);

CREATE TABLE ORG05_SimilarityPair (
    SimilarityPairKey           NUMBER(10)   NOT NULL,
    FirstJobPostingKey          NUMBER(9)    NOT NULL,
    SecondJobPostingKey         NUMBER(9)    NOT NULL,
    SimilarityTypeKey           NUMBER(2)    NOT NULL,
    SimilarityMethodVersionKey  NUMBER(3)    NOT NULL,
    SimilarityScore             NUMBER(4,3)  NOT NULL,
    DetectedAt                  TIMESTAMP    NOT NULL
);

CREATE TABLE ORG05_FamilyMember (
    FamilyMemberKey   NUMBER(9)  NOT NULL,
    PostingFamilyKey  NUMBER(8)  NOT NULL,
    JobPostingKey     NUMBER(9)  NOT NULL,
    AddedAt           TIMESTAMP  NOT NULL,
    RemovedAt         TIMESTAMP,
    IsCurrent         NUMBER(1)  NOT NULL
);

CREATE TABLE ORG05_PostingFamily (
    PostingFamilyKey  NUMBER(8)      NOT NULL,
    EmployerKey       NUMBER(7)      NOT NULL,
    FamilyLabel       VARCHAR2(200)  NOT NULL,
    FirstSeenDate     DATE           NOT NULL,
    LastSeenDate      DATE           NOT NULL
);

CREATE TABLE ORG05_FamilyLifecycle (
    FamilyLifecycleKey     NUMBER(10)  NOT NULL,
    PostingFamilyKey       NUMBER(8)   NOT NULL,
    CalculatedOn           DATE        NOT NULL,
    PublicationCount       NUMBER(4)   NOT NULL,
    VisibleDays            NUMBER(5)   NOT NULL,
    GapCount               NUMBER(4)   NOT NULL,
    RefreshCount           NUMBER(5)   NOT NULL,
    PlatformCount          NUMBER(3)   NOT NULL,
    SeniorityVariantCount  NUMBER(2)   NOT NULL
);

COMMENT ON TABLE ORG05_RequirementLevel IS 'Ważność wymagania.';
COMMENT ON COLUMN ORG05_RequirementLevel.RequirementLevelKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_RequirementLevel.RequirementLevelName IS 'Nazwa ważności';

COMMENT ON TABLE ORG05_PostingResponsibility IS 'Obowiązek opisany w ogłoszeniu.';
COMMENT ON COLUMN ORG05_PostingResponsibility.PostingResponsibilityKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_PostingResponsibility.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG05_PostingResponsibility.ResponsibilityText IS 'Treść obowiązku';
COMMENT ON COLUMN ORG05_PostingResponsibility.ExtractionMethodKey IS 'Skąd wiemy';

COMMENT ON TABLE ORG05_ProficiencyLevel IS 'Poziom znajomości – każda grupa umiejętności ma własną skalę.';
COMMENT ON COLUMN ORG05_ProficiencyLevel.ProficiencyLevelKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_ProficiencyLevel.ProficiencyLevelName IS 'Nazwa poziomu, np. B2';
COMMENT ON COLUMN ORG05_ProficiencyLevel.SkillCategoryKey IS 'Dla jakiej grupy umiejętności';
COMMENT ON COLUMN ORG05_ProficiencyLevel.ProficiencyRank IS 'Kolejność w skali (1 = najniższy)';

COMMENT ON TABLE ORG05_PostingRequirement IS 'Wymaganie w ogłoszeniu.';
COMMENT ON COLUMN ORG05_PostingRequirement.PostingRequirementKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_PostingRequirement.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG05_PostingRequirement.SkillKey IS 'Umiejętność';
COMMENT ON COLUMN ORG05_PostingRequirement.RequirementLevelKey IS 'Wymagane czy mile widziane';
COMMENT ON COLUMN ORG05_PostingRequirement.ProficiencyLevelKey IS 'Poziom (bywa niepodany)';
COMMENT ON COLUMN ORG05_PostingRequirement.MinYearsExperience IS 'Minimalne doświadczenie w latach';
COMMENT ON COLUMN ORG05_PostingRequirement.ExtractionMethodKey IS 'Skąd wiemy';

COMMENT ON TABLE ORG05_ExtractionMethod IS 'Skąd pochodzi informacja.';
COMMENT ON COLUMN ORG05_ExtractionMethod.ExtractionMethodKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_ExtractionMethod.ExtractionMethodName IS 'Nazwa źródła informacji';

COMMENT ON TABLE ORG05_SkillCategory IS 'Grupa umiejętności.';
COMMENT ON COLUMN ORG05_SkillCategory.SkillCategoryKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_SkillCategory.SkillCategoryName IS 'Nazwa grupy';

COMMENT ON TABLE ORG05_Skill IS 'Umiejętność albo kwalifikacja.';
COMMENT ON COLUMN ORG05_Skill.SkillKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_Skill.SkillName IS 'Nazwa';
COMMENT ON COLUMN ORG05_Skill.SkillCategoryKey IS 'Grupa';

COMMENT ON TABLE ORG05_SkillSynonym IS 'Inny zapis tej samej umiejętności.';
COMMENT ON COLUMN ORG05_SkillSynonym.SkillSynonymKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_SkillSynonym.SkillKey IS 'Umiejętność';
COMMENT ON COLUMN ORG05_SkillSynonym.SynonymText IS 'Zapis spotykany w ogłoszeniach';

COMMENT ON TABLE ORG05_EventSource IS 'Kto powiedział nam o zdarzeniu.';
COMMENT ON COLUMN ORG05_EventSource.EventSourceKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_EventSource.EventSourceName IS 'Nazwa źródła zdarzenia';

COMMENT ON TABLE ORG05_PostingEventType IS 'Rodzaj zdarzenia w życiu ogłoszenia.';
COMMENT ON COLUMN ORG05_PostingEventType.PostingEventTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_PostingEventType.PostingEventTypeName IS 'Nazwa zdarzenia';

COMMENT ON TABLE ORG05_PostingEvent IS 'Zdarzenie w życiu ogłoszenia – tylko dopisujemy, nic nie zmieniamy.';
COMMENT ON COLUMN ORG05_PostingEvent.PostingEventKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_PostingEvent.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG05_PostingEvent.PostingEventTypeKey IS 'Co się stało';
COMMENT ON COLUMN ORG05_PostingEvent.EventSourceKey IS 'Skąd wiemy';
COMMENT ON COLUMN ORG05_PostingEvent.OccurredAt IS 'Kiedy';
COMMENT ON COLUMN ORG05_PostingEvent.DataDeliveryKey IS 'W której dostawie przyszła informacja';
COMMENT ON COLUMN ORG05_PostingEvent.AppUserKey IS 'Kto wpisał zdarzenie ręcznie (puste = platforma albo program)';

COMMENT ON TABLE ORG05_PostingVersion IS 'Wersja treści ogłoszenia – każda edycja to nowy wiersz, aktualna jest jedna.';
COMMENT ON COLUMN ORG05_PostingVersion.PostingVersionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_PostingVersion.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG05_PostingVersion.VersionNumber IS 'Numer wersji (1, 2, 3…)';
COMMENT ON COLUMN ORG05_PostingVersion.VersionTitle IS 'Tytuł w tej wersji';
COMMENT ON COLUMN ORG05_PostingVersion.OriginalText IS 'Treść tak, jak przyszła';
COMMENT ON COLUMN ORG05_PostingVersion.CleanText IS 'Treść bez stopek i klauzul';
COMMENT ON COLUMN ORG05_PostingVersion.TextHash IS 'Skrót treści – szybkie porównanie wersji';
COMMENT ON COLUMN ORG05_PostingVersion.ValidFrom IS 'Od kiedy treść była taka';
COMMENT ON COLUMN ORG05_PostingVersion.ValidTo IS 'Do kiedy (puste = aktualna)';
COMMENT ON COLUMN ORG05_PostingVersion.IsCurrent IS '1 = wersja aktualna';

COMMENT ON TABLE ORG05_BoilerplatePattern IS 'Powtarzalny fragment tekstu do rozpoznania w ogłoszeniach.';
COMMENT ON COLUMN ORG05_BoilerplatePattern.BoilerplatePatternKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_BoilerplatePattern.BoilerplateTypeKey IS 'Rodzaj fragmentu';
COMMENT ON COLUMN ORG05_BoilerplatePattern.PatternText IS 'Treść albo wzorzec fragmentu';
COMMENT ON COLUMN ORG05_BoilerplatePattern.EmployerKey IS 'Firma, której to fragment (puste = wzorzec ogólny)';

COMMENT ON TABLE ORG05_VersionBoilerplate IS 'Fragment znaleziony w wersji ogłoszenia – tabela łącząca.';
COMMENT ON COLUMN ORG05_VersionBoilerplate.VersionBoilerplateKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_VersionBoilerplate.PostingVersionKey IS 'Wersja ogłoszenia';
COMMENT ON COLUMN ORG05_VersionBoilerplate.BoilerplatePatternKey IS 'Znaleziony fragment';

COMMENT ON TABLE ORG05_BoilerplateType IS 'Rodzaj powtarzalnego fragmentu.';
COMMENT ON COLUMN ORG05_BoilerplateType.BoilerplateTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_BoilerplateType.BoilerplateTypeName IS 'Nazwa rodzaju fragmentu';

COMMENT ON TABLE ORG05_SimilarityType IS 'Rodzaj powtórki.';
COMMENT ON COLUMN ORG05_SimilarityType.SimilarityTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_SimilarityType.SimilarityTypeName IS 'Nazwa rodzaju powtórki';

COMMENT ON TABLE ORG05_SimilarityMethod IS 'Metoda liczenia podobieństwa – nazwa wybierana z listy.';
COMMENT ON COLUMN ORG05_SimilarityMethod.SimilarityMethodKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_SimilarityMethod.SimilarityMethodName IS 'Nazwa metody';

COMMENT ON TABLE ORG05_SimilarityMethodVersion IS 'Wersja metody liczenia podobieństwa – z jednej wersji każdej metody korzystamy teraz.';
COMMENT ON COLUMN ORG05_SimilarityMethodVersion.SimilarityMethodVersionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_SimilarityMethodVersion.SimilarityMethodKey IS 'Metoda';
COMMENT ON COLUMN ORG05_SimilarityMethodVersion.VersionLabel IS 'Wersja, np. 1.0';
COMMENT ON COLUMN ORG05_SimilarityMethodVersion.ValidFrom IS 'Od kiedy używana';
COMMENT ON COLUMN ORG05_SimilarityMethodVersion.ValidTo IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG05_SimilarityMethodVersion.IsCurrent IS '1 = wersja używana teraz';

COMMENT ON TABLE ORG05_SimilarityPair IS 'Para podobnych ogłoszeń – dwa klucze obce do tej samej tabeli.';
COMMENT ON COLUMN ORG05_SimilarityPair.SimilarityPairKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_SimilarityPair.FirstJobPostingKey IS 'Pierwsze ogłoszenie (wcześniejsze)';
COMMENT ON COLUMN ORG05_SimilarityPair.SecondJobPostingKey IS 'Drugie ogłoszenie';
COMMENT ON COLUMN ORG05_SimilarityPair.SimilarityTypeKey IS 'Rodzaj powtórki';
COMMENT ON COLUMN ORG05_SimilarityPair.SimilarityMethodVersionKey IS 'Metoda w konkretnej wersji';
COMMENT ON COLUMN ORG05_SimilarityPair.SimilarityScore IS 'Podobieństwo od 0 do 1';
COMMENT ON COLUMN ORG05_SimilarityPair.DetectedAt IS 'Kiedy wykryto';

COMMENT ON TABLE ORG05_FamilyMember IS 'Ogłoszenie w rodzinie – przypisanie w czasie; w danej chwili ogłoszenie jest najwyżej w jednej rodzinie.';
COMMENT ON COLUMN ORG05_FamilyMember.FamilyMemberKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_FamilyMember.PostingFamilyKey IS 'Rodzina';
COMMENT ON COLUMN ORG05_FamilyMember.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG05_FamilyMember.AddedAt IS 'Kiedy dołączono do rodziny';
COMMENT ON COLUMN ORG05_FamilyMember.RemovedAt IS 'Kiedy przeniesiono do innej rodziny (puste = nadal)';
COMMENT ON COLUMN ORG05_FamilyMember.IsCurrent IS '1 = członkostwo aktualne';

COMMENT ON TABLE ORG05_PostingFamily IS 'Rodzina ogłoszeń – to samo stanowisko jednej firmy w czasie.';
COMMENT ON COLUMN ORG05_PostingFamily.PostingFamilyKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_PostingFamily.EmployerKey IS 'Firma';
COMMENT ON COLUMN ORG05_PostingFamily.FamilyLabel IS 'Opis stanowiska, np. „Księgowa, Kraków”';
COMMENT ON COLUMN ORG05_PostingFamily.FirstSeenDate IS 'Pierwsza publikacja';
COMMENT ON COLUMN ORG05_PostingFamily.LastSeenDate IS 'Ostatnia publikacja';

COMMENT ON TABLE ORG05_FamilyLifecycle IS 'Historia rodziny policzona na dany dzień.';
COMMENT ON COLUMN ORG05_FamilyLifecycle.FamilyLifecycleKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG05_FamilyLifecycle.PostingFamilyKey IS 'Rodzina';
COMMENT ON COLUMN ORG05_FamilyLifecycle.CalculatedOn IS 'Dzień obliczenia';
COMMENT ON COLUMN ORG05_FamilyLifecycle.PublicationCount IS 'Ile razy publikowano';
COMMENT ON COLUMN ORG05_FamilyLifecycle.VisibleDays IS 'Ile dni łącznie było widoczne';
COMMENT ON COLUMN ORG05_FamilyLifecycle.GapCount IS 'Ile razy znikało i wracało';
COMMENT ON COLUMN ORG05_FamilyLifecycle.RefreshCount IS 'Ile razy odświeżano';
COMMENT ON COLUMN ORG05_FamilyLifecycle.PlatformCount IS 'Na ilu platformach';
COMMENT ON COLUMN ORG05_FamilyLifecycle.SeniorityVariantCount IS 'Ile różnych poziomów stanowiska';

ALTER TABLE ORG05_RequirementLevel ADD CONSTRAINT ORG05_RequirementLevel_PK PRIMARY KEY (RequirementLevelKey);
ALTER TABLE ORG05_RequirementLevel ADD CONSTRAINT ORG05_RequirementLevel_RequirementLevelName_UN UNIQUE (RequirementLevelName);
ALTER TABLE ORG05_PostingResponsibility ADD CONSTRAINT ORG05_PostingResponsibility_PK PRIMARY KEY (PostingResponsibilityKey);
ALTER TABLE ORG05_ProficiencyLevel ADD CONSTRAINT ORG05_ProficiencyLevel_PK PRIMARY KEY (ProficiencyLevelKey);
ALTER TABLE ORG05_ProficiencyLevel ADD CONSTRAINT ORG05_ProficiencyLevel_UN UNIQUE (SkillCategoryKey, ProficiencyLevelName);
ALTER TABLE ORG05_PostingRequirement ADD CONSTRAINT ORG05_PostingRequirement_PK PRIMARY KEY (PostingRequirementKey);
ALTER TABLE ORG05_PostingRequirement ADD CONSTRAINT ORG05_PostingRequirement_UN UNIQUE (JobPostingKey, SkillKey);
ALTER TABLE ORG05_PostingRequirement ADD CONSTRAINT ORG05_PostingRequirement_CK1 CHECK (MinYearsExperience >= 0);
ALTER TABLE ORG05_ExtractionMethod ADD CONSTRAINT ORG05_ExtractionMethod_PK PRIMARY KEY (ExtractionMethodKey);
ALTER TABLE ORG05_ExtractionMethod ADD CONSTRAINT ORG05_ExtractionMethod_ExtractionMethodName_UN UNIQUE (ExtractionMethodName);
ALTER TABLE ORG05_SkillCategory ADD CONSTRAINT ORG05_SkillCategory_PK PRIMARY KEY (SkillCategoryKey);
ALTER TABLE ORG05_SkillCategory ADD CONSTRAINT ORG05_SkillCategory_SkillCategoryName_UN UNIQUE (SkillCategoryName);
ALTER TABLE ORG05_Skill ADD CONSTRAINT ORG05_Skill_PK PRIMARY KEY (SkillKey);
ALTER TABLE ORG05_Skill ADD CONSTRAINT ORG05_Skill_SkillName_UN UNIQUE (SkillName);
ALTER TABLE ORG05_SkillSynonym ADD CONSTRAINT ORG05_SkillSynonym_PK PRIMARY KEY (SkillSynonymKey);
ALTER TABLE ORG05_SkillSynonym ADD CONSTRAINT ORG05_SkillSynonym_SynonymText_UN UNIQUE (SynonymText);
ALTER TABLE ORG05_EventSource ADD CONSTRAINT ORG05_EventSource_PK PRIMARY KEY (EventSourceKey);
ALTER TABLE ORG05_EventSource ADD CONSTRAINT ORG05_EventSource_EventSourceName_UN UNIQUE (EventSourceName);
ALTER TABLE ORG05_PostingEventType ADD CONSTRAINT ORG05_PostingEventType_PK PRIMARY KEY (PostingEventTypeKey);
ALTER TABLE ORG05_PostingEventType ADD CONSTRAINT ORG05_PostingEventType_PostingEventTypeName_UN UNIQUE (PostingEventTypeName);
ALTER TABLE ORG05_PostingEvent ADD CONSTRAINT ORG05_PostingEvent_PK PRIMARY KEY (PostingEventKey);
ALTER TABLE ORG05_PostingVersion ADD CONSTRAINT ORG05_PostingVersion_PK PRIMARY KEY (PostingVersionKey);
ALTER TABLE ORG05_PostingVersion ADD CONSTRAINT ORG05_PostingVersion_UN UNIQUE (JobPostingKey, VersionNumber);
ALTER TABLE ORG05_PostingVersion ADD CONSTRAINT ORG05_PostingVersion_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG05_PostingVersion ADD CONSTRAINT ORG05_PostingVersion_CK1 CHECK (ValidTo IS NULL OR ValidTo > ValidFrom);
ALTER TABLE ORG05_PostingVersion ADD CONSTRAINT ORG05_PostingVersion_CK2 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG05_BoilerplatePattern ADD CONSTRAINT ORG05_BoilerplatePattern_PK PRIMARY KEY (BoilerplatePatternKey);
ALTER TABLE ORG05_VersionBoilerplate ADD CONSTRAINT ORG05_VersionBoilerplate_PK PRIMARY KEY (VersionBoilerplateKey);
ALTER TABLE ORG05_VersionBoilerplate ADD CONSTRAINT ORG05_VersionBoilerplate_UN UNIQUE (PostingVersionKey, BoilerplatePatternKey);
ALTER TABLE ORG05_BoilerplateType ADD CONSTRAINT ORG05_BoilerplateType_PK PRIMARY KEY (BoilerplateTypeKey);
ALTER TABLE ORG05_BoilerplateType ADD CONSTRAINT ORG05_BoilerplateType_BoilerplateTypeName_UN UNIQUE (BoilerplateTypeName);
ALTER TABLE ORG05_SimilarityType ADD CONSTRAINT ORG05_SimilarityType_PK PRIMARY KEY (SimilarityTypeKey);
ALTER TABLE ORG05_SimilarityType ADD CONSTRAINT ORG05_SimilarityType_SimilarityTypeName_UN UNIQUE (SimilarityTypeName);
ALTER TABLE ORG05_SimilarityMethod ADD CONSTRAINT ORG05_SimilarityMethod_PK PRIMARY KEY (SimilarityMethodKey);
ALTER TABLE ORG05_SimilarityMethod ADD CONSTRAINT ORG05_SimilarityMethod_SimilarityMethodName_UN UNIQUE (SimilarityMethodName);
ALTER TABLE ORG05_SimilarityMethodVersion ADD CONSTRAINT ORG05_SimilarityMethodVersion_PK PRIMARY KEY (SimilarityMethodVersionKey);
ALTER TABLE ORG05_SimilarityMethodVersion ADD CONSTRAINT ORG05_SimilarityMethodVersion_UN UNIQUE (SimilarityMethodKey, VersionLabel);
ALTER TABLE ORG05_SimilarityMethodVersion ADD CONSTRAINT ORG05_SimilarityMethodVersion_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG05_SimilarityMethodVersion ADD CONSTRAINT ORG05_SimilarityMethodVersion_CK1 CHECK (ValidTo IS NULL OR ValidTo >= ValidFrom);
ALTER TABLE ORG05_SimilarityMethodVersion ADD CONSTRAINT ORG05_SimilarityMethodVersion_CK2 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG05_SimilarityPair ADD CONSTRAINT ORG05_SimilarityPair_PK PRIMARY KEY (SimilarityPairKey);
ALTER TABLE ORG05_SimilarityPair ADD CONSTRAINT ORG05_SimilarityPair_UN UNIQUE (FirstJobPostingKey, SecondJobPostingKey, SimilarityMethodVersionKey);
ALTER TABLE ORG05_SimilarityPair ADD CONSTRAINT ORG05_SimilarityPair_CK1 CHECK (FirstJobPostingKey < SecondJobPostingKey);
ALTER TABLE ORG05_SimilarityPair ADD CONSTRAINT ORG05_SimilarityPair_CK2 CHECK (SimilarityScore BETWEEN 0 AND 1);
ALTER TABLE ORG05_FamilyMember ADD CONSTRAINT ORG05_FamilyMember_PK PRIMARY KEY (FamilyMemberKey);
ALTER TABLE ORG05_FamilyMember ADD CONSTRAINT ORG05_FamilyMember_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG05_FamilyMember ADD CONSTRAINT ORG05_FamilyMember_CK1 CHECK (RemovedAt IS NULL OR RemovedAt >= AddedAt);
ALTER TABLE ORG05_FamilyMember ADD CONSTRAINT ORG05_FamilyMember_CK2 CHECK (IsCurrent = 1 OR RemovedAt IS NOT NULL);
ALTER TABLE ORG05_PostingFamily ADD CONSTRAINT ORG05_PostingFamily_PK PRIMARY KEY (PostingFamilyKey);
ALTER TABLE ORG05_PostingFamily ADD CONSTRAINT ORG05_PostingFamily_CK1 CHECK (LastSeenDate >= FirstSeenDate);
ALTER TABLE ORG05_FamilyLifecycle ADD CONSTRAINT ORG05_FamilyLifecycle_PK PRIMARY KEY (FamilyLifecycleKey);
ALTER TABLE ORG05_FamilyLifecycle ADD CONSTRAINT ORG05_FamilyLifecycle_UN UNIQUE (PostingFamilyKey, CalculatedOn);
ALTER TABLE ORG05_FamilyLifecycle ADD CONSTRAINT ORG05_FamilyLifecycle_CK1 CHECK (PublicationCount >= 0 AND VisibleDays >= 0 AND GapCount >= 0 AND RefreshCount >= 0 AND PlatformCount >= 0 AND SeniorityVariantCount >= 0);

ALTER TABLE ORG05_PostingResponsibility ADD CONSTRAINT ORG05_PostingResponsibility_ExtractionMethod_FK FOREIGN KEY (ExtractionMethodKey) REFERENCES ORG05_ExtractionMethod (ExtractionMethodKey);
ALTER TABLE ORG05_ProficiencyLevel ADD CONSTRAINT ORG05_ProficiencyLevel_SkillCategory_FK FOREIGN KEY (SkillCategoryKey) REFERENCES ORG05_SkillCategory (SkillCategoryKey);
ALTER TABLE ORG05_PostingRequirement ADD CONSTRAINT ORG05_PostingRequirement_Skill_FK FOREIGN KEY (SkillKey) REFERENCES ORG05_Skill (SkillKey);
ALTER TABLE ORG05_PostingRequirement ADD CONSTRAINT ORG05_PostingRequirement_RequirementLevel_FK FOREIGN KEY (RequirementLevelKey) REFERENCES ORG05_RequirementLevel (RequirementLevelKey);
ALTER TABLE ORG05_PostingRequirement ADD CONSTRAINT ORG05_PostingRequirement_ProficiencyLevel_FK FOREIGN KEY (ProficiencyLevelKey) REFERENCES ORG05_ProficiencyLevel (ProficiencyLevelKey);
ALTER TABLE ORG05_PostingRequirement ADD CONSTRAINT ORG05_PostingRequirement_ExtractionMethod_FK FOREIGN KEY (ExtractionMethodKey) REFERENCES ORG05_ExtractionMethod (ExtractionMethodKey);
ALTER TABLE ORG05_Skill ADD CONSTRAINT ORG05_Skill_SkillCategory_FK FOREIGN KEY (SkillCategoryKey) REFERENCES ORG05_SkillCategory (SkillCategoryKey);
ALTER TABLE ORG05_SkillSynonym ADD CONSTRAINT ORG05_SkillSynonym_Skill_FK FOREIGN KEY (SkillKey) REFERENCES ORG05_Skill (SkillKey);
ALTER TABLE ORG05_PostingEvent ADD CONSTRAINT ORG05_PostingEvent_PostingEventType_FK FOREIGN KEY (PostingEventTypeKey) REFERENCES ORG05_PostingEventType (PostingEventTypeKey);
ALTER TABLE ORG05_PostingEvent ADD CONSTRAINT ORG05_PostingEvent_EventSource_FK FOREIGN KEY (EventSourceKey) REFERENCES ORG05_EventSource (EventSourceKey);
ALTER TABLE ORG05_BoilerplatePattern ADD CONSTRAINT ORG05_BoilerplatePattern_BoilerplateType_FK FOREIGN KEY (BoilerplateTypeKey) REFERENCES ORG05_BoilerplateType (BoilerplateTypeKey);
ALTER TABLE ORG05_VersionBoilerplate ADD CONSTRAINT ORG05_VersionBoilerplate_PostingVersion_FK FOREIGN KEY (PostingVersionKey) REFERENCES ORG05_PostingVersion (PostingVersionKey);
ALTER TABLE ORG05_VersionBoilerplate ADD CONSTRAINT ORG05_VersionBoilerplate_BoilerplatePattern_FK FOREIGN KEY (BoilerplatePatternKey) REFERENCES ORG05_BoilerplatePattern (BoilerplatePatternKey);
ALTER TABLE ORG05_SimilarityMethodVersion ADD CONSTRAINT ORG05_SimilarityMethodVersion_SimilarityMethod_FK FOREIGN KEY (SimilarityMethodKey) REFERENCES ORG05_SimilarityMethod (SimilarityMethodKey);
ALTER TABLE ORG05_SimilarityPair ADD CONSTRAINT ORG05_SimilarityPair_SimilarityType_FK FOREIGN KEY (SimilarityTypeKey) REFERENCES ORG05_SimilarityType (SimilarityTypeKey);
ALTER TABLE ORG05_SimilarityPair ADD CONSTRAINT ORG05_SimilarityPair_SimilarityMethodVersion_FK FOREIGN KEY (SimilarityMethodVersionKey) REFERENCES ORG05_SimilarityMethodVersion (SimilarityMethodVersionKey);
ALTER TABLE ORG05_FamilyMember ADD CONSTRAINT ORG05_FamilyMember_PostingFamily_FK FOREIGN KEY (PostingFamilyKey) REFERENCES ORG05_PostingFamily (PostingFamilyKey);
ALTER TABLE ORG05_FamilyLifecycle ADD CONSTRAINT ORG05_FamilyLifecycle_PostingFamily_FK FOREIGN KEY (PostingFamilyKey) REFERENCES ORG05_PostingFamily (PostingFamilyKey);

-- Organizm 6: Użytkownik nakładki, aplikacje i odpowiedzi firm
-- Konto osoby szukającej pracy (imię, nazwisko, e-mail), logowania i zgody, jej aplikacje, przypomnienia e-mailem i zgłoszenia, czy firma odpowiedziała.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Wersja do Oracle SQL Developer Data Modeler (File → Import → DDL File): bez przykładowych wierszy
-- i bez indeksów warunkowych (nie są potrzebne do diagramu).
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

-- Organizm 7: Weryfikacja zgłoszeń i nadużycia
-- Cztery sprawdzenia każdego zgłoszenia, ocena z wagą i wykrywanie fal fałszywych zgłoszeń.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Wersja do Oracle SQL Developer Data Modeler (File → Import → DDL File): bez przykładowych wierszy
-- i bez indeksów warunkowych (nie są potrzebne do diagramu).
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

-- Organizm 8: Trust Score, karta firmy i publikacja
-- Sygnały o firmie z punktami, Trust Score z powodami, publikacja wyniku, karta firmy i karta ogłoszenia (to widzi użytkownik nakładki), odznaka przy ofercie i raporty publiczne.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Wersja do Oracle SQL Developer Data Modeler (File → Import → DDL File): bez przykładowych wierszy
-- i bez indeksów warunkowych (nie są potrzebne do diagramu).
-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.

CREATE TABLE ORG08_SignalGroup (
    SignalGroupKey   NUMBER(2)     NOT NULL,
    SignalGroupName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG08_SignalSnapshot (
    SignalSnapshotKey  NUMBER(10)  NOT NULL,
    EmployerKey        NUMBER(7)   NOT NULL,
    SnapshotDate       DATE        NOT NULL
);

CREATE TABLE ORG08_SignalValue (
    SignalValueKey      NUMBER(11)    NOT NULL,
    SignalSnapshotKey   NUMBER(10)    NOT NULL,
    SignalTypeKey       NUMBER(3)     NOT NULL,
    SignalNumericValue  NUMBER(12,4)  NOT NULL,
    BasedOnCount        NUMBER(7),
    PointsValue         NUMBER(5,2)   NOT NULL
);

CREATE TABLE ORG08_SignalType (
    SignalTypeKey      NUMBER(3)      NOT NULL,
    SignalTypeName     VARCHAR2(80)   NOT NULL,
    SignalGroupKey     NUMBER(2)      NOT NULL,
    MeasureUnitKey     NUMBER(2)      NOT NULL,
    HigherIsBetter     NUMBER(1)      NOT NULL,
    SignalDescription  VARCHAR2(300),
    PointsFormula      VARCHAR2(120)  NOT NULL
);

CREATE TABLE ORG08_MeasureUnit (
    MeasureUnitKey     NUMBER(2)     NOT NULL,
    MeasureUnitName    VARCHAR2(40)  NOT NULL,
    MeasureUnitSymbol  VARCHAR2(10)
);

CREATE TABLE ORG08_ScoringMethodType (
    ScoringMethodTypeKey   NUMBER(1)     NOT NULL,
    ScoringMethodTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG08_ScoringMethod (
    ScoringMethodKey      NUMBER(3)     NOT NULL,
    ScoringMethodTypeKey  NUMBER(1)     NOT NULL,
    MethodVersion         VARCHAR2(20)  NOT NULL,
    ValidFrom             DATE          NOT NULL,
    ValidTo               DATE,
    IsCurrent             NUMBER(1)     NOT NULL
);

CREATE TABLE ORG08_ScoringWeight (
    ScoringWeightKey  NUMBER(5)    NOT NULL,
    ScoringMethodKey  NUMBER(3)    NOT NULL,
    SignalTypeKey     NUMBER(3)    NOT NULL,
    WeightValue       NUMBER(5,3)  NOT NULL
);

CREATE TABLE ORG08_TrustScore (
    TrustScoreKey         NUMBER(10)   NOT NULL,
    SignalSnapshotKey     NUMBER(10)   NOT NULL,
    ScoringMethodKey      NUMBER(3)    NOT NULL,
    ScoreValue            NUMBER(3)    NOT NULL,
    ScoreConfidence       NUMBER(3,2)  NOT NULL,
    ApplicationCountUsed  NUMBER(8)    NOT NULL,
    PostingCountUsed      NUMBER(7)    NOT NULL,
    SignalCountUsed       NUMBER(2)    NOT NULL,
    CalculatedAt          TIMESTAMP    NOT NULL
);

CREATE TABLE ORG08_ScoreReason (
    ScoreReasonKey  NUMBER(10)     NOT NULL,
    TrustScoreKey   NUMBER(10)     NOT NULL,
    SignalTypeKey   NUMBER(3)      NOT NULL,
    ReasonRank      NUMBER(1)      NOT NULL,
    ReasonText      VARCHAR2(300)  NOT NULL
);

CREATE TABLE ORG08_PublishedScore (
    PublishedScoreKey     NUMBER(9)   NOT NULL,
    EmployerKey           NUMBER(7)   NOT NULL,
    TrustScoreKey         NUMBER(10)  NOT NULL,
    PublicationStatusKey  NUMBER(2)   NOT NULL,
    PublishedFrom         TIMESTAMP   NOT NULL,
    PublishedTo           TIMESTAMP,
    IsCurrent             NUMBER(1)   NOT NULL
);

CREATE TABLE ORG08_PublicationStatus (
    PublicationStatusKey   NUMBER(2)     NOT NULL,
    PublicationStatusName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG08_EmployerScoreCard (
    EmployerScoreCardKey     NUMBER(7)      NOT NULL,
    EmployerKey              NUMBER(7)      NOT NULL,
    DisplayName              VARCHAR2(250)  NOT NULL,
    NIP                      VARCHAR2(10),
    RegistryStatusKey        NUMBER(2)      NOT NULL,
    PublishedScoreKey        NUMBER(9),
    TrustScoreValue          NUMBER(3),
    ScoreConfidence          NUMBER(3,2),
    BadgeLevelKey            NUMBER(1)      NOT NULL,
    PlatformCount            NUMBER(3)      NOT NULL,
    ActivePostingCount       NUMBER(6)      NOT NULL,
    PostingCount12M          NUMBER(7)      NOT NULL,
    RepostPercent            NUMBER(5,2)    NOT NULL,
    SalaryRangePercent       NUMBER(5,2)    NOT NULL,
    TrackedApplicationCount  NUMBER(8)      NOT NULL,
    ResponseCount            NUMBER(8)      NOT NULL,
    ResponseRatePercent      NUMBER(5,2),
    MedianDaysToResponse     NUMBER(4),
    SilenceCount             NUMBER(8)      NOT NULL,
    RejectionCount           NUMBER(8)      NOT NULL,
    HireCount                NUMBER(8)      NOT NULL,
    LastReportAt             TIMESTAMP,
    CardUpdatedAt            TIMESTAMP      NOT NULL
);

CREATE TABLE ORG08_PostingCard (
    PostingCardKey           NUMBER(9)  NOT NULL,
    JobPostingKey            NUMBER(9)  NOT NULL,
    EmployerKey              NUMBER(7),
    SourcePlatformKey        NUMBER(4)  NOT NULL,
    PostingFamilyKey         NUMBER(8),
    PublicationCount         NUMBER(4)  NOT NULL,
    FirstPublishedDate       DATE       NOT NULL,
    DaysVisible              NUMBER(5)  NOT NULL,
    HasSalaryRange           NUMBER(1)  NOT NULL,
    TrackedApplicationCount  NUMBER(7)  NOT NULL,
    ResponseCount            NUMBER(7)  NOT NULL,
    SilenceCount             NUMBER(7)  NOT NULL,
    BadgeLevelKey            NUMBER(1)  NOT NULL,
    CardUpdatedAt            TIMESTAMP  NOT NULL
);

CREATE TABLE ORG08_BadgeLevel (
    BadgeLevelKey   NUMBER(1)     NOT NULL,
    BadgeLevelName  VARCHAR2(40)  NOT NULL,
    MinScore        NUMBER(3),
    MaxScore        NUMBER(3)
);

CREATE TABLE ORG08_BadgeViewDaily (
    BadgeViewDailyKey  NUMBER(11)  NOT NULL,
    JobPostingKey      NUMBER(9)   NOT NULL,
    BadgeLevelKey      NUMBER(1)   NOT NULL,
    ViewDate           DATE        NOT NULL,
    ViewCount          NUMBER(9)   NOT NULL,
    DetailsClickCount  NUMBER(9)   NOT NULL
);

CREATE TABLE ORG08_PublicReportType (
    PublicReportTypeKey   NUMBER(2)     NOT NULL,
    PublicReportTypeName  VARCHAR2(40)  NOT NULL
);

CREATE TABLE ORG08_PublicReport (
    PublicReportKey      NUMBER(5)      NOT NULL,
    PublicReportTypeKey  NUMBER(2)      NOT NULL,
    ReportTitle          VARCHAR2(200)  NOT NULL,
    PeriodFrom           DATE           NOT NULL,
    PeriodTo             DATE           NOT NULL,
    PKDCodeKey           NUMBER(4),
    RegionKey            NUMBER(3)
);

CREATE TABLE ORG08_PublicReportVersion (
    PublicReportVersionKey  NUMBER(5)      NOT NULL,
    PublicReportKey         NUMBER(5)      NOT NULL,
    VersionNumber           NUMBER(2)      NOT NULL,
    PublishedAt             TIMESTAMP      NOT NULL,
    DocumentURL             VARCHAR2(300)  NOT NULL,
    AppUserKey              NUMBER(8)      NOT NULL,
    IsCurrent               NUMBER(1)      NOT NULL
);

CREATE TABLE ORG08_ReportFigure (
    ReportFigureKey         NUMBER(7)     NOT NULL,
    PublicReportVersionKey  NUMBER(5)     NOT NULL,
    SignalTypeKey           NUMBER(3)     NOT NULL,
    FigureValue             NUMBER(12,4)  NOT NULL,
    EmployerCount           NUMBER(7)     NOT NULL
);

COMMENT ON TABLE ORG08_SignalGroup IS 'Grupa sygnałów.';
COMMENT ON COLUMN ORG08_SignalGroup.SignalGroupKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_SignalGroup.SignalGroupName IS 'Nazwa grupy';

COMMENT ON TABLE ORG08_SignalSnapshot IS 'Stan sygnałów jednej firmy na dany dzień.';
COMMENT ON COLUMN ORG08_SignalSnapshot.SignalSnapshotKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_SignalSnapshot.EmployerKey IS 'Firma';
COMMENT ON COLUMN ORG08_SignalSnapshot.SnapshotDate IS 'Na jaki dzień';

COMMENT ON TABLE ORG08_SignalValue IS 'Wartość jednego sygnału w jednym stanie.';
COMMENT ON COLUMN ORG08_SignalValue.SignalValueKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_SignalValue.SignalSnapshotKey IS 'Stan na dany dzień';
COMMENT ON COLUMN ORG08_SignalValue.SignalTypeKey IS 'Rodzaj sygnału';
COMMENT ON COLUMN ORG08_SignalValue.SignalNumericValue IS 'Wartość';
COMMENT ON COLUMN ORG08_SignalValue.BasedOnCount IS 'Na ilu danych opiera się wartość';
COMMENT ON COLUMN ORG08_SignalValue.PointsValue IS 'Punkty od 0 do 100 – wartość przeliczona wzorem z SignalType';

COMMENT ON TABLE ORG08_SignalType IS 'Rodzaj sygnału z jednostką i kierunkiem.';
COMMENT ON COLUMN ORG08_SignalType.SignalTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_SignalType.SignalTypeName IS 'Nazwa sygnału';
COMMENT ON COLUMN ORG08_SignalType.SignalGroupKey IS 'Grupa';
COMMENT ON COLUMN ORG08_SignalType.MeasureUnitKey IS 'Jednostka';
COMMENT ON COLUMN ORG08_SignalType.HigherIsBetter IS '1 = im więcej, tym lepiej dla firmy';
COMMENT ON COLUMN ORG08_SignalType.SignalDescription IS 'Jak liczymy wartość';
COMMENT ON COLUMN ORG08_SignalType.PointsFormula IS 'Jak zamieniamy wartość na punkty od 0 do 100';

COMMENT ON TABLE ORG08_MeasureUnit IS 'Jednostka sygnału – wybierana z listy, a nie wpisywana.';
COMMENT ON COLUMN ORG08_MeasureUnit.MeasureUnitKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_MeasureUnit.MeasureUnitName IS 'Nazwa jednostki';
COMMENT ON COLUMN ORG08_MeasureUnit.MeasureUnitSymbol IS 'Skrót pokazywany przy wartości, np. %';

COMMENT ON TABLE ORG08_ScoringMethodType IS 'Rodzaj metody liczenia wyniku.';
COMMENT ON COLUMN ORG08_ScoringMethodType.ScoringMethodTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_ScoringMethodType.ScoringMethodTypeName IS 'Nazwa rodzaju metody';

COMMENT ON TABLE ORG08_ScoringMethod IS 'Metoda liczenia wyniku w konkretnej wersji; używana teraz jest jedna.';
COMMENT ON COLUMN ORG08_ScoringMethod.ScoringMethodKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_ScoringMethod.ScoringMethodTypeKey IS 'Rodzaj metody';
COMMENT ON COLUMN ORG08_ScoringMethod.MethodVersion IS 'Wersja';
COMMENT ON COLUMN ORG08_ScoringMethod.ValidFrom IS 'Od kiedy używana';
COMMENT ON COLUMN ORG08_ScoringMethod.ValidTo IS 'Do kiedy (puste = obecna)';
COMMENT ON COLUMN ORG08_ScoringMethod.IsCurrent IS '1 = metoda używana teraz';

COMMENT ON TABLE ORG08_ScoringWeight IS 'Waga sygnału w danej metodzie – tabela łącząca z wartością.';
COMMENT ON COLUMN ORG08_ScoringWeight.ScoringWeightKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_ScoringWeight.ScoringMethodKey IS 'Metoda';
COMMENT ON COLUMN ORG08_ScoringWeight.SignalTypeKey IS 'Sygnał';
COMMENT ON COLUMN ORG08_ScoringWeight.WeightValue IS 'Waga';

COMMENT ON TABLE ORG08_TrustScore IS 'Wynik roboczy – każde przeliczenie to nowy wiersz.';
COMMENT ON COLUMN ORG08_TrustScore.TrustScoreKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_TrustScore.SignalSnapshotKey IS 'Na jakich danych liczono';
COMMENT ON COLUMN ORG08_TrustScore.ScoringMethodKey IS 'Jaką metodą';
COMMENT ON COLUMN ORG08_TrustScore.ScoreValue IS 'Wynik od 0 do 100 – suma: punkty sygnału × waga';
COMMENT ON COLUMN ORG08_TrustScore.ScoreConfidence IS 'Pewność od 0 do 1 – z liczby aplikacji, ogłoszeń i sygnałów';
COMMENT ON COLUMN ORG08_TrustScore.ApplicationCountUsed IS 'Z ilu aplikacji użytkowników liczono';
COMMENT ON COLUMN ORG08_TrustScore.PostingCountUsed IS 'Z ilu ogłoszeń liczono';
COMMENT ON COLUMN ORG08_TrustScore.SignalCountUsed IS 'Ile sygnałów miało wartość';
COMMENT ON COLUMN ORG08_TrustScore.CalculatedAt IS 'Kiedy policzono';

COMMENT ON TABLE ORG08_ScoreReason IS 'Powód wyniku pokazywany kandydatowi i firmie.';
COMMENT ON COLUMN ORG08_ScoreReason.ScoreReasonKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_ScoreReason.TrustScoreKey IS 'Wynik';
COMMENT ON COLUMN ORG08_ScoreReason.SignalTypeKey IS 'Którego sygnału dotyczy';
COMMENT ON COLUMN ORG08_ScoreReason.ReasonRank IS 'Kolejność ważności';
COMMENT ON COLUMN ORG08_ScoreReason.ReasonText IS 'Tekst, np. „to samo ogłoszenie 7 razy w 9 miesięcy”';

COMMENT ON TABLE ORG08_PublishedScore IS 'Wynik pokazany publicznie – osobno od wyniku roboczego; dla firmy aktualna jest jedna publikacja.';
COMMENT ON COLUMN ORG08_PublishedScore.PublishedScoreKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_PublishedScore.EmployerKey IS 'Której firmy dotyczy';
COMMENT ON COLUMN ORG08_PublishedScore.TrustScoreKey IS 'Który wynik pokazujemy';
COMMENT ON COLUMN ORG08_PublishedScore.PublicationStatusKey IS 'Stan publikacji';
COMMENT ON COLUMN ORG08_PublishedScore.PublishedFrom IS 'Od kiedy';
COMMENT ON COLUMN ORG08_PublishedScore.PublishedTo IS 'Do kiedy (puste = widoczny teraz)';
COMMENT ON COLUMN ORG08_PublishedScore.IsCurrent IS '1 = publikacja aktualna';

COMMENT ON TABLE ORG08_PublicationStatus IS 'Stan publikacji wyniku.';
COMMENT ON COLUMN ORG08_PublicationStatus.PublicationStatusKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_PublicationStatus.PublicationStatusName IS 'Nazwa stanu publikacji';

COMMENT ON TABLE ORG08_EmployerScoreCard IS 'Karta firmy – jeden wiersz na firmę ze wszystkim, co nakładka pokazuje użytkownikowi. Tabela zbiorcza: program przelicza ją co noc z tabel szczegółowych.';
COMMENT ON COLUMN ORG08_EmployerScoreCard.EmployerScoreCardKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_EmployerScoreCard.EmployerKey IS 'Firma';
COMMENT ON COLUMN ORG08_EmployerScoreCard.DisplayName IS 'Nazwa pokazywana w nakładce (z rejestru)';
COMMENT ON COLUMN ORG08_EmployerScoreCard.NIP IS 'NIP firmy (z EmployerIdentifier)';
COMMENT ON COLUMN ORG08_EmployerScoreCard.RegistryStatusKey IS 'Status firmy w rejestrze, np. w likwidacji';
COMMENT ON COLUMN ORG08_EmployerScoreCard.PublishedScoreKey IS 'Aktualna publikacja wyniku (puste = jeszcze nie liczono)';
COMMENT ON COLUMN ORG08_EmployerScoreCard.TrustScoreValue IS 'Trust Score pokazywany użytkownikom (puste = za mało danych)';
COMMENT ON COLUMN ORG08_EmployerScoreCard.ScoreConfidence IS 'Pewność wyniku od 0 do 1';
COMMENT ON COLUMN ORG08_EmployerScoreCard.BadgeLevelKey IS 'Odznaka pokazywana przy ofertach firmy';
COMMENT ON COLUMN ORG08_EmployerScoreCard.PlatformCount IS 'Na ilu platformach firma ma konta';
COMMENT ON COLUMN ORG08_EmployerScoreCard.ActivePostingCount IS 'Aktywne ogłoszenia teraz';
COMMENT ON COLUMN ORG08_EmployerScoreCard.PostingCount12M IS 'Ogłoszenia z ostatnich 12 miesięcy';
COMMENT ON COLUMN ORG08_EmployerScoreCard.RepostPercent IS 'Odsetek ogłoszeń będących powtórkami';
COMMENT ON COLUMN ORG08_EmployerScoreCard.SalaryRangePercent IS 'Odsetek ogłoszeń z widełkami';
COMMENT ON COLUMN ORG08_EmployerScoreCard.TrackedApplicationCount IS 'Aplikacje użytkowników nakładki do tej firmy';
COMMENT ON COLUMN ORG08_EmployerScoreCard.ResponseCount IS 'Ile z nich dostało odpowiedź firmy';
COMMENT ON COLUMN ORG08_EmployerScoreCard.ResponseRatePercent IS 'Odsetek aplikacji z odpowiedzią (puste = brak aplikacji)';
COMMENT ON COLUMN ORG08_EmployerScoreCard.MedianDaysToResponse IS 'Mediana dni od aplikacji do odpowiedzi';
COMMENT ON COLUMN ORG08_EmployerScoreCard.SilenceCount IS 'Zgłoszenia „brak odpowiedzi (cisza)”';
COMMENT ON COLUMN ORG08_EmployerScoreCard.RejectionCount IS 'Zgłoszenia odmowy (automatycznej i po rozmowie)';
COMMENT ON COLUMN ORG08_EmployerScoreCard.HireCount IS 'Zgłoszenia „zatrudnienie”';
COMMENT ON COLUMN ORG08_EmployerScoreCard.LastReportAt IS 'Ostatnie przyjęte zgłoszenie';
COMMENT ON COLUMN ORG08_EmployerScoreCard.CardUpdatedAt IS 'Kiedy przeliczono kartę';

COMMENT ON TABLE ORG08_PostingCard IS 'Karta ogłoszenia – jeden wiersz na ogłoszenie z tym, co nakładka pokazuje przy ofercie. Tabela zbiorcza: program przelicza ją co noc.';
COMMENT ON COLUMN ORG08_PostingCard.PostingCardKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_PostingCard.JobPostingKey IS 'Ogłoszenie';
COMMENT ON COLUMN ORG08_PostingCard.EmployerKey IS 'Firma, do której należy ogłoszenie (przez konto)';
COMMENT ON COLUMN ORG08_PostingCard.SourcePlatformKey IS 'Platforma, na której jest ogłoszenie';
COMMENT ON COLUMN ORG08_PostingCard.PostingFamilyKey IS 'Rodzina ogłoszeń – to samo stanowisko';
COMMENT ON COLUMN ORG08_PostingCard.PublicationCount IS 'Ile razy publikowano to stanowisko';
COMMENT ON COLUMN ORG08_PostingCard.FirstPublishedDate IS 'Pierwsza publikacja stanowiska';
COMMENT ON COLUMN ORG08_PostingCard.DaysVisible IS 'Ile dni łącznie stanowisko było widoczne';
COMMENT ON COLUMN ORG08_PostingCard.HasSalaryRange IS '1 = ogłoszenie podaje widełki';
COMMENT ON COLUMN ORG08_PostingCard.TrackedApplicationCount IS 'Aplikacje użytkowników nakładki na to ogłoszenie';
COMMENT ON COLUMN ORG08_PostingCard.ResponseCount IS 'Ile z nich dostało odpowiedź firmy';
COMMENT ON COLUMN ORG08_PostingCard.SilenceCount IS 'Ile zgłosiło brak odpowiedzi';
COMMENT ON COLUMN ORG08_PostingCard.BadgeLevelKey IS 'Odznaka pokazywana przy ogłoszeniu';
COMMENT ON COLUMN ORG08_PostingCard.CardUpdatedAt IS 'Kiedy przeliczono kartę';

COMMENT ON TABLE ORG08_BadgeLevel IS 'Poziom odznaki zaufania – przedział wyniku, który mu odpowiada.';
COMMENT ON COLUMN ORG08_BadgeLevel.BadgeLevelKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_BadgeLevel.BadgeLevelName IS 'Nazwa poziomu';
COMMENT ON COLUMN ORG08_BadgeLevel.MinScore IS 'Najniższy wynik dla tego poziomu';
COMMENT ON COLUMN ORG08_BadgeLevel.MaxScore IS 'Najwyższy wynik dla tego poziomu';

COMMENT ON TABLE ORG08_BadgeViewDaily IS 'Ile razy jednego dnia pokazano odznakę przy jednej ofercie – bez danych osób.';
COMMENT ON COLUMN ORG08_BadgeViewDaily.BadgeViewDailyKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_BadgeViewDaily.JobPostingKey IS 'Oferta, przy której była odznaka';
COMMENT ON COLUMN ORG08_BadgeViewDaily.BadgeLevelKey IS 'Jaki poziom odznaki pokazano';
COMMENT ON COLUMN ORG08_BadgeViewDaily.ViewDate IS 'Dzień';
COMMENT ON COLUMN ORG08_BadgeViewDaily.ViewCount IS 'Ile razy pokazano odznakę';
COMMENT ON COLUMN ORG08_BadgeViewDaily.DetailsClickCount IS 'Ile razy ktoś kliknął, żeby zobaczyć powody';

COMMENT ON TABLE ORG08_PublicReportType IS 'Rodzaj raportu publicznego.';
COMMENT ON COLUMN ORG08_PublicReportType.PublicReportTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_PublicReportType.PublicReportTypeName IS 'Nazwa rodzaju raportu';

COMMENT ON TABLE ORG08_PublicReport IS 'Raport publiczny: rodzaj, okres i – gdy trzeba – branża albo województwo.';
COMMENT ON COLUMN ORG08_PublicReport.PublicReportKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_PublicReport.PublicReportTypeKey IS 'Rodzaj raportu';
COMMENT ON COLUMN ORG08_PublicReport.ReportTitle IS 'Tytuł';
COMMENT ON COLUMN ORG08_PublicReport.PeriodFrom IS 'Początek okresu';
COMMENT ON COLUMN ORG08_PublicReport.PeriodTo IS 'Koniec okresu';
COMMENT ON COLUMN ORG08_PublicReport.PKDCodeKey IS 'Branża – w raporcie branżowym';
COMMENT ON COLUMN ORG08_PublicReport.RegionKey IS 'Województwo – w raporcie regionalnym';

COMMENT ON TABLE ORG08_PublicReportVersion IS 'Wersja raportu – poprawka po publikacji to nowa wersja, aktualna jest jedna.';
COMMENT ON COLUMN ORG08_PublicReportVersion.PublicReportVersionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_PublicReportVersion.PublicReportKey IS 'Raport';
COMMENT ON COLUMN ORG08_PublicReportVersion.VersionNumber IS 'Numer wersji (1, 2…)';
COMMENT ON COLUMN ORG08_PublicReportVersion.PublishedAt IS 'Kiedy opublikowano';
COMMENT ON COLUMN ORG08_PublicReportVersion.DocumentURL IS 'Adres pliku z raportem';
COMMENT ON COLUMN ORG08_PublicReportVersion.AppUserKey IS 'Kto zatwierdził publikację';
COMMENT ON COLUMN ORG08_PublicReportVersion.IsCurrent IS '1 = wersja aktualna';

COMMENT ON TABLE ORG08_ReportFigure IS 'Liczba zbiorcza w raporcie – jeden sygnał w jednej wersji raportu.';
COMMENT ON COLUMN ORG08_ReportFigure.ReportFigureKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG08_ReportFigure.PublicReportVersionKey IS 'Wersja raportu';
COMMENT ON COLUMN ORG08_ReportFigure.SignalTypeKey IS 'Jaki sygnał, np. odsetek powtórek';
COMMENT ON COLUMN ORG08_ReportFigure.FigureValue IS 'Wartość zbiorcza, np. średnia dla branży';
COMMENT ON COLUMN ORG08_ReportFigure.EmployerCount IS 'Z ilu firm policzono';

ALTER TABLE ORG08_SignalGroup ADD CONSTRAINT ORG08_SignalGroup_PK PRIMARY KEY (SignalGroupKey);
ALTER TABLE ORG08_SignalGroup ADD CONSTRAINT ORG08_SignalGroup_SignalGroupName_UN UNIQUE (SignalGroupName);
ALTER TABLE ORG08_SignalSnapshot ADD CONSTRAINT ORG08_SignalSnapshot_PK PRIMARY KEY (SignalSnapshotKey);
ALTER TABLE ORG08_SignalSnapshot ADD CONSTRAINT ORG08_SignalSnapshot_UN UNIQUE (EmployerKey, SnapshotDate);
ALTER TABLE ORG08_SignalValue ADD CONSTRAINT ORG08_SignalValue_PK PRIMARY KEY (SignalValueKey);
ALTER TABLE ORG08_SignalValue ADD CONSTRAINT ORG08_SignalValue_UN UNIQUE (SignalSnapshotKey, SignalTypeKey);
ALTER TABLE ORG08_SignalValue ADD CONSTRAINT ORG08_SignalValue_CK1 CHECK (PointsValue BETWEEN 0 AND 100);
ALTER TABLE ORG08_SignalType ADD CONSTRAINT ORG08_SignalType_PK PRIMARY KEY (SignalTypeKey);
ALTER TABLE ORG08_SignalType ADD CONSTRAINT ORG08_SignalType_SignalTypeName_UN UNIQUE (SignalTypeName);
ALTER TABLE ORG08_SignalType ADD CONSTRAINT ORG08_SignalType_HigherIsBetter_CK CHECK (HigherIsBetter IN (0, 1));
ALTER TABLE ORG08_MeasureUnit ADD CONSTRAINT ORG08_MeasureUnit_PK PRIMARY KEY (MeasureUnitKey);
ALTER TABLE ORG08_MeasureUnit ADD CONSTRAINT ORG08_MeasureUnit_MeasureUnitName_UN UNIQUE (MeasureUnitName);
ALTER TABLE ORG08_ScoringMethodType ADD CONSTRAINT ORG08_ScoringMethodType_PK PRIMARY KEY (ScoringMethodTypeKey);
ALTER TABLE ORG08_ScoringMethodType ADD CONSTRAINT ORG08_ScoringMethodType_ScoringMethodTypeName_UN UNIQUE (ScoringMethodTypeName);
ALTER TABLE ORG08_ScoringMethod ADD CONSTRAINT ORG08_ScoringMethod_PK PRIMARY KEY (ScoringMethodKey);
ALTER TABLE ORG08_ScoringMethod ADD CONSTRAINT ORG08_ScoringMethod_UN UNIQUE (ScoringMethodTypeKey, MethodVersion);
ALTER TABLE ORG08_ScoringMethod ADD CONSTRAINT ORG08_ScoringMethod_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG08_ScoringMethod ADD CONSTRAINT ORG08_ScoringMethod_CK1 CHECK (ValidTo IS NULL OR ValidTo >= ValidFrom);
ALTER TABLE ORG08_ScoringMethod ADD CONSTRAINT ORG08_ScoringMethod_CK2 CHECK (IsCurrent = 1 OR ValidTo IS NOT NULL);
ALTER TABLE ORG08_ScoringWeight ADD CONSTRAINT ORG08_ScoringWeight_PK PRIMARY KEY (ScoringWeightKey);
ALTER TABLE ORG08_ScoringWeight ADD CONSTRAINT ORG08_ScoringWeight_UN UNIQUE (ScoringMethodKey, SignalTypeKey);
ALTER TABLE ORG08_TrustScore ADD CONSTRAINT ORG08_TrustScore_PK PRIMARY KEY (TrustScoreKey);
ALTER TABLE ORG08_TrustScore ADD CONSTRAINT ORG08_TrustScore_CK1 CHECK (ScoreValue BETWEEN 0 AND 100);
ALTER TABLE ORG08_TrustScore ADD CONSTRAINT ORG08_TrustScore_CK2 CHECK (ScoreConfidence BETWEEN 0 AND 1);
ALTER TABLE ORG08_TrustScore ADD CONSTRAINT ORG08_TrustScore_CK3 CHECK (ApplicationCountUsed >= 0 AND PostingCountUsed >= 0);
ALTER TABLE ORG08_TrustScore ADD CONSTRAINT ORG08_TrustScore_CK4 CHECK (SignalCountUsed BETWEEN 0 AND 99);
ALTER TABLE ORG08_ScoreReason ADD CONSTRAINT ORG08_ScoreReason_PK PRIMARY KEY (ScoreReasonKey);
ALTER TABLE ORG08_ScoreReason ADD CONSTRAINT ORG08_ScoreReason_UN UNIQUE (TrustScoreKey, ReasonRank);
ALTER TABLE ORG08_PublishedScore ADD CONSTRAINT ORG08_PublishedScore_PK PRIMARY KEY (PublishedScoreKey);
ALTER TABLE ORG08_PublishedScore ADD CONSTRAINT ORG08_PublishedScore_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG08_PublishedScore ADD CONSTRAINT ORG08_PublishedScore_CK1 CHECK (PublishedTo IS NULL OR PublishedTo >= PublishedFrom);
ALTER TABLE ORG08_PublishedScore ADD CONSTRAINT ORG08_PublishedScore_CK2 CHECK (IsCurrent = 1 OR PublishedTo IS NOT NULL);
ALTER TABLE ORG08_PublicationStatus ADD CONSTRAINT ORG08_PublicationStatus_PK PRIMARY KEY (PublicationStatusKey);
ALTER TABLE ORG08_PublicationStatus ADD CONSTRAINT ORG08_PublicationStatus_PublicationStatusName_UN UNIQUE (PublicationStatusName);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_PK PRIMARY KEY (EmployerScoreCardKey);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_EmployerKey_UN UNIQUE (EmployerKey);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_CK1 CHECK (TrustScoreValue BETWEEN 0 AND 100);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_CK2 CHECK (ScoreConfidence BETWEEN 0 AND 1);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_CK3 CHECK (RepostPercent BETWEEN 0 AND 100 AND SalaryRangePercent BETWEEN 0 AND 100);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_CK4 CHECK (ResponseRatePercent BETWEEN 0 AND 100);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_CK5 CHECK (ResponseCount <= TrackedApplicationCount);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_CK6 CHECK (PlatformCount >= 0 AND ActivePostingCount >= 0 AND PostingCount12M >= 0);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_CK7 CHECK (SilenceCount >= 0 AND RejectionCount >= 0 AND HireCount >= 0);
ALTER TABLE ORG08_PostingCard ADD CONSTRAINT ORG08_PostingCard_PK PRIMARY KEY (PostingCardKey);
ALTER TABLE ORG08_PostingCard ADD CONSTRAINT ORG08_PostingCard_JobPostingKey_UN UNIQUE (JobPostingKey);
ALTER TABLE ORG08_PostingCard ADD CONSTRAINT ORG08_PostingCard_HasSalaryRange_CK CHECK (HasSalaryRange IN (0, 1));
ALTER TABLE ORG08_PostingCard ADD CONSTRAINT ORG08_PostingCard_CK1 CHECK (PublicationCount >= 1);
ALTER TABLE ORG08_PostingCard ADD CONSTRAINT ORG08_PostingCard_CK2 CHECK (DaysVisible >= 0);
ALTER TABLE ORG08_PostingCard ADD CONSTRAINT ORG08_PostingCard_CK3 CHECK (ResponseCount <= TrackedApplicationCount);
ALTER TABLE ORG08_PostingCard ADD CONSTRAINT ORG08_PostingCard_CK4 CHECK (SilenceCount <= TrackedApplicationCount);
ALTER TABLE ORG08_BadgeLevel ADD CONSTRAINT ORG08_BadgeLevel_PK PRIMARY KEY (BadgeLevelKey);
ALTER TABLE ORG08_BadgeLevel ADD CONSTRAINT ORG08_BadgeLevel_BadgeLevelName_UN UNIQUE (BadgeLevelName);
ALTER TABLE ORG08_BadgeLevel ADD CONSTRAINT ORG08_BadgeLevel_CK1 CHECK (MinScore <= MaxScore);
ALTER TABLE ORG08_BadgeLevel ADD CONSTRAINT ORG08_BadgeLevel_CK2 CHECK ((MinScore IS NULL AND MaxScore IS NULL) OR (MinScore IS NOT NULL AND MaxScore IS NOT NULL));
ALTER TABLE ORG08_BadgeViewDaily ADD CONSTRAINT ORG08_BadgeViewDaily_PK PRIMARY KEY (BadgeViewDailyKey);
ALTER TABLE ORG08_BadgeViewDaily ADD CONSTRAINT ORG08_BadgeViewDaily_UN UNIQUE (JobPostingKey, ViewDate, BadgeLevelKey);
ALTER TABLE ORG08_BadgeViewDaily ADD CONSTRAINT ORG08_BadgeViewDaily_CK1 CHECK (ViewCount >= 0 AND DetailsClickCount >= 0);
ALTER TABLE ORG08_BadgeViewDaily ADD CONSTRAINT ORG08_BadgeViewDaily_CK2 CHECK (DetailsClickCount <= ViewCount);
ALTER TABLE ORG08_PublicReportType ADD CONSTRAINT ORG08_PublicReportType_PK PRIMARY KEY (PublicReportTypeKey);
ALTER TABLE ORG08_PublicReportType ADD CONSTRAINT ORG08_PublicReportType_PublicReportTypeName_UN UNIQUE (PublicReportTypeName);
ALTER TABLE ORG08_PublicReport ADD CONSTRAINT ORG08_PublicReport_PK PRIMARY KEY (PublicReportKey);
ALTER TABLE ORG08_PublicReport ADD CONSTRAINT ORG08_PublicReport_CK1 CHECK (PeriodTo >= PeriodFrom);
ALTER TABLE ORG08_PublicReportVersion ADD CONSTRAINT ORG08_PublicReportVersion_PK PRIMARY KEY (PublicReportVersionKey);
ALTER TABLE ORG08_PublicReportVersion ADD CONSTRAINT ORG08_PublicReportVersion_UN UNIQUE (PublicReportKey, VersionNumber);
ALTER TABLE ORG08_PublicReportVersion ADD CONSTRAINT ORG08_PublicReportVersion_IsCurrent_CK CHECK (IsCurrent IN (0, 1));
ALTER TABLE ORG08_PublicReportVersion ADD CONSTRAINT ORG08_PublicReportVersion_CK1 CHECK (VersionNumber >= 1);
ALTER TABLE ORG08_ReportFigure ADD CONSTRAINT ORG08_ReportFigure_PK PRIMARY KEY (ReportFigureKey);
ALTER TABLE ORG08_ReportFigure ADD CONSTRAINT ORG08_ReportFigure_UN UNIQUE (PublicReportVersionKey, SignalTypeKey);
ALTER TABLE ORG08_ReportFigure ADD CONSTRAINT ORG08_ReportFigure_CK1 CHECK (EmployerCount >= 5);

ALTER TABLE ORG08_SignalValue ADD CONSTRAINT ORG08_SignalValue_SignalSnapshot_FK FOREIGN KEY (SignalSnapshotKey) REFERENCES ORG08_SignalSnapshot (SignalSnapshotKey);
ALTER TABLE ORG08_SignalValue ADD CONSTRAINT ORG08_SignalValue_SignalType_FK FOREIGN KEY (SignalTypeKey) REFERENCES ORG08_SignalType (SignalTypeKey);
ALTER TABLE ORG08_SignalType ADD CONSTRAINT ORG08_SignalType_SignalGroup_FK FOREIGN KEY (SignalGroupKey) REFERENCES ORG08_SignalGroup (SignalGroupKey);
ALTER TABLE ORG08_SignalType ADD CONSTRAINT ORG08_SignalType_MeasureUnit_FK FOREIGN KEY (MeasureUnitKey) REFERENCES ORG08_MeasureUnit (MeasureUnitKey);
ALTER TABLE ORG08_ScoringMethod ADD CONSTRAINT ORG08_ScoringMethod_ScoringMethodType_FK FOREIGN KEY (ScoringMethodTypeKey) REFERENCES ORG08_ScoringMethodType (ScoringMethodTypeKey);
ALTER TABLE ORG08_ScoringWeight ADD CONSTRAINT ORG08_ScoringWeight_ScoringMethod_FK FOREIGN KEY (ScoringMethodKey) REFERENCES ORG08_ScoringMethod (ScoringMethodKey);
ALTER TABLE ORG08_ScoringWeight ADD CONSTRAINT ORG08_ScoringWeight_SignalType_FK FOREIGN KEY (SignalTypeKey) REFERENCES ORG08_SignalType (SignalTypeKey);
ALTER TABLE ORG08_TrustScore ADD CONSTRAINT ORG08_TrustScore_SignalSnapshot_FK FOREIGN KEY (SignalSnapshotKey) REFERENCES ORG08_SignalSnapshot (SignalSnapshotKey);
ALTER TABLE ORG08_TrustScore ADD CONSTRAINT ORG08_TrustScore_ScoringMethod_FK FOREIGN KEY (ScoringMethodKey) REFERENCES ORG08_ScoringMethod (ScoringMethodKey);
ALTER TABLE ORG08_ScoreReason ADD CONSTRAINT ORG08_ScoreReason_TrustScore_FK FOREIGN KEY (TrustScoreKey) REFERENCES ORG08_TrustScore (TrustScoreKey);
ALTER TABLE ORG08_ScoreReason ADD CONSTRAINT ORG08_ScoreReason_SignalType_FK FOREIGN KEY (SignalTypeKey) REFERENCES ORG08_SignalType (SignalTypeKey);
ALTER TABLE ORG08_PublishedScore ADD CONSTRAINT ORG08_PublishedScore_TrustScore_FK FOREIGN KEY (TrustScoreKey) REFERENCES ORG08_TrustScore (TrustScoreKey);
ALTER TABLE ORG08_PublishedScore ADD CONSTRAINT ORG08_PublishedScore_PublicationStatus_FK FOREIGN KEY (PublicationStatusKey) REFERENCES ORG08_PublicationStatus (PublicationStatusKey);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_PublishedScore_FK FOREIGN KEY (PublishedScoreKey) REFERENCES ORG08_PublishedScore (PublishedScoreKey);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_BadgeLevel_FK FOREIGN KEY (BadgeLevelKey) REFERENCES ORG08_BadgeLevel (BadgeLevelKey);
ALTER TABLE ORG08_PostingCard ADD CONSTRAINT ORG08_PostingCard_BadgeLevel_FK FOREIGN KEY (BadgeLevelKey) REFERENCES ORG08_BadgeLevel (BadgeLevelKey);
ALTER TABLE ORG08_BadgeViewDaily ADD CONSTRAINT ORG08_BadgeViewDaily_BadgeLevel_FK FOREIGN KEY (BadgeLevelKey) REFERENCES ORG08_BadgeLevel (BadgeLevelKey);
ALTER TABLE ORG08_PublicReport ADD CONSTRAINT ORG08_PublicReport_PublicReportType_FK FOREIGN KEY (PublicReportTypeKey) REFERENCES ORG08_PublicReportType (PublicReportTypeKey);
ALTER TABLE ORG08_PublicReportVersion ADD CONSTRAINT ORG08_PublicReportVersion_PublicReport_FK FOREIGN KEY (PublicReportKey) REFERENCES ORG08_PublicReport (PublicReportKey);
ALTER TABLE ORG08_ReportFigure ADD CONSTRAINT ORG08_ReportFigure_PublicReportVersion_FK FOREIGN KEY (PublicReportVersionKey) REFERENCES ORG08_PublicReportVersion (PublicReportVersionKey);
ALTER TABLE ORG08_ReportFigure ADD CONSTRAINT ORG08_ReportFigure_SignalType_FK FOREIGN KEY (SignalTypeKey) REFERENCES ORG08_SignalType (SignalTypeKey);

-- Organizm 9: Role, moderacja i RODO
-- Role kont i przedstawiciele firm, odwołania firm z decyzjami moderatorów oraz wnioski RODO użytkowników.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Wersja do Oracle SQL Developer Data Modeler (File → Import → DDL File): bez przykładowych wierszy
-- i bez indeksów warunkowych (nie są potrzebne do diagramu).
-- Klucze obce do innych organizmów są w pliku 99_polaczenia_miedzy_organizmami.sql.

CREATE TABLE ORG09_Role (
    RoleKey          NUMBER(2)      NOT NULL,
    RoleName         VARCHAR2(40)   NOT NULL,
    RoleDescription  VARCHAR2(200)  NOT NULL
);

CREATE TABLE ORG09_UserRole (
    UserRoleKey  NUMBER(8)  NOT NULL,
    AppUserKey   NUMBER(8)  NOT NULL,
    RoleKey      NUMBER(2)  NOT NULL,
    ValidFrom    DATE       NOT NULL,
    ValidTo      DATE,
    IsCurrent    NUMBER(1)  NOT NULL
);

CREATE TABLE ORG09_EmployerRepresentative (
    EmployerRepresentativeKey  NUMBER(7)  NOT NULL,
    AppUserKey                 NUMBER(8)  NOT NULL,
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
    AppUserKey         NUMBER(8)  NOT NULL,
    AssignedAt         TIMESTAMP  NOT NULL,
    UnassignedAt       TIMESTAMP,
    IsCurrent          NUMBER(1)  NOT NULL
);

CREATE TABLE ORG09_ModeratorDecision (
    ModeratorDecisionKey  NUMBER(7)       NOT NULL,
    ModerationCaseKey     NUMBER(7)       NOT NULL,
    DecisionTypeKey       NUMBER(2)       NOT NULL,
    AppUserKey            NUMBER(8)       NOT NULL,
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
    AppUserKey             NUMBER(8)  NOT NULL,
    ReceivedAt             TIMESTAMP  NOT NULL,
    DueDate                DATE       NOT NULL,
    ExtendedDueDate        DATE
);

CREATE TABLE ORG09_PrivacyRequestStatusChange (
    PrivacyRequestStatusChangeKey  NUMBER(7)  NOT NULL,
    PrivacyRequestKey              NUMBER(7)  NOT NULL,
    PrivacyRequestStatusKey        NUMBER(2)  NOT NULL,
    AppUserKey                     NUMBER(8),
    ChangedAt                      TIMESTAMP  NOT NULL,
    IsCurrent                      NUMBER(1)  NOT NULL
);

CREATE TABLE ORG09_PrivacyRequestStatus (
    PrivacyRequestStatusKey   NUMBER(2)     NOT NULL,
    PrivacyRequestStatusName  VARCHAR2(30)  NOT NULL
);

CREATE TABLE ORG09_DataCategory (
    DataCategoryKey   NUMBER(2)     NOT NULL,
    DataCategoryName  VARCHAR2(60)  NOT NULL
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
COMMENT ON COLUMN ORG09_UserRole.AppUserKey IS 'Użytkownik';
COMMENT ON COLUMN ORG09_UserRole.RoleKey IS 'Rola';
COMMENT ON COLUMN ORG09_UserRole.ValidFrom IS 'Od kiedy';
COMMENT ON COLUMN ORG09_UserRole.ValidTo IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG09_UserRole.IsCurrent IS '1 = rola aktualna';

COMMENT ON TABLE ORG09_EmployerRepresentative IS 'Przedstawiciel firmy – przypisanie w czasie użytkownika do firmy.';
COMMENT ON COLUMN ORG09_EmployerRepresentative.EmployerRepresentativeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_EmployerRepresentative.AppUserKey IS 'Użytkownik';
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
COMMENT ON COLUMN ORG09_CaseAssignment.AppUserKey IS 'Moderator';
COMMENT ON COLUMN ORG09_CaseAssignment.AssignedAt IS 'Od kiedy prowadzi';
COMMENT ON COLUMN ORG09_CaseAssignment.UnassignedAt IS 'Do kiedy (puste = nadal)';
COMMENT ON COLUMN ORG09_CaseAssignment.IsCurrent IS '1 = prowadzi teraz';

COMMENT ON TABLE ORG09_ModeratorDecision IS 'Decyzja moderatora z uzasadnieniem. Po ponownym rozpatrzeniu nowa decyzja zastępuje starą.';
COMMENT ON COLUMN ORG09_ModeratorDecision.ModeratorDecisionKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_ModeratorDecision.ModerationCaseKey IS 'Sprawa';
COMMENT ON COLUMN ORG09_ModeratorDecision.DecisionTypeKey IS 'Rodzaj decyzji';
COMMENT ON COLUMN ORG09_ModeratorDecision.AppUserKey IS 'Moderator, który zdecydował';
COMMENT ON COLUMN ORG09_ModeratorDecision.Justification IS 'Uzasadnienie – widzi je też firma';
COMMENT ON COLUMN ORG09_ModeratorDecision.DecidedAt IS 'Kiedy zdecydowano';
COMMENT ON COLUMN ORG09_ModeratorDecision.IsCurrent IS '1 = decyzja obowiązująca';

COMMENT ON TABLE ORG09_DecisionType IS 'Rodzaj decyzji moderatora – ten sam dla każdej sprawy.';
COMMENT ON COLUMN ORG09_DecisionType.DecisionTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_DecisionType.DecisionTypeName IS 'Nazwa rodzaju decyzji';

COMMENT ON TABLE ORG09_PrivacyRequestType IS 'Rodzaj wniosku – jedno prawo z RODO.';
COMMENT ON COLUMN ORG09_PrivacyRequestType.PrivacyRequestTypeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_PrivacyRequestType.PrivacyRequestTypeName IS 'Nazwa rodzaju wniosku';

COMMENT ON TABLE ORG09_PrivacyRequest IS 'Wniosek RODO jednej osoby – złożony w nakładce albo e-mailem.';
COMMENT ON COLUMN ORG09_PrivacyRequest.PrivacyRequestKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_PrivacyRequest.PrivacyRequestTypeKey IS 'Rodzaj wniosku';
COMMENT ON COLUMN ORG09_PrivacyRequest.AppUserKey IS 'Kto składa wniosek';
COMMENT ON COLUMN ORG09_PrivacyRequest.ReceivedAt IS 'Kiedy wniosek wpłynął';
COMMENT ON COLUMN ORG09_PrivacyRequest.DueDate IS 'Termin odpowiedzi – miesiąc od wpływu';
COMMENT ON COLUMN ORG09_PrivacyRequest.ExtendedDueDate IS 'Termin przedłużony (najwyżej o dwa miesiące)';

COMMENT ON TABLE ORG09_PrivacyRequestStatusChange IS 'Stan wniosku – każda zmiana to nowy wiersz, aktualny jest jeden.';
COMMENT ON COLUMN ORG09_PrivacyRequestStatusChange.PrivacyRequestStatusChangeKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_PrivacyRequestStatusChange.PrivacyRequestKey IS 'Wniosek';
COMMENT ON COLUMN ORG09_PrivacyRequestStatusChange.PrivacyRequestStatusKey IS 'Stan';
COMMENT ON COLUMN ORG09_PrivacyRequestStatusChange.AppUserKey IS 'Kto zmienił stan (puste = program)';
COMMENT ON COLUMN ORG09_PrivacyRequestStatusChange.ChangedAt IS 'Kiedy';
COMMENT ON COLUMN ORG09_PrivacyRequestStatusChange.IsCurrent IS '1 = stan aktualny';

COMMENT ON TABLE ORG09_PrivacyRequestStatus IS 'Stan wniosku.';
COMMENT ON COLUMN ORG09_PrivacyRequestStatus.PrivacyRequestStatusKey IS 'Klucz główny – numer wiersza';
COMMENT ON COLUMN ORG09_PrivacyRequestStatus.PrivacyRequestStatusName IS 'Nazwa stanu';

COMMENT ON TABLE ORG09_DataCategory IS 'Kategoria danych o użytkowniku – na liście są tylko te, które naprawdę mamy.';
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

ALTER TABLE ORG09_UserRole ADD CONSTRAINT ORG09_UserRole_Role_FK FOREIGN KEY (RoleKey) REFERENCES ORG09_Role (RoleKey);
ALTER TABLE ORG09_Appeal ADD CONSTRAINT ORG09_Appeal_EmployerRepresentative_FK FOREIGN KEY (EmployerRepresentativeKey) REFERENCES ORG09_EmployerRepresentative (EmployerRepresentativeKey);
ALTER TABLE ORG09_Appeal ADD CONSTRAINT ORG09_Appeal_AppealReason_FK FOREIGN KEY (AppealReasonKey) REFERENCES ORG09_AppealReason (AppealReasonKey);
ALTER TABLE ORG09_AppealAttachment ADD CONSTRAINT ORG09_AppealAttachment_Appeal_FK FOREIGN KEY (AppealKey) REFERENCES ORG09_Appeal (AppealKey);
ALTER TABLE ORG09_ModerationCase ADD CONSTRAINT ORG09_ModerationCase_Appeal_FK FOREIGN KEY (AppealKey) REFERENCES ORG09_Appeal (AppealKey);
ALTER TABLE ORG09_CaseFile ADD CONSTRAINT ORG09_CaseFile_ModerationCase_FK FOREIGN KEY (ModerationCaseKey) REFERENCES ORG09_ModerationCase (ModerationCaseKey);
ALTER TABLE ORG09_CaseAssignment ADD CONSTRAINT ORG09_CaseAssignment_ModerationCase_FK FOREIGN KEY (ModerationCaseKey) REFERENCES ORG09_ModerationCase (ModerationCaseKey);
ALTER TABLE ORG09_ModeratorDecision ADD CONSTRAINT ORG09_ModeratorDecision_ModerationCase_FK FOREIGN KEY (ModerationCaseKey) REFERENCES ORG09_ModerationCase (ModerationCaseKey);
ALTER TABLE ORG09_ModeratorDecision ADD CONSTRAINT ORG09_ModeratorDecision_DecisionType_FK FOREIGN KEY (DecisionTypeKey) REFERENCES ORG09_DecisionType (DecisionTypeKey);
ALTER TABLE ORG09_PrivacyRequest ADD CONSTRAINT ORG09_PrivacyRequest_PrivacyRequestType_FK FOREIGN KEY (PrivacyRequestTypeKey) REFERENCES ORG09_PrivacyRequestType (PrivacyRequestTypeKey);
ALTER TABLE ORG09_PrivacyRequestStatusChange ADD CONSTRAINT ORG09_PrivacyRequestStatusChange_PrivacyRequest_FK FOREIGN KEY (PrivacyRequestKey) REFERENCES ORG09_PrivacyRequest (PrivacyRequestKey);
ALTER TABLE ORG09_PrivacyRequestStatusChange ADD CONSTRAINT ORG09_PrivacyRequestStatusChange_PrivacyRequestStatus_FK FOREIGN KEY (PrivacyRequestStatusKey) REFERENCES ORG09_PrivacyRequestStatus (PrivacyRequestStatusKey);
ALTER TABLE ORG09_PrivacyRequestScope ADD CONSTRAINT ORG09_PrivacyRequestScope_PrivacyRequest_FK FOREIGN KEY (PrivacyRequestKey) REFERENCES ORG09_PrivacyRequest (PrivacyRequestKey);
ALTER TABLE ORG09_PrivacyRequestScope ADD CONSTRAINT ORG09_PrivacyRequestScope_DataCategory_FK FOREIGN KEY (DataCategoryKey) REFERENCES ORG09_DataCategory (DataCategoryKey);
ALTER TABLE ORG09_PrivacyAction ADD CONSTRAINT ORG09_PrivacyAction_PrivacyRequestScope_FK FOREIGN KEY (PrivacyRequestScopeKey) REFERENCES ORG09_PrivacyRequestScope (PrivacyRequestScopeKey);
ALTER TABLE ORG09_PrivacyAction ADD CONSTRAINT ORG09_PrivacyAction_PrivacyActionType_FK FOREIGN KEY (PrivacyActionTypeKey) REFERENCES ORG09_PrivacyActionType (PrivacyActionTypeKey);

-- Organizm 10: Zaplecze: programy, AI i audyt
-- Programy z ustawieniami, harmonogramem i kolejką zleceń, zapytania do AI z kosztami i dziennik audytu.
-- Wygenerowane z narzedzia/organizmy.py (python narzedzia/build_web.py) – zmiany wprowadzaj tam.
-- Wersja do Oracle SQL Developer Data Modeler (File → Import → DDL File): bez przykładowych wierszy
-- i bez indeksów warunkowych (nie są potrzebne do diagramu).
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
    AppUserKey          NUMBER(8)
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
    AppUserKey          NUMBER(8),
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
COMMENT ON COLUMN ORG10_ParameterValue.AppUserKey IS 'Kto ustawił (puste = wartość startowa)';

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
COMMENT ON COLUMN ORG10_SystemAlert.AppUserKey IS 'Kto zamknął';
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
ALTER TABLE ORG10_SystemAlert ADD CONSTRAINT ORG10_SystemAlert_CK2 CHECK (ResolvedAt IS NULL OR AppUserKey IS NOT NULL);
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
ALTER TABLE ORG10_AuditEntry ADD CONSTRAINT ORG10_AuditEntry_SystemProgram_FK FOREIGN KEY (SystemProgramKey) REFERENCES ORG10_SystemProgram (SystemProgramKey);
ALTER TABLE ORG10_AuditEntry ADD CONSTRAINT ORG10_AuditEntry_AuditedObjectType_FK FOREIGN KEY (AuditedObjectTypeKey) REFERENCES ORG10_AuditedObjectType (AuditedObjectTypeKey);

-- Połączenia między organizmami: klucze obce do tabel z innych organizmów.
-- Uruchom po plikach 01–18. Wygenerowane z narzedzia/organizmy.py.

-- organizm 2: Odbiór danych i konto firmy
ALTER TABLE ORG02_DataDelivery ADD CONSTRAINT ORG02_DataDelivery_APIEndpoint_FK FOREIGN KEY (APIEndpointKey) REFERENCES ORG01_APIEndpoint (APIEndpointKey);
ALTER TABLE ORG02_DataDelivery ADD CONSTRAINT ORG02_DataDelivery_APIEnvironment_FK FOREIGN KEY (APIEnvironmentKey) REFERENCES ORG01_APIEnvironment (APIEnvironmentKey);
ALTER TABLE ORG02_EmployerAccount ADD CONSTRAINT ORG02_EmployerAccount_SourcePlatform_FK FOREIGN KEY (SourcePlatformKey) REFERENCES ORG01_SourcePlatform (SourcePlatformKey);
ALTER TABLE ORG02_EmployerAccount ADD CONSTRAINT ORG02_EmployerAccount_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);

-- organizm 3: Firma z rejestrów i powiązanie kont
ALTER TABLE ORG03_Employer ADD CONSTRAINT ORG03_Employer_Country_FK FOREIGN KEY (CountryKey) REFERENCES ORG01_Country (CountryKey);
ALTER TABLE ORG03_AccountEmployerLink ADD CONSTRAINT ORG03_AccountEmployerLink_EmployerAccount_FK FOREIGN KEY (EmployerAccountKey) REFERENCES ORG02_EmployerAccount (EmployerAccountKey);
ALTER TABLE ORG03_LinkChange ADD CONSTRAINT ORG03_LinkChange_AppUser_FK FOREIGN KEY (AppUserKey) REFERENCES ORG06_AppUser (AppUserKey);

-- organizm 4: Ogłoszenie i warunki pracy
ALTER TABLE ORG04_JobPosting ADD CONSTRAINT ORG04_JobPosting_EmployerAccount_FK FOREIGN KEY (EmployerAccountKey) REFERENCES ORG02_EmployerAccount (EmployerAccountKey);
ALTER TABLE ORG04_JobPosting ADD CONSTRAINT ORG04_JobPosting_RawRecord_FK FOREIGN KEY (RawRecordKey) REFERENCES ORG02_RawRecord (RawRecordKey);
ALTER TABLE ORG04_Location ADD CONSTRAINT ORG04_Location_Country_FK FOREIGN KEY (CountryKey) REFERENCES ORG01_Country (CountryKey);
ALTER TABLE ORG04_Region ADD CONSTRAINT ORG04_Region_Country_FK FOREIGN KEY (CountryKey) REFERENCES ORG01_Country (CountryKey);

-- organizm 5: Treść, wymagania, historia i powtórki ogłoszeń
ALTER TABLE ORG05_PostingResponsibility ADD CONSTRAINT ORG05_PostingResponsibility_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG05_PostingRequirement ADD CONSTRAINT ORG05_PostingRequirement_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG05_PostingEvent ADD CONSTRAINT ORG05_PostingEvent_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG05_PostingEvent ADD CONSTRAINT ORG05_PostingEvent_DataDelivery_FK FOREIGN KEY (DataDeliveryKey) REFERENCES ORG02_DataDelivery (DataDeliveryKey);
ALTER TABLE ORG05_PostingEvent ADD CONSTRAINT ORG05_PostingEvent_AppUser_FK FOREIGN KEY (AppUserKey) REFERENCES ORG06_AppUser (AppUserKey);
ALTER TABLE ORG05_PostingVersion ADD CONSTRAINT ORG05_PostingVersion_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG05_BoilerplatePattern ADD CONSTRAINT ORG05_BoilerplatePattern_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG05_SimilarityPair ADD CONSTRAINT ORG05_SimilarityPair_FirstJobPostingKey_FK FOREIGN KEY (FirstJobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG05_SimilarityPair ADD CONSTRAINT ORG05_SimilarityPair_SecondJobPostingKey_FK FOREIGN KEY (SecondJobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG05_FamilyMember ADD CONSTRAINT ORG05_FamilyMember_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG05_PostingFamily ADD CONSTRAINT ORG05_PostingFamily_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);

-- organizm 6: Użytkownik nakładki, aplikacje i odpowiedzi firm
ALTER TABLE ORG06_Application ADD CONSTRAINT ORG06_Application_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG06_Application ADD CONSTRAINT ORG06_Application_DataDelivery_FK FOREIGN KEY (DataDeliveryKey) REFERENCES ORG02_DataDelivery (DataDeliveryKey);

-- organizm 7: Weryfikacja zgłoszeń i nadużycia
ALTER TABLE ORG07_ReportCheck ADD CONSTRAINT ORG07_ReportCheck_RecruitmentReport_FK FOREIGN KEY (RecruitmentReportKey) REFERENCES ORG06_RecruitmentReport (RecruitmentReportKey);
ALTER TABLE ORG07_ReportVerdict ADD CONSTRAINT ORG07_ReportVerdict_RecruitmentReport_FK FOREIGN KEY (RecruitmentReportKey) REFERENCES ORG06_RecruitmentReport (RecruitmentReportKey);
ALTER TABLE ORG07_ReportVerdict ADD CONSTRAINT ORG07_ReportVerdict_AppUser_FK FOREIGN KEY (AppUserKey) REFERENCES ORG06_AppUser (AppUserKey);
ALTER TABLE ORG07_ReportDevice ADD CONSTRAINT ORG07_ReportDevice_RecruitmentReport_FK FOREIGN KEY (RecruitmentReportKey) REFERENCES ORG06_RecruitmentReport (RecruitmentReportKey);
ALTER TABLE ORG07_AbuseAlert ADD CONSTRAINT ORG07_AbuseAlert_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG07_AlertStatusChange ADD CONSTRAINT ORG07_AlertStatusChange_AppUser_FK FOREIGN KEY (AppUserKey) REFERENCES ORG06_AppUser (AppUserKey);
ALTER TABLE ORG07_AlertReport ADD CONSTRAINT ORG07_AlertReport_RecruitmentReport_FK FOREIGN KEY (RecruitmentReportKey) REFERENCES ORG06_RecruitmentReport (RecruitmentReportKey);

-- organizm 8: Trust Score, karta firmy i publikacja
ALTER TABLE ORG08_SignalSnapshot ADD CONSTRAINT ORG08_SignalSnapshot_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG08_PublishedScore ADD CONSTRAINT ORG08_PublishedScore_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG08_EmployerScoreCard ADD CONSTRAINT ORG08_EmployerScoreCard_EmployerStatus_FK FOREIGN KEY (RegistryStatusKey) REFERENCES ORG03_EmployerStatus (EmployerStatusKey);
ALTER TABLE ORG08_PostingCard ADD CONSTRAINT ORG08_PostingCard_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG08_PostingCard ADD CONSTRAINT ORG08_PostingCard_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG08_PostingCard ADD CONSTRAINT ORG08_PostingCard_SourcePlatform_FK FOREIGN KEY (SourcePlatformKey) REFERENCES ORG01_SourcePlatform (SourcePlatformKey);
ALTER TABLE ORG08_PostingCard ADD CONSTRAINT ORG08_PostingCard_PostingFamily_FK FOREIGN KEY (PostingFamilyKey) REFERENCES ORG05_PostingFamily (PostingFamilyKey);
ALTER TABLE ORG08_BadgeViewDaily ADD CONSTRAINT ORG08_BadgeViewDaily_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG08_PublicReport ADD CONSTRAINT ORG08_PublicReport_PKDCode_FK FOREIGN KEY (PKDCodeKey) REFERENCES ORG03_PKDCode (PKDCodeKey);
ALTER TABLE ORG08_PublicReport ADD CONSTRAINT ORG08_PublicReport_Region_FK FOREIGN KEY (RegionKey) REFERENCES ORG04_Region (RegionKey);
ALTER TABLE ORG08_PublicReportVersion ADD CONSTRAINT ORG08_PublicReportVersion_AppUser_FK FOREIGN KEY (AppUserKey) REFERENCES ORG06_AppUser (AppUserKey);

-- organizm 9: Role, moderacja i RODO
ALTER TABLE ORG09_UserRole ADD CONSTRAINT ORG09_UserRole_AppUser_FK FOREIGN KEY (AppUserKey) REFERENCES ORG06_AppUser (AppUserKey);
ALTER TABLE ORG09_EmployerRepresentative ADD CONSTRAINT ORG09_EmployerRepresentative_AppUser_FK FOREIGN KEY (AppUserKey) REFERENCES ORG06_AppUser (AppUserKey);
ALTER TABLE ORG09_EmployerRepresentative ADD CONSTRAINT ORG09_EmployerRepresentative_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG09_Appeal ADD CONSTRAINT ORG09_Appeal_PublishedScore_FK FOREIGN KEY (PublishedScoreKey) REFERENCES ORG08_PublishedScore (PublishedScoreKey);
ALTER TABLE ORG09_ModerationCase ADD CONSTRAINT ORG09_ModerationCase_AbuseAlert_FK FOREIGN KEY (AbuseAlertKey) REFERENCES ORG07_AbuseAlert (AbuseAlertKey);
ALTER TABLE ORG09_ModerationCase ADD CONSTRAINT ORG09_ModerationCase_RecruitmentReport_FK FOREIGN KEY (RecruitmentReportKey) REFERENCES ORG06_RecruitmentReport (RecruitmentReportKey);
ALTER TABLE ORG09_ModerationCase ADD CONSTRAINT ORG09_ModerationCase_PublishedScore_FK FOREIGN KEY (PublishedScoreKey) REFERENCES ORG08_PublishedScore (PublishedScoreKey);
ALTER TABLE ORG09_CaseAssignment ADD CONSTRAINT ORG09_CaseAssignment_AppUser_FK FOREIGN KEY (AppUserKey) REFERENCES ORG06_AppUser (AppUserKey);
ALTER TABLE ORG09_ModeratorDecision ADD CONSTRAINT ORG09_ModeratorDecision_AppUser_FK FOREIGN KEY (AppUserKey) REFERENCES ORG06_AppUser (AppUserKey);
ALTER TABLE ORG09_PrivacyRequest ADD CONSTRAINT ORG09_PrivacyRequest_AppUser_FK FOREIGN KEY (AppUserKey) REFERENCES ORG06_AppUser (AppUserKey);
ALTER TABLE ORG09_PrivacyRequestStatusChange ADD CONSTRAINT ORG09_PrivacyRequestStatusChange_AppUser_FK FOREIGN KEY (AppUserKey) REFERENCES ORG06_AppUser (AppUserKey);
ALTER TABLE ORG09_PrivacyAction ADD CONSTRAINT ORG09_PrivacyAction_TaskQueueItem_FK FOREIGN KEY (TaskQueueItemKey) REFERENCES ORG10_TaskQueueItem (TaskQueueItemKey);

-- organizm 10: Zaplecze: programy, AI i audyt
ALTER TABLE ORG10_SystemParameter ADD CONSTRAINT ORG10_SystemParameter_MeasureUnit_FK FOREIGN KEY (MeasureUnitKey) REFERENCES ORG08_MeasureUnit (MeasureUnitKey);
ALTER TABLE ORG10_ParameterValue ADD CONSTRAINT ORG10_ParameterValue_AppUser_FK FOREIGN KEY (AppUserKey) REFERENCES ORG06_AppUser (AppUserKey);
ALTER TABLE ORG10_SystemAlert ADD CONSTRAINT ORG10_SystemAlert_AppUser_FK FOREIGN KEY (AppUserKey) REFERENCES ORG06_AppUser (AppUserKey);
ALTER TABLE ORG10_AIModelPrice ADD CONSTRAINT ORG10_AIModelPrice_Currency_FK FOREIGN KEY (CurrencyKey) REFERENCES ORG04_Currency (CurrencyKey);
ALTER TABLE ORG10_AIUsageLog ADD CONSTRAINT ORG10_AIUsageLog_Currency_FK FOREIGN KEY (CurrencyKey) REFERENCES ORG04_Currency (CurrencyKey);
ALTER TABLE ORG10_AIBudget ADD CONSTRAINT ORG10_AIBudget_Currency_FK FOREIGN KEY (CurrencyKey) REFERENCES ORG04_Currency (CurrencyKey);
ALTER TABLE ORG10_AuditEntry ADD CONSTRAINT ORG10_AuditEntry_UserSession_FK FOREIGN KEY (UserSessionKey) REFERENCES ORG06_UserSession (UserSessionKey);
