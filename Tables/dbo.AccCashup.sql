CREATE TABLE [dbo].[AccCashup] (
  [CashupID] [int] IDENTITY,
  [CashupDate] [datetime] NULL,
  [Status] [int] NULL,
  [Cash] [money] NULL,
  [CreditCard] [money] NULL,
  [Disburcement] [money] NULL,
  [UserID] [int] NULL,
  [CreatedDate] [datetime] NULL,
  [CreatedByID] [int] NULL,
  [DateCompleted] [datetime] NULL,
  [CompletedByID] [int] NULL,
  [cFloat] [money] NULL,
  [EFT] [money] NULL,
  [Suppliers] [money] NULL,
  [StaffLoan] [money] NULL,
  [DivisionID] [int] NULL,
  CONSTRAINT [PK_AccCashup] PRIMARY KEY CLUSTERED ([CashupID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccCashup]
  ADD CONSTRAINT [FK_AccCashup_Lookup] FOREIGN KEY ([Status]) REFERENCES [dbo].[Lookup] ([LookupID])
GO