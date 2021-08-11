CREATE TABLE [dbo].[AccPayroll_Details] (
  [LineID] [int] IDENTITY NOT FOR REPLICATION,
  [DocID] [int] NULL,
  [StockID] [int] NULL,
  [Amount] [money] NULL,
  [isDeduction] [bit] NULL,
  [Notes] [varchar](255) NULL,
  CONSTRAINT [PK_AccPayroll_Details] PRIMARY KEY CLUSTERED ([LineID])
)
ON [PRIMARY]
GO