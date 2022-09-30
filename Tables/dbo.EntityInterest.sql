CREATE TABLE [dbo].[EntityInterest] (
  [EntityInterestID] [bigint] IDENTITY,
  [EntityID] [int] NULL,
  [DivisionID] [int] NULL,
  [InerestRate] [float] NULL,
  [DaysOverdue] [int] NULL,
  [GracePeriod] [int] NULL,
  CONSTRAINT [PK__EntityIn__3214EC079F14720B] PRIMARY KEY CLUSTERED ([EntityInterestID])
)
ON [PRIMARY]
GO