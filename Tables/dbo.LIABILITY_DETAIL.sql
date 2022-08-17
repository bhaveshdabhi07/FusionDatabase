CREATE TABLE [dbo].[LIABILITY_DETAIL] (
  [LineID] [bigint] IDENTITY NOT FOR REPLICATION,
  [DocID] [bigint] NULL,
  [StockID] [bigint] NULL,
  [StockCode] [varchar](255) NULL,
  [StockDescription] [varchar](8000) NULL,
  [Qty] [float] NULL,
  [PriceCategoryID] [int] NULL,
  [CostPriceEx] [float] NULL,
  [PriceEx] [float] NULL,
  [DiscPerc] [float] NULL,
  [TaxTypeID] [int] NULL,
  [Tax] [float] NULL,
  [MarkupPerc] [float] NULL,
  [Comments] [varchar](2000) NULL,
  [GroupName] [varchar](500) NULL,
  [Rank] [int] NULL,
  [ProjectID] [int] NULL,
  [DivisionID] [int] NULL,
  [ReportCategoryID] [int] NULL,
  [ComponentOfLineID] [bigint] NULL,
  [JobDepartmentID] [int] NULL,
  [DueDate] [datetime] NULL,
  [IntrestRate] [float] NULL,
  CONSTRAINT [PK_LIABILITY_DETAIL] PRIMARY KEY CLUSTERED ([LineID])
)
ON [PRIMARY]
GO