CREATE TABLE [dbo].[AccDispatchSerialNumbers] (
  [AccDispatchSerialID] [int] IDENTITY,
  [DocID] [bigint] NULL,
  [StockID] [bigint] NULL,
  [ConSerialNumber] [varchar](50) NULL,
  PRIMARY KEY CLUSTERED ([AccDispatchSerialID])
)
ON [PRIMARY]
GO