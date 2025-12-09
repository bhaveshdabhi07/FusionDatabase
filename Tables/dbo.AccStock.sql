CREATE TABLE [dbo].[AccStock] (
  [StockID] [bigint] IDENTITY NOT FOR REPLICATION,
  [StockCode] [varchar](500) NULL,
  [StockDescription] [varchar](6000) NULL,
  [IsTangible] [bit] NULL,
  [RequiresScanning] [bit] NULL,
  [PurchasedBy] [int] NULL,
  [SoldBy] [int] NULL,
  [SoldByToPurchasedByRatio] [float] NULL,
  [StockType] [int] NULL,
  [IsManufactured] [bit] NULL,
  [ReOrderLevel] [int] NULL,
  [LeadTime] [int] NULL,
  [JournalID] [int] NULL,
  [SubJournalID] [int] NULL,
  [Length] [float] NULL,
  [Width] [float] NULL,
  [Height] [float] NULL,
  [Weight] [float] NULL,
  [PackagingID] [int] NULL,
  [Warranty] [float] NULL,
  [IsTaxPayment] [bit] NULL,
  [isPipeline] [bit] NULL,
  [DefaultContainerID] [int] NULL,
  [Specifications] [varchar](8000) NULL,
  [BrochurePath] [varchar](500) NULL,
  [ProductImage] [image] NULL,
  [PackLength] [float] NULL,
  [PackWidth] [float] NULL,
  [PackHeight] [float] NULL,
  [PackWeight] [float] NULL,
  [IsAccCode] [bit] NULL,
  [DeliveryTerms] [varchar](50) NULL,
  [IsAccountCode] [bit] NULL,
  [SubTypeID] [int] NULL,
  [IsHidden] [bit] NULL,
  [DateCreated] [datetime] NULL,
  [DateModified] [datetime] NULL,
  [LimitToContainers] [bit] NULL,
  [Barcode] [varchar](255) NULL,
  [SalesGroup] [int] NULL,
  [ModifiedBy] [int] NULL,
  [BalanceSheetOnly] [bit] NULL,
  [Extraspecifications] [varchar](1500) NULL,
  [quoteGroupID] [int] NULL,
  [IsSplittable] [bit] NULL,
  [TaxTypeID] [int] NULL,
  [Fulfillment] [int] NULL,
  [ManufacureID] [int] NULL,
  [StockValuationMethod] [int] NULL,
  [IsRentable] [bit] NULL,
  [RentalPeriodType] [int] NULL,
  [RentalDuration] [float] NULL,
  [ReportCategory] [varchar](500) NULL,
  [MinReOrderAmt] [int] NULL,
  [DefaultBinName] [varchar](255) NULL,
  [ResourceSource] [int] NULL,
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
  [Additionaldate] [datetime] NULL,
  [RequiresBatchNo] [bit] NULL,
  [BestBeforeNoOfDays] [int] NULL,
  [ExpiryNoOfDays] [int] NULL,
  [RequiresDeposit] [bit] NULL,
  [DepositValue] [money] NULL,
  [ReportCategoryID] [int] NULL,
  [NoUploadRequired] [bit] NULL,
  [IsFromQB] [bit] NULL,
  [SingleJobPerBatch] [bit] NULL,
  [isFavourite] [bit] NULL,
  [FavouriteRank] [int] NULL,
  [IsFixedAsset] [bit] NULL,
  [SplitType] [int] NULL,
  [StockImage] [nvarchar](max) NULL,
  [ShowOnB2B] [bit] NULL,
  [ShowOnB2C] [bit] NULL,
  [IsRepairable] [bit] NULL,
  [AlwaysPrint] [bit] NULL,
  [Discontinued] [bit] NULL,
  [MaxBatchQty] [float] NULL,
  [MinBatchQty] [float] NULL,
  [SubLinkLookupID] [int] NULL,
  [IsPromotional] [bit] NULL,
  [MiscItem] [bit] NULL,
  [B2BTypeID] [int] NULL,
  [B2BSubTypeID] [int] NULL,
  [B2BSubSubTypeID] [int] NULL,
  [IsMachine] [bit] NULL,
  [BestBeforeDays] [float] NULL,
  [ExpireAfterDays] [float] NULL,
  [MaxQtyPerBatch] [float] NULL,
  [MinQtyPerBatch] [float] NULL,
  [ExcludeMinGPQuotes] [bit] NULL,
  [ExcludeMinGPB2B] [bit] NULL,
  [IsKilometerItem] [bit] NULL,
  [CreatedBy] [int] NULL,
  [SupplierID] [bigint] NULL,
  [RequiresManufacturingDate] [bit] NULL,
  [RequiresBestBeforeDate] [bit] NULL,
  [RequiresExpiryDate] [bit] NULL,
  [OnHold] [bit] NULL,
  [QuarantineDays] [int] NULL,
  [RequireQuarantine] [bit] NULL,
  [EnableMultiplier] [bit] NOT NULL CONSTRAINT [DF_AccStock_EnableMultiplier] DEFAULT (0),
  [LengthType] [varchar](10) NULL,
  [WidthType] [varchar](10) NULL,
  [HeightType] [varchar](10) NULL,
  [WeightType] [varchar](10) NULL,
  [IsSalesKit] [bit] NULL,
  CONSTRAINT [PK_AccStock] PRIMARY KEY CLUSTERED ([StockID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX [IX_AccStock_JournalID]
  ON [dbo].[AccStock] ([JournalID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStock_PurchasedBy]
  ON [dbo].[AccStock] ([PurchasedBy])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStock_SoldBy]
  ON [dbo].[AccStock] ([SoldBy])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStock_StockType]
  ON [dbo].[AccStock] ([StockType])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStock_StockValuationMethod]
  ON [dbo].[AccStock] ([StockValuationMethod])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStock_SubJournalID]
  ON [dbo].[AccStock] ([SubJournalID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccStock_TaxTypeID]
  ON [dbo].[AccStock] ([TaxTypeID])
  ON [PRIMARY]
GO