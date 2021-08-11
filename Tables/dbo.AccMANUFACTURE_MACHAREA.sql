CREATE TABLE [dbo].[AccMANUFACTURE_MACHAREA] (
  [MachineAreaID] [int] IDENTITY NOT FOR REPLICATION,
  [Descr] [varchar](100) NULL,
  [AvailableFrom] [datetime] NULL,
  [AvailableTo] [datetime] NULL,
  [ShutDownTime] [int] NULL,
  [Deleted] [bit] NULL,
  [QtyPerMinute] [float] NULL,
  CONSTRAINT [PK_AccMANUFACTURE_MACHAREA] PRIMARY KEY CLUSTERED ([MachineAreaID])
)
ON [PRIMARY]
GO