CREATE TABLE [dbo].[AssessmentObjectiveList] (
  [AssessmentObjectiveListID] [int] IDENTITY NOT FOR REPLICATION,
  [objectiveid] [int] NULL,
  [objective] [varchar](500) NULL,
  CONSTRAINT [PK_AssessmentObjectiveList] PRIMARY KEY CLUSTERED ([AssessmentObjectiveListID])
)
ON [PRIMARY]
GO