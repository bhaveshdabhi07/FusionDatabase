CREATE TABLE [dbo].[Agent_Sales] (
  [AgentSalesID] [int] IDENTITY,
  [RegionID] [int] NULL,
  [ActualSales] [float] NULL,
  [Period] [varchar](100) NULL,
  [PerformanceScore] [varchar](50) NULL,
  [CustomerType] [varchar](100) NULL,
  [ProductCodes] [varchar](100) NULL,
  [Agent] [varchar](100) NULL,
  [Store] [varchar](100) NULL,
  [AgentReference] [varchar](100) NULL,
  [StoreManager] [varchar](1000) NULL,
  [RegionalManager] [varchar](1000) NULL,
  [CreationDate] [datetime] NULL,
  CONSTRAINT [PK_Agent_Sales] PRIMARY KEY CLUSTERED ([AgentSalesID])
)
ON [PRIMARY]
GO