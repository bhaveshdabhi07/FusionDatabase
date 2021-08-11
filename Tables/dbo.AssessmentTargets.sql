CREATE TABLE [dbo].[AssessmentTargets] (
  [objectiveId] [int] NOT NULL,
  [assessmentId] [int] NULL,
  [objective] [text] NULL,
  [category] [varchar](50) NULL,
  [Selected] [bit] NULL,
  [UserAchieved] [varchar](15) NULL,
  [ReviewerAccepted] [bit] NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO