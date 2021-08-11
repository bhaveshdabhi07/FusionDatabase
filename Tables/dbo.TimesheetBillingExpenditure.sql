CREATE TABLE [dbo].[TimesheetBillingExpenditure] (
  [TimesheetBillingExpenditureID] [bigint] IDENTITY,
  [ExpenditureLineID] [int] NULL,
  [InvoiceLineID] [int] NULL,
  [BillingStatusID] [int] NULL,
  CONSTRAINT [PK_TimesheetBillingExpenditure] PRIMARY KEY CLUSTERED ([TimesheetBillingExpenditureID])
)
ON [PRIMARY]
GO