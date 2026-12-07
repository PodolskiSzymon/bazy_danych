-- Połączenia między organizmami: klucze obce do tabel z innych organizmów.
-- Uruchom po plikach 01–18. Wygenerowane z narzedzia/organizmy.py.

-- organizm 2: Odbiór danych i konto firmy
ALTER TABLE ORG02_DataDelivery ADD CONSTRAINT ORG02_DataDelivery_APIEndpoint_FK FOREIGN KEY (APIEndpointKey) REFERENCES ORG01_APIEndpoint (APIEndpointKey);
ALTER TABLE ORG02_DataDelivery ADD CONSTRAINT ORG02_DataDelivery_APIEnvironment_FK FOREIGN KEY (APIEnvironmentKey) REFERENCES ORG01_APIEnvironment (APIEnvironmentKey);
ALTER TABLE ORG02_EmployerAccount ADD CONSTRAINT ORG02_EmployerAccount_SourcePlatform_FK FOREIGN KEY (SourcePlatformKey) REFERENCES ORG01_SourcePlatform (SourcePlatformKey);

-- organizm 3: Firma z rejestrów i powiązanie kont
ALTER TABLE ORG03_Employer ADD CONSTRAINT ORG03_Employer_Country_FK FOREIGN KEY (CountryKey) REFERENCES ORG01_Country (CountryKey);
ALTER TABLE ORG03_AccountEmployerLink ADD CONSTRAINT ORG03_AccountEmployerLink_EmployerAccount_FK FOREIGN KEY (EmployerAccountKey) REFERENCES ORG02_EmployerAccount (EmployerAccountKey);
ALTER TABLE ORG03_LinkChange ADD CONSTRAINT ORG03_LinkChange_SystemUser_FK FOREIGN KEY (SystemUserKey) REFERENCES ORG09_SystemUser (SystemUserKey);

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
ALTER TABLE ORG05_PostingEvent ADD CONSTRAINT ORG05_PostingEvent_SystemUser_FK FOREIGN KEY (SystemUserKey) REFERENCES ORG09_SystemUser (SystemUserKey);
ALTER TABLE ORG05_PostingVersion ADD CONSTRAINT ORG05_PostingVersion_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG05_BoilerplatePattern ADD CONSTRAINT ORG05_BoilerplatePattern_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG05_SimilarityPair ADD CONSTRAINT ORG05_SimilarityPair_FirstJobPostingKey_FK FOREIGN KEY (FirstJobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG05_SimilarityPair ADD CONSTRAINT ORG05_SimilarityPair_SecondJobPostingKey_FK FOREIGN KEY (SecondJobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG05_FamilyMember ADD CONSTRAINT ORG05_FamilyMember_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG05_PostingFamily ADD CONSTRAINT ORG05_PostingFamily_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);

-- organizm 6: Kandydat, aplikacje i zgłoszenia wyniku
ALTER TABLE ORG06_CandidatePseudonym ADD CONSTRAINT ORG06_CandidatePseudonym_SourcePlatform_FK FOREIGN KEY (SourcePlatformKey) REFERENCES ORG01_SourcePlatform (SourcePlatformKey);
ALTER TABLE ORG06_Application ADD CONSTRAINT ORG06_Application_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG06_Application ADD CONSTRAINT ORG06_Application_DataDelivery_FK FOREIGN KEY (DataDeliveryKey) REFERENCES ORG02_DataDelivery (DataDeliveryKey);
ALTER TABLE ORG06_RecruitmentReport ADD CONSTRAINT ORG06_RecruitmentReport_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);

-- organizm 7: Weryfikacja zgłoszeń i nadużycia
ALTER TABLE ORG07_ReportCheck ADD CONSTRAINT ORG07_ReportCheck_RecruitmentReport_FK FOREIGN KEY (RecruitmentReportKey) REFERENCES ORG06_RecruitmentReport (RecruitmentReportKey);
ALTER TABLE ORG07_ReportVerdict ADD CONSTRAINT ORG07_ReportVerdict_RecruitmentReport_FK FOREIGN KEY (RecruitmentReportKey) REFERENCES ORG06_RecruitmentReport (RecruitmentReportKey);
ALTER TABLE ORG07_ReportVerdict ADD CONSTRAINT ORG07_ReportVerdict_SystemUser_FK FOREIGN KEY (SystemUserKey) REFERENCES ORG09_SystemUser (SystemUserKey);
ALTER TABLE ORG07_ReportDevice ADD CONSTRAINT ORG07_ReportDevice_RecruitmentReport_FK FOREIGN KEY (RecruitmentReportKey) REFERENCES ORG06_RecruitmentReport (RecruitmentReportKey);
ALTER TABLE ORG07_AbuseAlert ADD CONSTRAINT ORG07_AbuseAlert_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG07_AlertStatusChange ADD CONSTRAINT ORG07_AlertStatusChange_SystemUser_FK FOREIGN KEY (SystemUserKey) REFERENCES ORG09_SystemUser (SystemUserKey);
ALTER TABLE ORG07_AlertReport ADD CONSTRAINT ORG07_AlertReport_RecruitmentReport_FK FOREIGN KEY (RecruitmentReportKey) REFERENCES ORG06_RecruitmentReport (RecruitmentReportKey);

