CREATE TABLE [dbo].[AccStockTransferDetail] (
  [TransferDetailID] [int] IDENTITY NOT FOR REPLICATION,
  [StockTransferID] [int] NULL,
  [StockID] [int] NULL,
  [Qty] [float] NULL,
  [SerialNo] [varchar](255) NULL,
  [FromDiv] [int] NULL,
  [ToDiv] [int] NULL,
  [FromCont] [int] NULL,
  [ToCont] [int] NULL,
  [SplitStock] [bit] NULL,
  [SplitQty] [float] NULL,
  [SplitStockID] [int] NULL,
  [ExpendOnArrival] [bit] NULL,
  CONSTRAINT [PK_AccStockTransferDetail] PRIMARY KEY CLUSTERED ([TransferDetailID])
)
ON [PRIMARY]
GO