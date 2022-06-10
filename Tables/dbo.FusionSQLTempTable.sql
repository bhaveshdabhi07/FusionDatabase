CREATE TABLE [dbo].[FusionSQLTempTable] (
  [ID] [int] IDENTITY,
  [AccountNum] [nvarchar](4000) NULL,
  [ReportCat] [nvarchar](4000) NULL,
  [Code] [nvarchar](4000) NULL,
  [Description] [nvarchar](4000) NULL,
  [Comments] [nvarchar](4000) NULL,
  [Divisions] [nvarchar](4000) NULL,
  [PayRun] [nvarchar](4000) NULL,
  [Qty] [nvarchar](4000) NULL,
  [Price] [nvarchar](4000) NULL,
  [Tax%] [nvarchar](4000) NULL,
  [Sub Total Ex.] [nvarchar](4000) NULL,
  [Price Incl.] [nvarchar](4000) NULL,
  [Total Incl.] [nvarchar](4000) NULL
)
ON [PRIMARY]
GO