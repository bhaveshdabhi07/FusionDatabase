CREATE TABLE [dbo].[AccGLCode] (
  [GLCodeID] [int] IDENTITY NOT FOR REPLICATION,
  [GLCategoryID] [int] NULL,
  [GLType] [varchar](100) NULL,
  [DivisionID] [int] NULL,
  [GLCode] [bigint] NULL,
  [GLNotes] [varchar](255) NULL,
  [IsTax] [bit] NULL,
  [ReportHeading] [varchar](255) NULL,
  [AlwaysShowOnReports] [bit] NULL,
  [IsOverhead] [bit] NULL,
  [GLCodeReportHeadingID] [int] NULL,
  [IsInActive] [bit] NOT NULL DEFAULT (0),
  CONSTRAINT [PK_AccGLCode] PRIMARY KEY CLUSTERED ([GLCodeID])
)
ON [PRIMARY]
GO