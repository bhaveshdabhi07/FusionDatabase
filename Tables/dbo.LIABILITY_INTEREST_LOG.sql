CREATE TABLE [dbo].[LIABILITY_INTEREST_LOG] (
  [InterestLogID] [int] IDENTITY,
  [DocID] [bigint] NULL,
  [OldInterestRate] [float] NULL,
  [NewInterestRate] [float] NULL,
  [Date] [datetime] NULL,
  [UserID] [int] NULL,
  CONSTRAINT [PK_LIABILITY_INTEREST_LOG] PRIMARY KEY CLUSTERED ([InterestLogID])
)
ON [PRIMARY]
GO