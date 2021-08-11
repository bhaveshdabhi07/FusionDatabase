CREATE TABLE [dbo].[AccStockTransfer] (
  [StockTransferID] [int] IDENTITY NOT FOR REPLICATION,
  [DateTransfered] [datetime] NULL,
  [DateReceived] [datetime] NULL,
  [ReceivedBy] [int] NULL,
  [TransferedBy] [int] NULL,
  [CreatedBy] [int] NULL,
  [DocStatus] [varchar](20) NULL,
  [DateCreated] [datetime] NULL
)
ON [PRIMARY]
GO