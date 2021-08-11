CREATE TABLE [dbo].[AccAMORTDETAIL] (
  [AmortDetailID] [bigint] IDENTITY,
  [AmortID] [bigint] NULL,
  [SchedDate] [datetime] NULL,
  [MonthlyPayment] [float] NULL,
  [InterestRate] [float] NULL,
  [InterestPortion] [float] NULL,
  [PrincipalPortion] [float] NULL,
  [Balance] [float] NULL,
  [InvoiceLineID] [bigint] NULL,
  [InvoiceDocID] [bigint] NULL,
  CONSTRAINT [PK_AccAMORTDETAILS] PRIMARY KEY CLUSTERED ([AmortDetailID])
)
ON [PRIMARY]
GO