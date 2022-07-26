CREATE TABLE [dbo].[IsotopMovementLog] (
  [IsotopLogID] [int] IDENTITY,
  [LineID] [bigint] NULL,
  [OldLocationID] [int] NULL,
  [LocationID] [int] NULL,
  [Date] [datetime] NULL,
  [UserID] [int] NULL,
  CONSTRAINT [PK_IsotopMovementLog] PRIMARY KEY CLUSTERED ([IsotopLogID])
)
ON [PRIMARY]
GO