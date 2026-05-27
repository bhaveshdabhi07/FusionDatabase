CREATE TABLE [dbo].[EntityContact] (
  [EntityContactID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityID] [int] NULL,
  [EntityTypeID] [int] NULL,
  [EntityCategoryID] [int] NULL,
  [AlternateContactID] [int] NULL,
  [EntityContactUpdaterID] [int] NULL,
  [EntityContactCreatorID] [int] NULL,
  [PhysicalAddrID] [int] NULL,
  [PostalAddrID] [int] NULL,
  [ContTypeID] [int] NULL,
  [PositionID] [int] NULL,
  [InterestID] [int] NULL,
  [SalesConsID] [int] NULL,
  [buscatid] [int] NULL,
  [ABCcatid] [int] NULL,
  [IsDefault] [bit] NULL,
  [Company] [varchar](100) NULL,
  [FirstName] [varchar](100) NULL,
  [Surname] [varchar](100) NULL,
  [Title] [int] NULL,
  [Initials] [nvarchar](50) NULL,
  [Phone1] [nvarchar](50) NULL,
  [Phone2] [nvarchar](50) NULL,
  [Phone3] [nvarchar](50) NULL,
  [HomePhone] [nvarchar](50) NULL,
  [Cell] [nvarchar](50) NULL,
  [Fax] [nvarchar](50) NULL,
  [Email] [nvarchar](500) NULL,
  [Ext] [nvarchar](50) NULL,
  [Department] [nvarchar](50) NULL,
  [Spouse] [nvarchar](50) NULL,
  [AsstTitle] [nvarchar](50) NULL,
  [AsstName] [nvarchar](50) NULL,
  [AsstPhone] [nvarchar](50) NULL,
  [AsstExt] [nvarchar](50) NULL,
  [Hobbies] [ntext] NULL,
  [Notes] [ntext] NULL,
  [Address1] [nvarchar](255) NULL,
  [Address2] [nvarchar](255) NULL,
  [Address3] [nvarchar](255) NULL,
  [City] [nvarchar](255) NULL,
  [State] [nvarchar](255) NULL,
  [Code] [nvarchar](50) NULL,
  [Region] [nvarchar](255) NULL,
  [Country] [nvarchar](255) NULL,
  [poaddress1] [nvarchar](255) NULL,
  [poaddress2] [nvarchar](255) NULL,
  [poaddress3] [nvarchar](255) NULL,
  [pocity] [nvarchar](255) NULL,
  [postate] [nvarchar](255) NULL,
  [pocode] [nvarchar](50) NULL,
  [poregion] [nvarchar](255) NULL,
  [pocountry] [nvarchar](255) NULL,
  [BirthDate] [datetime] NULL,
  [Path] [nvarchar](255) NULL,
  [Province] [nvarchar](50) NULL,
  [IsSupplier] [bit] NULL,
  [SendEmail] [bit] NULL,
  [SendSMS] [bit] NULL,
  [DateUpdated] [datetime] NULL,
  [AccountNum] [varchar](50) NULL,
  [EntityHType] [varchar](50) NULL,
  [DateAdded] [datetime] NULL,
  [DateModified] [datetime] NULL,
  [OutlookID] [varchar](200) NULL,
  [OwningUserID] [int] NULL CONSTRAINT [DF__DbaMgr_Tm__Ownin__26EFBBC6] DEFAULT (0),
  [TempID] [int] NULL,
  [Position] [varchar](255) NULL,
  [asstemail] [varchar](50) NULL,
  [sendpost] [tinyint] NULL,
  [Dissacosiate] [varchar](50) NULL,
  [modifiedby] [varchar](50) NULL,
  [BirthdaySupplierID] [int] NULL,
  [BirthdayCourierID] [int] NULL,
  [JobTitle] [int] NULL,
  [AnniversarySupplierID] [int] NULL,
  [AnniversaryCourierID] [int] NULL,
  [AnniversaryDate] [datetime] NULL,
  [accounttypeid] [int] NULL,
  [AccountRef] [varchar](50) NULL,
  [IDNumber] [varchar](50) NULL,
  [BankName] [varchar](50) NULL,
  [AccountNo] [varchar](50) NULL,
  [AccountName] [varchar](50) NULL,
  [BankAccountName] [varchar](50) NULL,
  [BranchCode] [varchar](50) NULL,
  [AccTypeID] [int] NULL,
  [emailref] [varchar](50) NULL,
  [CreditCardName] [varchar](50) NULL,
  [CreditCardNumber] [varchar](50) NULL,
  [ExpiryDate] [datetime] NULL,
  [CardTypeID] [int] NULL,
  [IsCreditCard] [bit] NULL,
  [inUse] [bit] NULL,
  [ExpMonth] [int] NULL,
  [ExpYear] [int] NULL,
  [AgentRef] [varchar](50) NULL,
  [AgnetID] [int] NULL,
  [Press] [bit] NULL,
  [ProjCust] [bit] NULL,
  [Completed] [bit] NULL,
  [DepartmentID] [int] NULL,
  [IndustryID] [int] NULL,
  [entitysubtypeid] [int] NULL,
  [UseCompAddr] [bit] NULL,
  [Additional1] [varchar](250) NULL,
  [Additional2] [varchar](250) NULL,
  [Additional3] [varchar](250) NULL,
  [Additional4] [varchar](250) NULL,
  [AdditionalID5] [int] NULL,
  [AdditionalID6] [int] NULL,
  [AdditionalID7] [int] NULL,
  [AdditionalID8] [int] NULL,
  [InActive] [bit] NULL,
  [ScreenshotPath] [varchar](500) NULL,
  [DefaultFrequency] [varchar](255) NULL,
  [OpeningHours] [varchar](255) NULL,
  [MatrixUserID] [bigint] NULL,
  [GpsLocation] [varchar](100) NULL,
  [MatrixValue] [int] NULL,
  [NkAddrID] [int] NULL,
  [MaritalStatus] [int] NULL,
  [Gender] [int] NULL,
  [Ethnicity] [int] NULL,
  [Citizenship] [int] NULL,
  [MultiNational] [bit] NULL,
  [PropertyOwner] [bit] NULL,
  [AvailableTimeFrom] [time] NULL,
  [AvailableTimeTo] [time] NULL,
  [RecurringComment] [text] NULL,
  [isDefaultContact] [bit] NULL,
  [ContactPicture] [varchar](200) NULL,
  [LastContactedDate] [datetime] NULL,
  [PassportNo] [varchar](100) NULL,
  [AlternateNo] [varchar](100) NULL,
  [IsHighPriority] [bit] NULL,
  [IsSendAccountTo] [bit] NULL,
  [AdditionalDate1] [datetime] NULL,
  [AdditionalDate2] [datetime] NULL,
  [AdditionalDate3] [datetime] NULL,
  [Additional9] [varchar](250) NULL,
  [Additional10] [varchar](250) NULL,
  CONSTRAINT [PK_EntityContact] PRIMARY KEY CLUSTERED ([EntityContactID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX [IX_EntityContact_ABCcatid]
  ON [dbo].[EntityContact] ([ABCcatid])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EntityContact_AccTypeID]
  ON [dbo].[EntityContact] ([AccTypeID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EntityContact_DepartmentID]
  ON [dbo].[EntityContact] ([DepartmentID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EntityContact_EntityCategoryID]
  ON [dbo].[EntityContact] ([EntityCategoryID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EntityContact_EntityContactCreatorID]
  ON [dbo].[EntityContact] ([EntityContactCreatorID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EntityContact_EntityContactUpdaterID]
  ON [dbo].[EntityContact] ([EntityContactUpdaterID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EntityContact_EntityID]
  ON [dbo].[EntityContact] ([EntityID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EntityContact_EntityTypeID]
  ON [dbo].[EntityContact] ([EntityTypeID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EntityContact_IndustryID]
  ON [dbo].[EntityContact] ([IndustryID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EntityContact_PhysicalAddrID]
  ON [dbo].[EntityContact] ([PhysicalAddrID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EntityContact_PositionID]
  ON [dbo].[EntityContact] ([PositionID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EntityContact_PostalAddrID]
  ON [dbo].[EntityContact] ([PostalAddrID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EntityContact_SalesConsID]
  ON [dbo].[EntityContact] ([SalesConsID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EntityContact_Title]
  ON [dbo].[EntityContact] ([Title])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[EntityContact]
  ADD CONSTRAINT [FK_EntityContact_Lookup_Additional5] FOREIGN KEY ([AdditionalID5]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[EntityContact]
  ADD CONSTRAINT [FK_EntityContact_Lookup_Additional6] FOREIGN KEY ([AdditionalID6]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[EntityContact]
  ADD CONSTRAINT [FK_EntityContact_Lookup_Additional7] FOREIGN KEY ([AdditionalID7]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[EntityContact]
  ADD CONSTRAINT [FK_EntityContact_Lookup_Additional8] FOREIGN KEY ([AdditionalID8]) REFERENCES [dbo].[Lookup] ([LookupID])
GO