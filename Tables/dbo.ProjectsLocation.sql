CREATE TABLE [dbo].[ProjectsLocation] (
  [ProjectsLocationID] [int] IDENTITY,
  [ProjectID] [int] NULL,
  [UserID] [int] NULL,
  [Status] [nvarchar](10) NULL,
  [CreatedOn] [datetime] NULL,
  CONSTRAINT [PK_ProjectsLocation] PRIMARY KEY CLUSTERED ([ProjectsLocationID])
)
ON [PRIMARY]
GO