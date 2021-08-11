CREATE TABLE [dbo].[Evidence] (
  [EvidenceID] [int] IDENTITY,
  [OutcomeID] [int] NULL,
  [LearnerID] [int] NULL,
  [CourseScheduleID] [int] NULL,
  [Evidence] [varchar](50) NULL,
  [Type] [varchar](50) NULL,
  CONSTRAINT [PK_Evidence] PRIMARY KEY CLUSTERED ([EvidenceID])
)
ON [PRIMARY]
GO