-- organizm 8: Ocena firmy i publikacja
ALTER TABLE ORG08_SignalSnapshot ADD CONSTRAINT ORG08_SignalSnapshot_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG08_PublishedScore ADD CONSTRAINT ORG08_PublishedScore_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG08_BadgeViewDaily ADD CONSTRAINT ORG08_BadgeViewDaily_JobPosting_FK FOREIGN KEY (JobPostingKey) REFERENCES ORG04_JobPosting (JobPostingKey);
ALTER TABLE ORG08_PublicReport ADD CONSTRAINT ORG08_PublicReport_PKDCode_FK FOREIGN KEY (PKDCodeKey) REFERENCES ORG03_PKDCode (PKDCodeKey);
ALTER TABLE ORG08_PublicReport ADD CONSTRAINT ORG08_PublicReport_Region_FK FOREIGN KEY (RegionKey) REFERENCES ORG04_Region (RegionKey);
ALTER TABLE ORG08_PublicReportVersion ADD CONSTRAINT ORG08_PublicReportVersion_SystemUser_FK FOREIGN KEY (SystemUserKey) REFERENCES ORG09_SystemUser (SystemUserKey);

-- organizm 9: Użytkownicy, moderacja i RODO
ALTER TABLE ORG09_EmployerRepresentative ADD CONSTRAINT ORG09_EmployerRepresentative_Employer_FK FOREIGN KEY (EmployerKey) REFERENCES ORG03_Employer (EmployerKey);
ALTER TABLE ORG09_Appeal ADD CONSTRAINT ORG09_Appeal_PublishedScore_FK FOREIGN KEY (PublishedScoreKey) REFERENCES ORG08_PublishedScore (PublishedScoreKey);
ALTER TABLE ORG09_ModerationCase ADD CONSTRAINT ORG09_ModerationCase_AbuseAlert_FK FOREIGN KEY (AbuseAlertKey) REFERENCES ORG07_AbuseAlert (AbuseAlertKey);
ALTER TABLE ORG09_ModerationCase ADD CONSTRAINT ORG09_ModerationCase_RecruitmentReport_FK FOREIGN KEY (RecruitmentReportKey) REFERENCES ORG06_RecruitmentReport (RecruitmentReportKey);
ALTER TABLE ORG09_ModerationCase ADD CONSTRAINT ORG09_ModerationCase_PublishedScore_FK FOREIGN KEY (PublishedScoreKey) REFERENCES ORG08_PublishedScore (PublishedScoreKey);
ALTER TABLE ORG09_PrivacyRequest ADD CONSTRAINT ORG09_PrivacyRequest_CandidatePseudonym_FK FOREIGN KEY (CandidatePseudonymKey) REFERENCES ORG06_CandidatePseudonym (CandidatePseudonymKey);
ALTER TABLE ORG09_PrivacyAction ADD CONSTRAINT ORG09_PrivacyAction_TaskQueueItem_FK FOREIGN KEY (TaskQueueItemKey) REFERENCES ORG10_TaskQueueItem (TaskQueueItemKey);

-- organizm 10: Zaplecze: programy, AI i audyt
ALTER TABLE ORG10_SystemParameter ADD CONSTRAINT ORG10_SystemParameter_MeasureUnit_FK FOREIGN KEY (MeasureUnitKey) REFERENCES ORG08_MeasureUnit (MeasureUnitKey);
ALTER TABLE ORG10_ParameterValue ADD CONSTRAINT ORG10_ParameterValue_SystemUser_FK FOREIGN KEY (SystemUserKey) REFERENCES ORG09_SystemUser (SystemUserKey);
ALTER TABLE ORG10_SystemAlert ADD CONSTRAINT ORG10_SystemAlert_SystemUser_FK FOREIGN KEY (SystemUserKey) REFERENCES ORG09_SystemUser (SystemUserKey);
ALTER TABLE ORG10_AIModelPrice ADD CONSTRAINT ORG10_AIModelPrice_Currency_FK FOREIGN KEY (CurrencyKey) REFERENCES ORG04_Currency (CurrencyKey);
ALTER TABLE ORG10_AIUsageLog ADD CONSTRAINT ORG10_AIUsageLog_Currency_FK FOREIGN KEY (CurrencyKey) REFERENCES ORG04_Currency (CurrencyKey);
ALTER TABLE ORG10_AIBudget ADD CONSTRAINT ORG10_AIBudget_Currency_FK FOREIGN KEY (CurrencyKey) REFERENCES ORG04_Currency (CurrencyKey);
ALTER TABLE ORG10_UserSession ADD CONSTRAINT ORG10_UserSession_SystemUser_FK FOREIGN KEY (SystemUserKey) REFERENCES ORG09_SystemUser (SystemUserKey);
