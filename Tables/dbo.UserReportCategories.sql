CREATE TABLE [dbo].[UserReportCategories] (
  [UserReportCatID] [int] IDENTITY,
  [UserID] [int] NULL,
  [ReportCategoryID] [int] NULL,
  PRIMARY KEY CLUSTERED ([UserReportCatID])
)
ON [PRIMARY]
GO