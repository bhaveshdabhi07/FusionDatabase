CREATE TABLE [dbo].[Entity] (
  [EntityID] [int] IDENTITY NOT FOR REPLICATION,
  [DealerID] [int] NULL,
  [Company] [nvarchar](255) NULL,
  [EntityTypeID] [int] NULL,
  [EntityCategoryID] [int] NULL,
  [EntityCreatorID] [int] NULL,
  [EntityUpdaterID] [int] NULL,
  [ABCCatID] [int] NULL,
  [BusCatID] [int] NULL,
  [Notes] [ntext] NULL,
  [DateAdded] [datetime] NULL,
  [DateModified] [datetime] NULL,
  [LegalName] [nvarchar](255) NULL,
  [Switchboard] [nvarchar](255) NULL,
  [Fax] [nvarchar](255) NULL,
  [URL] [nvarchar](255) NULL,
  [Email] [varchar](100) NULL,
  [VATnum] [nvarchar](50) NULL,
  [TaxTypeID] [int] NULL,
  [VATexemptNum] [nvarchar](50) NULL,
  [AcceptsBackOrders] [bit] NULL,
  [MenthodOfContact] [varchar](50) NULL,
  [catdesc] [varchar](50) NULL,
  [website] [varchar](50) NULL,
  [comptel] [nvarchar](50) NULL,
  [NextCallDate] [datetime] NULL,
  [accounttypeid] [int] NULL,
  [dateupdated] [datetime] NULL,
  [TempID] [int] NULL,
  [compregnum] [varchar](50) NULL,
  [accountnum] [varchar](50) NULL,
  [modifiedby] [varchar](50) NULL,
  [IsAccountCustomer] [tinyint] NULL,
  [AccountSupplierID] [varchar](10) NULL,
  [AccountCustomerID] [varchar](10) NULL,
  [IsBirthDaySupplier] [tinyint] NULL,
  [IsBirthDayCourier] [tinyint] NULL,
  [IsAnniversaryCourier] [tinyint] NULL,
  [IsAnniversarySupplier] [tinyint] NULL,
  [IsAccountSupplier] [tinyint] NULL,
  [IsSupplier] [tinyint] NULL,
  [InvoiceTo] [int] NULL,
  [Currency] [int] NULL,
  [CreditLimit] [money] NULL,
  [PaymentTerms] [int] NULL,
  [SDLNo] [varchar](50) NULL,
  [SICCode] [varchar](50) NULL,
  [OFONo] [varchar](50) NULL,
  [Markup] [float] NULL,
  [ClientRating] [varchar](50) NULL,
  [Manualrating] [varchar](50) NULL,
  [SalesConsID] [int] NULL,
  [AlternateCompanyID] [int] NULL,
  [Comments] [varchar](8000) NULL,
  [CardTypeID] [int] NULL,
  [CreditCardName] [varchar](50) NULL,
  [CreditCardNumber] [varchar](50) NULL,
  [Expmonth] [int] NULL,
  [ExpYear] [int] NULL,
  [BankReconNotes] [varchar](500) NULL,
  [AccStatID] [int] NULL,
  [AvgPaymentTime] [int] NULL,
  [VendorNumber] [varchar](50) NULL,
  [SourceID] [int] NULL,
  [PriceListID] [int] NULL,
  [BankBranchName] [varchar](255) NULL,
  [BankBranchCode] [varchar](20) NULL,
  [DebitOrder] [money] NULL,
  [Refno] [varchar](500) NULL,
  [IndustryID] [int] NULL,
  [entitysubtypeid] [int] NULL,
  [TempIDVarchar] [varchar](500) NULL,
  [InActive] [bit] NULL,
  [CntOrderNumber] [bit] NULL,
  [CntIDNumber] [bit] NULL,
  [CntDamageWaiver] [bit] NULL,
  [CntSites] [bit] NULL,
  [AltSupplier] [int] NULL,
  [InterestWhenOverdue] [bit] NULL,
  [InterestRatePA] [decimal](18, 4) NULL,
  [InterestAfterDays] [int] NULL,
  [InterestCompounded] [bit] NULL,
  [MatrixValue] [int] NULL,
  [MatrixUserID] [int] NULL,
  [SalesValueID] [int] NULL,
  [SalesTeleID] [int] NULL,
  [SalesSolutionID] [int] NULL,
  [PreviousEntityID] [int] NULL,
  [DynamicsAccNo] [varchar](50) NULL,
  [DynamicsAccNo2] [varchar](50) NULL,
  [DynamicsAccNo3] [varchar](50) NULL,
  [DynamicsAccNo4] [varchar](50) NULL,
  [SettlementDiscPerc] [float] NULL,
  [SettlementDiscDays] [int] NULL,
  [B2BClientID] [int] NULL,
  [ClientLogoPath] [nvarchar](max) NULL,
  [IsB2BDealer] [bit] NULL,
  [ReportCategoryID] [int] NULL,
  [IsRequiredOrderNumber] [bit] NULL,
  [SalesRegionID] [int] NULL,
  [LastContactedDate] [datetime] NULL,
  [DefaultWorkScope] [nvarchar](max) NULL,
  [MinimumGPPerc] [float] NULL,
  [EmailBackUP] [varchar](100) NULL,
  [BusUnitID] [int] NULL,
  [InterestPerDivision] [bit] NULL,
  [AllowCreditLimitZero] [bit] NULL,
  [NoOfDaysBeforeDeliveryDay] [int] NULL,
  [StopTimeForOrderPlace] [time] NULL,
  [CheckOnlineLevel] [bit] NULL,
  [CheckDeliveryLoadTime] [bit] NULL,
  [ServiceCommissionPerc] [float] NULL,
  [MaterialCommissionPerc] [float] NULL,
  [CreditLimitOverridePerc] [decimal] NULL,
  [GracePeriod] [int] NULL,
  [TypeID] [int] NULL,
  [IsHighPriority] [bit] NULL,
  [ContainerId] [bigint] NULL,
  [DoNotOverrideDueDate] [bit] NULL,
  CONSTRAINT [PK_Entities] PRIMARY KEY CLUSTERED ([EntityID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX [FK_Entity_Company]
  ON [dbo].[Entity] ([Company])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Entity_ABCCatID]
  ON [dbo].[Entity] ([ABCCatID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Entity_AccountCustomerID]
  ON [dbo].[Entity] ([AccountCustomerID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Entity_AccountSupplierID]
  ON [dbo].[Entity] ([AccountSupplierID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Entity_accounttypeid]
  ON [dbo].[Entity] ([accounttypeid])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Entity_AccStatID]
  ON [dbo].[Entity] ([AccStatID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Entity_AlternateCompanyID]
  ON [dbo].[Entity] ([AlternateCompanyID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Entity_BusCatID]
  ON [dbo].[Entity] ([BusCatID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Entity_CardTypeID]
  ON [dbo].[Entity] ([CardTypeID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Entity_DealerID]
  ON [dbo].[Entity] ([DealerID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Entity_EntityCategoryID]
  ON [dbo].[Entity] ([EntityCategoryID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Entity_EntityCreatorID]
  ON [dbo].[Entity] ([EntityCreatorID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Entity_entitysubtypeid]
  ON [dbo].[Entity] ([entitysubtypeid])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Entity_EntityTypeID]
  ON [dbo].[Entity] ([EntityTypeID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Entity_EntityUpdaterID]
  ON [dbo].[Entity] ([EntityUpdaterID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Entity_IndustryID]
  ON [dbo].[Entity] ([IndustryID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Entity_SalesConsID]
  ON [dbo].[Entity] ([SalesConsID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Entity_TaxTypeID]
  ON [dbo].[Entity] ([TaxTypeID])
  ON [PRIMARY]
GO