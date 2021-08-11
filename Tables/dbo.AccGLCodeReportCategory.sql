CREATE TABLE [dbo].[AccGLCodeReportCategory] (
  [GLCodeReportCategoryID] [bigint] IDENTITY,
  [GLCodeID] [bigint] NULL,
  [GLReportCategoryID] [bigint] NULL,
  CONSTRAINT [PK_AccGLCodeReportCategory] PRIMARY KEY CLUSTERED ([GLCodeReportCategoryID])
)
ON [PRIMARY]
GO