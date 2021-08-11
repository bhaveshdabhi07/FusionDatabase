CREATE TABLE [dbo].[AccPayrollImportTemplate] (
  [PayrollImportTemplateID] [int] IDENTITY,
  [TemplateName] [varchar](500) NULL,
  [NoRowsToSkip] [int] NULL,
  [StaffNoColumn] [int] NULL,
  [AutoUpdateCTC] [bit] NULL,
  [EarningsColumns] [varchar](8000) NULL,
  [BenefitsColumns] [varchar](8000) NULL,
  [DeductionsColumns] [varchar](8000) NULL,
  [ContributionsColumns] [varchar](8000) NULL,
  [NegativeDeductions] [bit] NULL,
  CONSTRAINT [PK_AccPayrollImportTemplate] PRIMARY KEY CLUSTERED ([PayrollImportTemplateID])
)
ON [PRIMARY]
GO