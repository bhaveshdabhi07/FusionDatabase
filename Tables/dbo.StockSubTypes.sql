CREATE TABLE [dbo].[StockSubTypes] (
  [SubTypeID] [int] IDENTITY NOT FOR REPLICATION,
  [StockTypeID] [int] NULL,
  [StockSubType] [varchar](100) NULL,
  CONSTRAINT [PK_StockSubTypes] PRIMARY KEY CLUSTERED ([SubTypeID])
)
ON [PRIMARY]
GO