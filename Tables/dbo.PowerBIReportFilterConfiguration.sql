CREATE TABLE [dbo].[PowerBIReportFilterConfiguration] (
  [ID] [int] IDENTITY,
  [ReportID] [int] NOT NULL,
  [UserModuleId] [int] NOT NULL,
  [FilterType] [int] NOT NULL,
  [FilterJson] [varchar](max) NOT NULL,
  [Name] [varchar](250) NOT NULL,
  CONSTRAINT [PK_PowerBIReportFilterConfiguration] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[PowerBIReportFilterConfiguration]
  ADD CONSTRAINT [FK_PowerBIReportFilterConfiguration_PowerBIReportDetail] FOREIGN KEY ([ReportID]) REFERENCES [dbo].[PowerBIReportDetail] ([ID])
GO

ALTER TABLE [dbo].[PowerBIReportFilterConfiguration]
  ADD CONSTRAINT [FK_PowerBIReportFilterConfiguration_UserModule] FOREIGN KEY ([UserModuleId]) REFERENCES [dbo].[UserModule] ([UserModuleId])
GO