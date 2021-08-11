CREATE TABLE [dbo].[ProjectStage] (
  [ProjectStageID] [bigint] IDENTITY,
  [StageID] [bigint] NULL,
  [ProjectID] [bigint] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL
)
ON [PRIMARY]
GO