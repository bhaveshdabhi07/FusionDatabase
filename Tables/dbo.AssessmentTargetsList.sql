CREATE TABLE [dbo].[AssessmentTargetsList] (
  [AssessmentObjectiveListID] [int] IDENTITY NOT FOR REPLICATION,
  [objectiveid] [int] NULL,
  [objective] [varchar](500) NULL,
  CONSTRAINT [PK_AssessmentTargetsList] PRIMARY KEY CLUSTERED ([AssessmentObjectiveListID])
)
ON [PRIMARY]
GO