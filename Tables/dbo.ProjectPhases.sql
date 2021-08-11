CREATE TABLE [dbo].[ProjectPhases] (
  [ProjectPhaseID] [bigint] IDENTITY,
  [Amount] [int] NULL,
  [Date] [datetime] NULL,
  [ProjectID] [bigint] NULL,
  [ModuleID] [bigint] NULL,
  [PhaseID] [bigint] NULL
)
ON [PRIMARY]
GO