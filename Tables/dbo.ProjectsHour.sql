CREATE TABLE [dbo].[ProjectsHour] (
  [ProjectHourID] [int] IDENTITY,
  [ProjectID] [int] NULL,
  [Name] [varchar](255) NULL,
  [StartValue] [float] NULL,
  [EndValue] [float] NULL,
  [Color] [varchar](10) NULL,
  CONSTRAINT [PK_ProjectHour] PRIMARY KEY CLUSTERED ([ProjectHourID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[ProjectsHour]
  ADD CONSTRAINT [FK_ProjectHour_ProjectHour] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO