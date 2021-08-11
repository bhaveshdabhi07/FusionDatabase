CREATE TABLE [dbo].[Perx_Sales_Target] (
  [PerxSalesTargetID] [int] IDENTITY,
  [RegionID] [int] NULL,
  [TargetSales] [float] NULL,
  [Period] [varchar](100) NULL,
  [PerformanceScore] [varchar](50) NULL,
  [CustomerType] [varchar](100) NULL,
  [ProductCodes] [varchar](100) NULL,
  [Store] [varchar](100) NULL,
  [CreationDate] [datetime] NULL,
  [NTFTarget] [float] NULL,
  [UpsellTarget] [float] NULL,
  [Agent] [varchar](100) NULL,
  [AgentReference] [varchar](100) NULL,
  [StoreManager] [varchar](1000) NULL,
  [RegionalManager] [varchar](1000) NULL,
  CONSTRAINT [PK_Perx_Sales_Target] PRIMARY KEY CLUSTERED ([PerxSalesTargetID])
)
ON [PRIMARY]
GO