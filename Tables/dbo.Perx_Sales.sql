CREATE TABLE [dbo].[Perx_Sales] (
  [PerxSalesID] [int] IDENTITY,
  [RegionID] [int] NULL,
  [ActualSales] [float] NULL,
  [Period] [varchar](100) NULL,
  [PerformanceScore] [varchar](50) NULL,
  [CustomerType] [varchar](100) NULL,
  [ProductCodes] [varchar](100) NULL,
  [Store] [varchar](100) NULL,
  [CreationDate] [datetime] NULL,
  [Agent] [varchar](100) NULL,
  [AgentReference] [varchar](100) NULL,
  [StoreManager] [varchar](1000) NULL,
  [RegionalManager] [varchar](1000) NULL,
  CONSTRAINT [PK_Perx_Sales] PRIMARY KEY CLUSTERED ([PerxSalesID])
)
ON [PRIMARY]
GO