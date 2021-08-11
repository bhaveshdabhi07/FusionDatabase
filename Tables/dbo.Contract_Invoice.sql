CREATE TABLE [dbo].[Contract_Invoice] (
  [Contract_InvoiceID] [bigint] IDENTITY,
  [LineID] [int] NULL,
  [FromDate] [datetime] NULL,
  [ToDate] [datetime] NULL,
  [InvoiceDocID] [bigint] NULL
)
ON [PRIMARY]
GO