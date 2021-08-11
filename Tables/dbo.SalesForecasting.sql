CREATE TABLE [dbo].[SalesForecasting] (
  [SalesForecastingID] [int] IDENTITY,
  [Actual] [money] NULL,
  [JobID] [int] NULL,
  [Markup] [float] NULL,
  [BudgetDetailID] [int] NULL,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [Month] [datetime] NULL,
  [TypeID] [int] NULL,
  [Amount] [money] NULL,
  [Matchup] [money] NULL,
  CONSTRAINT [PK_SalesForecasting] PRIMARY KEY CLUSTERED ([SalesForecastingID])
)
ON [PRIMARY]
GO