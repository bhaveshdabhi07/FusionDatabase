CREATE TABLE [dbo].[AccPayrollReportCode] (
  [PayrollReportCodeID] [int] IDENTITY,
  [DivisionID] [int] NULL,
  [Code] [int] NULL,
  [CodeDescription] [varchar](4000) NULL,
  [SettingValue] [varchar](2000) NULL,
  [IsDisabled] [bit] NULL,
  CONSTRAINT [PK_AccPayrollReportCode] PRIMARY KEY CLUSTERED ([PayrollReportCodeID])
)
ON [PRIMARY]
GO