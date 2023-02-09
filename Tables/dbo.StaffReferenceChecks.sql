CREATE TABLE [dbo].[StaffReferenceChecks] (
  [ReferenceCheckID] [int] IDENTITY,
  [StaffReferenceID] [int] NULL,
  [OnboardingID] [int] NULL,
  [ReemployCandidateAgain] [int] NULL,
  [HaveAnyDisciplinaryIssues] [int] NULL,
  [Notes] [nvarchar](max) NULL,
  CONSTRAINT [PK_StaffReferenceChecks] PRIMARY KEY CLUSTERED ([ReferenceCheckID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO