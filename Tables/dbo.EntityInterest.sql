CREATE TABLE [dbo].[EntityInterest] (
  [Id] [bigint] IDENTITY,
  [EntityID] [int] NULL,
  [DivisionID] [int] NULL,
  [InerestRate] [float] NULL,
  [OverDueDay] [int] NULL,
  PRIMARY KEY CLUSTERED ([Id])
)
ON [PRIMARY]
GO