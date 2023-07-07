CREATE TABLE [dbo].[EntityArrangement] (
  [ArrangementID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [DateFrom] [datetime] NULL,
  [DateTo] [datetime] NULL,
  [ArrangementItemID] [int] NULL,
  [GlobalFeesID] [int] NULL,
  [IsActive] [bit] NULL,
  CONSTRAINT [PK_EntityArrangement] PRIMARY KEY CLUSTERED ([ArrangementID])
)
ON [PRIMARY]
GO