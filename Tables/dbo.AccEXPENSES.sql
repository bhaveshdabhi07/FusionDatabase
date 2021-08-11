CREATE TABLE [dbo].[AccEXPENSES] (
  [AccExpenseID] [int] IDENTITY NOT FOR REPLICATION,
  [StaffID] [int] NULL,
  [EntityID] [int] NULL,
  [ProjectID] [int] NULL,
  [StockID] [int] NULL,
  [Qty] [float] NULL,
  [Divisionid] [int] NULL,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [IncludeVat] [bit] NULL,
  [DateIncurred] [datetime] NULL,
  [Comments] [varchar](200) NULL,
  [PriceEx] [money] NULL,
  [isPaid] [bit] NULL,
  [TotalEx] [money] NULL,
  [TotalInc] [money] NULL,
  [TotalVAT] [money] NULL,
  [Descr] [varchar](255) NULL,
  [ExpenseClaimID] [int] NULL,
  [FromAccount] [int] NULL,
  CONSTRAINT [PK_AccEXPENSES] PRIMARY KEY CLUSTERED ([AccExpenseID])
)
ON [PRIMARY]
GO