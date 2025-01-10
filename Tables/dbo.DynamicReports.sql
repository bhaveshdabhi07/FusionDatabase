CREATE TABLE [dbo].[DynamicReports] (
  [ReportID] [int] IDENTITY,
  [ReportTitle] [varchar](300) NULL,
  [Disabled] [bit] NULL,
  [DisplayOrder] [int] NULL,
  [SpName] [nvarchar](150) NULL,
  [Description] [varchar](255) NULL,
  CONSTRAINT [PK_DynamicReports] PRIMARY KEY CLUSTERED ([ReportID])
)
ON [PRIMARY]
GO