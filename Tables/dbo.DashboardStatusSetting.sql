CREATE TABLE [dbo].[DashboardStatusSetting] (
  [Id] [int] IDENTITY,
  [Page] [nvarchar](500) NULL,
  [Label] [nvarchar](500) NULL,
  [Title] [nvarchar](500) NULL,
  [Statuses] [nvarchar](max) NULL,
  CONSTRAINT [PK_DashboardStatusSetting] PRIMARY KEY CLUSTERED ([Id])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO