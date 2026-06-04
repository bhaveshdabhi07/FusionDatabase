CREATE TABLE [dbo].[_ImportSagePayrollGLAdjustments] (
  [EmployeeCode] [varchar](50) NULL,
  [PayrollDate] [datetime] NULL,
  [GLCode] [varchar](50) NULL,
  [Debit] [money] NULL,
  [Credit] [money] NULL,
  [DivisionID] [int] NULL,
  [GLCodeID] [int] NULL,
  [ReportCategoryID] [int] NULL,
  [Notes] [varchar](200) NULL
)
ON [PRIMARY]
GO