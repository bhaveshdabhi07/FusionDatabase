CREATE TABLE [dbo].[UserReport] (
  [UserReportID] [int] IDENTITY,
  [Name] [nvarchar](100) NULL,
  [Type] [nvarchar](100) NULL,
  CONSTRAINT [PK_UserReport_1] PRIMARY KEY CLUSTERED ([UserReportID])
)
ON [PRIMARY]
GO