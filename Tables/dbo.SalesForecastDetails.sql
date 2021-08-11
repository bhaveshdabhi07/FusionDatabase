CREATE TABLE [dbo].[SalesForecastDetails] (
  [SalesForecastID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityID] [int] NULL,
  [ProjectName] [varchar](50) NULL,
  [TypeID] [int] NULL,
  CONSTRAINT [PK_SalesForecastDetails] PRIMARY KEY CLUSTERED ([SalesForecastID])
)
ON [PRIMARY]
GO