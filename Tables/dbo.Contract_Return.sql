CREATE TABLE [dbo].[Contract_Return] (
  [ReturnID] [int] IDENTITY,
  [LineIDS] [int] NOT NULL,
  [DateReturnedS] [datetime] NOT NULL,
  [QTYS] [float] NOT NULL,
  [QTYReturn] [float] NULL,
  [InvoiceLineID] [bigint] NULL,
  [ReturnNote] [varchar](4000) NULL,
  CONSTRAINT [PK_Contract_Return] PRIMARY KEY CLUSTERED ([ReturnID])
)
ON [PRIMARY]
GO