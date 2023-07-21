CREATE TABLE [dbo].[PowerBIReportDetail] (
  [ID] [int] IDENTITY,
  [ReportName] [varchar](255) NOT NULL CONSTRAINT [DF_PowerBIReportDetail_ReportName] DEFAULT (''),
  [WorkspaceID] [uniqueidentifier] NOT NULL CONSTRAINT [DF_PowerBIReportDetail_WorkspaceID] DEFAULT (CONVERT([uniqueidentifier],0x00)),
  [ReportID] [uniqueidentifier] NOT NULL CONSTRAINT [DF_PowerBIReportDetail_ReportID] DEFAULT (CONVERT([uniqueidentifier],0x00)),
  [DateAdded] [datetime2] NOT NULL CONSTRAINT [DF_PowerBIReportDetail_DateAdded] DEFAULT (getdate()),
  [LastModified] [datetime2] NOT NULL CONSTRAINT [DF_PowerBIReportDetail_LastModified] DEFAULT (getdate()),
  [WorkspaceName] [varchar](255) NOT NULL CONSTRAINT [DF_PowerBIReportDetail_WorkspaceName] DEFAULT (''),
  CONSTRAINT [PK_PowerBIReportDetail] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO