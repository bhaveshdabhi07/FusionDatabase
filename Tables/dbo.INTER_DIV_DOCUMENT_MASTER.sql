CREATE TABLE [dbo].[INTER_DIV_DOCUMENT_MASTER] (
  [DocID] [bigint] IDENTITY,
  [ClientID] [bigint] NULL,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [DocStatus] [varchar](50) NULL,
  [MakeSalesOrder] [bit] NULL,
  [MakeInvoice] [bit] NULL,
  [MakeDispatchNote] [bit] NULL,
  [MakePurchaseOrder] [bit] NULL,
  [MakeSupplierInvoice] [bit] NULL,
  [MakeGoodsReceivedNote] [bit] NULL,
  [BaseDocID] [bigint] NULL,
  [BaseDocType] [varchar](100) NULL,
  [IsBuyOut] [bit] NULL,
  [FromDivisionID] [int] NULL,
  [ToDivisionID] [int] NULL,
  [FromContainerID] [int] NULL,
  [ToContainerID] [int] NULL,
  [SupplierID] [bigint] NULL,
  [SupplierCurrency] [varchar](50) NULL,
  [SupplierROE] [float] NULL,
  [ClientCurrency] [varchar](50) NULL,
  [ClientROE] [float] NULL,
  [SalesOrderDocID] [bigint] NULL,
  [InvoiceDocID] [bigint] NULL,
  [DispatchNoteDocID] [bigint] NULL,
  [PurchaseOrderDocID] [bigint] NULL,
  [SupplierInvoiceDocID] [bigint] NULL,
  [GoodsReceivedNoteDocID] [bigint] NULL,
  [BaseDocNo] [bigint] NULL,
  CONSTRAINT [PK_DOCUMENT_MASTER] PRIMARY KEY CLUSTERED ([DocID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_DOCUMENT_MASTER_BaseDocID]
  ON [dbo].[INTER_DIV_DOCUMENT_MASTER] ([BaseDocID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_DOCUMENT_MASTER_BaseDocType]
  ON [dbo].[INTER_DIV_DOCUMENT_MASTER] ([BaseDocType])
  ON [PRIMARY]
GO

CREATE INDEX [IX_DOCUMENT_MASTER_DocID]
  ON [dbo].[INTER_DIV_DOCUMENT_MASTER] ([DocID])
  ON [PRIMARY]
GO