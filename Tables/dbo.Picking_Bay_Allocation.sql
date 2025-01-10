CREATE TABLE [dbo].[Picking_Bay_Allocation] (
  [Picking_Bay_AllocationID] [int] IDENTITY,
  [DocID] [int] NULL,
  [BinID] [int] NULL,
  CONSTRAINT [pk_Picking_Bay_AllocationID] PRIMARY KEY CLUSTERED ([Picking_Bay_AllocationID])
)
ON [PRIMARY]
GO