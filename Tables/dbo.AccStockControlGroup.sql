CREATE TABLE [dbo].[AccStockControlGroup] (
  [StockGroupID] [bigint] IDENTITY,
  [StockID] [bigint] NOT NULL,
  [Weight] [int] NULL,
  [Height] [int] NULL,
  [Width] [int] NULL,
  [Length] [int] NULL,
  [GroupTypeID] [int] NOT NULL,
  [DateCreated] [datetime] NOT NULL,
  [CreatedBy] [int] NOT NULL,
  CONSTRAINT [PK_AccStockControlGroup] PRIMARY KEY CLUSTERED ([StockGroupID])
)
ON [PRIMARY]
GO