CREATE TABLE [dbo].[PerformanceMgmtRatings] (
  [PerformanceRatingID] [int] IDENTITY,
  [ContractID] [int] NULL,
  [NavID] [int] NULL,
  [RatingId] [int] NULL,
  [ApproverRatingId] [int] NULL,
  CONSTRAINT [PK_PerformanceMgmtRatings] PRIMARY KEY CLUSTERED ([PerformanceRatingID])
)
ON [PRIMARY]
GO