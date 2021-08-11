CREATE TABLE [dbo].[ImportSageStaffExceptionReport] (
  [ImportSageStaffExceptionReport] [int] IDENTITY,
  [EmployeeNo] [varchar](50) NULL,
  [IDNo] [varchar](50) NULL,
  [PassportNo] [varchar](50) NULL,
  [FirstName] [varchar](100) NULL,
  [Surname] [varchar](100) NULL,
  [ExcelRow] [int] NULL,
  [DateTimeLogged] [datetime] NULL,
  [ByUserID] [int] NULL,
  PRIMARY KEY CLUSTERED ([ImportSageStaffExceptionReport])
)
ON [PRIMARY]
GO