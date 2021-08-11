CREATE TABLE [dbo].[AccMANUFACTURE_SCHEDULE] (
  [StockManufSchedID] [bigint] IDENTITY,
  [StockManufTypeID] [bigint] NULL,
  [MachineAreaID] [int] NULL,
  [SchedStartTime] [datetime] NULL,
  [SchedEndTime] [datetime] NULL,
  [OperatorStaffID] [int] NULL,
  [AssistantStaffID] [int] NULL,
  CONSTRAINT [PK_AccMANUFACTURE_SCHEDULE] PRIMARY KEY CLUSTERED ([StockManufSchedID])
)
ON [PRIMARY]
GO