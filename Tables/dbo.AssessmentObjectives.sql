CREATE TABLE [dbo].[AssessmentObjectives] (
  [objectiveId] [int] IDENTITY NOT FOR REPLICATION,
  [assessmentId] [int] NOT NULL,
  [objective] [text] NULL,
  [category] [varchar](50) NULL,
  [Selected] [bit] NULL,
  [UserAchieved] [varchar](15) NULL,
  [ReviewerAccepted] [bit] NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO