CREATE TABLE [dbo].[FusionSQLValidation] (
  [ID] [int] IDENTITY,
  [Division] [nvarchar](4000) NULL,
  [AccountNum] [nvarchar](4000) NULL,
  [ReportCat] [nvarchar](4000) NULL,
  [Code] [nvarchar](4000) NULL,
  [Description] [nvarchar](4000) NULL,
  [Comments] [nvarchar](4000) NULL,
  [PayRun] [nvarchar](4000) NULL,
  [QTY] [nvarchar](4000) NULL,
  [Price] [nvarchar](4000) NULL,
  [SubTotal] [nvarchar](4000) NULL,
  [PriceIncl] [nvarchar](4000) NULL,
  [ErrorComment] [nvarchar](4000) NULL
)
ON [PRIMARY]
GO