CREATE TABLE [dbo].[ImportSagePayrollGLAdjustmentsExceptionReport] (
  [ImportSagePayrollGLAdjustmentsExceptionReportID] [int] IDENTITY,
  [EmployeeCode] [varchar](50) NULL,
  [PayrollDate] [datetime] NULL,
  [GLCode] [varchar](50) NULL,
  [Reason] [varchar](50) NULL,
  [ExcelRow] [int] NULL,
  [DateTimeLogged] [datetime] NULL,
  [ByUserID] [int] NULL,
  PRIMARY KEY CLUSTERED ([ImportSagePayrollGLAdjustmentsExceptionReportID])
)
ON [PRIMARY]
GO