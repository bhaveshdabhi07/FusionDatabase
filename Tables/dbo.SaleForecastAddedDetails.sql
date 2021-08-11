CREATE TABLE [dbo].[SaleForecastAddedDetails] (
  [ForecastID] [int] IDENTITY NOT FOR REPLICATION,
  [Description] [varchar](50) NULL,
  [TypeID] [int] NULL,
  [SalesForecastID] [int] NULL,
  [January] [money] NULL,
  [Febuary] [money] NULL,
  [March] [money] NULL,
  [April] [money] NULL,
  [May] [money] NULL,
  [June] [money] NULL,
  [July] [money] NULL,
  [August] [money] NULL,
  [September] [money] NULL,
  [October] [money] NULL,
  [November] [money] NULL,
  [December] [money] NULL,
  [FYear] [datetime] NULL,
  CONSTRAINT [PK_SaleForecastAddedDetails] PRIMARY KEY CLUSTERED ([ForecastID])
)
ON [PRIMARY]
GO