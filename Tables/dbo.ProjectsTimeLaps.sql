CREATE TABLE [dbo].[ProjectsTimeLaps] (
  [ProjectTimeLapsID] [int] IDENTITY,
  [Name] [varchar](255) NULL,
  [StartValue] [float] NULL,
  [EndValue] [float] NULL,
  [Color] [varchar](10) NULL,
  CONSTRAINT [PK_ProjectTimeLaps] PRIMARY KEY CLUSTERED ([ProjectTimeLapsID])
)
ON [PRIMARY]
GO