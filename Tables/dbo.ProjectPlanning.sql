CREATE TABLE [dbo].[ProjectPlanning] (
  [ProjectplanID] [bigint] IDENTITY,
  [projectID] [bigint] NOT NULL,
  [modAssID] [bigint] NULL,
  [week] [int] NOT NULL,
  [value] [int] NULL,
  [staffID] [bigint] NULL,
  [ModuleID] [bigint] NULL,
  [WeekStart] [datetime] NULL,
  [RevisionID] [bigint] NULL,
  CONSTRAINT [PK_ProjectPlanning] PRIMARY KEY CLUSTERED ([ProjectplanID])
)
ON [PRIMARY]
GO