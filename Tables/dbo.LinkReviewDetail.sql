CREATE TABLE [dbo].[LinkReviewDetail] (
  [LinkReviewID] [int] IDENTITY,
  [ReviewStaffID] [int] NULL,
  [ReviewID] [int] NULL,
  CONSTRAINT [PK_LinkReviewDetail] PRIMARY KEY CLUSTERED ([LinkReviewID])
)
ON [PRIMARY]
GO