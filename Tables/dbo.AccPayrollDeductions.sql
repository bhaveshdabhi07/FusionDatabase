CREATE TABLE [dbo].[AccPayrollDeductions] (
  [DeductionID] [bigint] IDENTITY,
  [DocID] [bigint] NULL,
  [StockID] [int] NULL,
  [Amount] [money] NULL,
  [IsEmployerDeduction] [bit] NULL,
  [ProjectID] [int] NULL,
  [Exclude] [bit] NULL,
  CONSTRAINT [PK_AccPayrollDeductions] PRIMARY KEY CLUSTERED ([DeductionID])
)
ON [PRIMARY]
GO