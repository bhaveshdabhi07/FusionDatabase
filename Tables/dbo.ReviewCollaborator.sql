CREATE TABLE [dbo].[ReviewCollaborator] (
  [ReviewMemberID] [int] IDENTITY,
  [ReviewID] [int] NULL,
  [StaffID] [int] NULL,
  [Weight] [float] NULL,
  CONSTRAINT [PK_ReviewCollaborator] PRIMARY KEY CLUSTERED ([ReviewMemberID])
)
ON [PRIMARY]
GO