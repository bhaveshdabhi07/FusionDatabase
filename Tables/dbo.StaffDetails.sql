CREATE TABLE [dbo].[StaffDetails] (
  [StaffDetailsID] [int] IDENTITY,
  [Firstname] [nvarchar](50) NULL,
  [Surname] [nvarchar](50) NULL,
  [Intials] [nvarchar](20) NULL,
  [TitleID] [int] NULL,
  [GenderID] [int] NULL,
  [RaceID] [int] NULL,
  [IDNumber] [nvarchar](50) NULL,
  [PassportNo] [nvarchar](50) NULL,
  [WorkPermitNo] [nvarchar](50) NULL,
  [IssuedCountryID] [int] NULL,
  [ExpiryDate] [datetime] NULL,
  [CitizenshipID] [int] NULL,
  [TelNumber1] [nvarchar](50) NULL,
  [TelNumber2] [nvarchar](50) NULL,
  [TelNumber3] [nvarchar](50) NULL,
  [EmailAddress] [nvarchar](100) NULL,
  [Disability] [int] NULL,
  [NatureOfDisablility] [nvarchar](max) NULL,
  [CriminalRecord] [int] NULL,
  [CriminalCheck] [int] NULL,
  [CurrentEmployee] [int] NULL,
  [NoticePeriod] [int] NULL,
  [PeriodOfNotice] [int] NULL,
  [TermsCondition] [bit] NULL,
  [CreatedBy] [int] NULL,
  [MaritialStatusId] [int] NULL,
  [SpouseRelativeFirstName] [varchar](250) NULL,
  [SpouseRelativeSurname] [varchar](250) NULL,
  [TelNumber4] [nvarchar](max) NULL,
  [SpouseRelativeTelNo1] [nvarchar](max) NULL,
  [SpouseRelativeTelNo2] [nvarchar](max) NULL,
  [SpouseRelativeCellNo] [nvarchar](max) NULL,
  [OnboardStaffStatusID] [int] NULL,
  [StaffPicture] [varchar](200) NULL,
  [StatusID] [int] NULL,
  [Maidenname] [nvarchar](max) NULL,
  [InActive] [bit] NULL,
  [CovidVaccinated] [int] NULL,
  [ShareVaccineResult] [int] NULL,
  [DepartmentID] [int] NULL,
  [BirthDate] [datetime] NULL,
  [StaffNum] [varchar](500) NULL,
  [NickName] [varchar](50) NULL,
  [Profile] [nvarchar](max) NULL,
  [WorkPermitExpiryDate] [datetime] NULL,
  [ispermanent] [bit] NULL,
  [IsContractor] [bit] NULL,
  [isContract] [bit] NULL,
  [isOther] [bit] NULL,
  [StaffTypeID] [int] NULL,
  [position] [int] NULL,
  [JobDepartment] [int] NULL,
  [OccCat] [int] NULL,
  [OccLevel] [int] NULL,
  [location] [int] NULL,
  [PaypointID] [int] NULL,
  [PositionTypeId] [int] NULL,
  [LeaveStartDate] [datetime] NULL,
  [CycleStart] [datetime] NULL,
  [LeaveOBDate] [datetime] NULL,
  [UseLeaveStartDate] [bit] NULL,
  [LeaveProfileID] [int] NULL,
  [EmploymentTypeID] [int] NULL,
  [BusinessEmail] [nvarchar](100) NULL,
  [BusinessEmail2] [nvarchar](100) NULL,
  [VisaTypeID] [int] NULL,
  [BloodTypeID] [int] NULL,
  [InternationalID] [varchar](100) NULL,
  [IsSexualOffender] [bit] NULL,
  [MedicalAdditional1] [varchar](100) NULL,
  [MedicalAdditional2] [int] NULL,
  [RegisterID] [int] NULL,
  [CosttoCompany] [float] NULL,
  [PayRate] [money] NULL,
  [BillingRate] [float] NULL,
  [Additional1] [varchar](500) NULL,
  [Additional2] [varchar](500) NULL,
  [Additional3] [varchar](500) NULL,
  [Additional4] [varchar](500) NULL,
  [Additional5] [int] NULL,
  [Additional6] [int] NULL,
  [Additional7] [varchar](500) NULL,
  [Additional8] [varchar](500) NULL,
  [Additional9] [int] NULL,
  [Additional10] [int] NULL,
  [Additional11] [int] NULL,
  [Additional12] [int] NULL,
  [ForeignNationalID] [int] NULL,
  [FunctionalDisciplineID] [int] NULL,
  [ProjectReportCategoryID] [int] NULL,
  [SupplierID] [int] NULL,
  [JobDiscr] [varchar](500) NULL,
  [PrefferedLanguage1] [int] NULL,
  [NoOfChildren] [varchar](50) NULL,
  [IsIDVerified] [bit] NOT NULL DEFAULT (0),
  [IsBankAccountVerified] [bit] NOT NULL DEFAULT (0),
  CONSTRAINT [PK_StaffDetails] PRIMARY KEY CLUSTERED ([StaffDetailsID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[StaffDetails]
  ADD FOREIGN KEY ([RegisterID]) REFERENCES [dbo].[Register] ([ID])
GO

ALTER TABLE [dbo].[StaffDetails]
  ADD CONSTRAINT [FK_StaffDetails_Additional10] FOREIGN KEY ([Additional10]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[StaffDetails]
  ADD CONSTRAINT [FK_StaffDetails_Additional11] FOREIGN KEY ([Additional11]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[StaffDetails]
  ADD CONSTRAINT [FK_StaffDetails_Additional12] FOREIGN KEY ([Additional12]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[StaffDetails]
  ADD CONSTRAINT [FK_StaffDetails_Additional5] FOREIGN KEY ([Additional5]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[StaffDetails]
  ADD CONSTRAINT [FK_StaffDetails_Additional6] FOREIGN KEY ([Additional6]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[StaffDetails]
  ADD CONSTRAINT [FK_StaffDetails_Additional9] FOREIGN KEY ([Additional9]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[StaffDetails]
  ADD CONSTRAINT [FK_StaffDetails_ForeignNational] FOREIGN KEY ([ForeignNationalID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[StaffDetails]
  ADD CONSTRAINT [FK_StaffDetails_FunctionalDiscipline] FOREIGN KEY ([FunctionalDisciplineID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[StaffDetails]
  ADD CONSTRAINT [FK_StaffDetails_PrefferedLanguage1] FOREIGN KEY ([PrefferedLanguage1]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[StaffDetails]
  ADD CONSTRAINT [FK_StaffDetails_ReportCategory] FOREIGN KEY ([ProjectReportCategoryID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[StaffDetails]
  ADD CONSTRAINT [FK_StaffDetails_Supplier] FOREIGN KEY ([SupplierID]) REFERENCES [dbo].[Entity] ([EntityID])
GO