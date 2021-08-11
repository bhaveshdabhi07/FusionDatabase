CREATE TABLE [dbo].[AccLiquidity] (
  [LiquidityID] [bigint] IDENTITY,
  [DateCompleted] [datetime] NULL,
  [EntityID] [int] NULL,
  [JournalID] [int] NULL,
  [CashAmount] [float] NULL,
  [DivisionID] [int] NULL,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  CONSTRAINT [PK_AccLiquidity] PRIMARY KEY CLUSTERED ([LiquidityID])
)
ON [PRIMARY]
GO