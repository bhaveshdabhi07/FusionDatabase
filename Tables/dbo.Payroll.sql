CREATE TABLE [dbo].[Payroll] (
  [PayID] [int] IDENTITY NOT FOR REPLICATION,
  [Month] [datetime] NULL,
  [Firstname] [varchar](50) NULL,
  [TotalSalary] [money] NULL,
  [Deductions] [money] NULL,
  [Netpay] [money] NULL,
  [staffid] [int] NULL,
  [MonthFrom] [datetime] NULL,
  [MonthTO] [datetime] NULL,
  [ROE] [float] NULL,
  [Currency] [varchar](50) NULL
)
ON [PRIMARY]
GO