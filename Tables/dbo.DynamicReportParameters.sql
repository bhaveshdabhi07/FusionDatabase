CREATE TABLE [dbo].[DynamicReportParameters] (
  [ReportParameterId] [int] NOT NULL,
  [ReportId] [int] NULL,
  [ParamName] [varchar](150) NULL,
  [ParamDataType] [nvarchar](30) NULL,
  [DefaultValue] [nvarchar](255) NULL,
  [AllowOverride] [bit] NULL,
  [Visible] [bit] NULL,
  [Description] [varchar](255) NULL,
  [ParamLookupSQL] [nvarchar](max) NULL,
  [MultiSelect] [bit] NULL,
  CONSTRAINT [PK_DynamicReportParameters] PRIMARY KEY CLUSTERED ([ReportParameterId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[DynamicReportParameters]
  ADD CONSTRAINT [FK_Dynamic_Report_Parameter_ReportID] FOREIGN KEY ([ReportId]) REFERENCES [dbo].[DynamicReports] ([ReportID]) ON DELETE CASCADE ON UPDATE CASCADE
GO