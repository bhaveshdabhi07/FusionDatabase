CREATE TABLE [dbo].[CustomReports] (
  [ReportID] [int] IDENTITY,
  [ReportName] [varchar](500) NULL,
  [Page] [varchar](500) NULL,
  [IsVisible] [bit] NULL,
  [UserLevelID] [int] NULL,
  [URL] [varchar](max) NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO