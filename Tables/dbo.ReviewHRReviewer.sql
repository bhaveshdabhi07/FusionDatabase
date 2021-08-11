CREATE TABLE [dbo].[ReviewHRReviewer] (
  [ReviewHRReviewerID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [ReviewerID] [int] NULL,
  CONSTRAINT [PK_ReviewHRReviewer] PRIMARY KEY CLUSTERED ([ReviewHRReviewerID])
)
ON [PRIMARY]
GO