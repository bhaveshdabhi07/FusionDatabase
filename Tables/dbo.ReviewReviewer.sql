CREATE TABLE [dbo].[ReviewReviewer] (
  [ReviewMemberID] [int] IDENTITY,
  [ReviewID] [int] NULL,
  [StaffID] [int] NULL,
  [ReviewAreaID] [int] NULL,
  [ReviewerID] [int] NULL,
  [DateRequested] [date] NULL,
  [Weight] [float] NULL,
  CONSTRAINT [PK_ReviewReviewer] PRIMARY KEY CLUSTERED ([ReviewMemberID])
)
ON [PRIMARY]
GO