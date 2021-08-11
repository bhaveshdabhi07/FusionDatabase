CREATE TABLE [dbo].[AccMANUFACTURE_MACHMAINTENANCE] (
  [MachineAreaMaintenanceID] [int] IDENTITY,
  [MachineAreaID] [int] NULL,
  [MaintenanceDescr] [varchar](4000) NULL,
  [StartDate] [datetime] NULL,
  [RepeatEvery] [int] NULL,
  [Interval] [int] NULL,
  [MaintenanceDuration] [decimal](18, 2) NULL,
  CONSTRAINT [PK_AccMANUFACTURE_MACHMAINTENANCE] PRIMARY KEY CLUSTERED ([MachineAreaMaintenanceID])
)
ON [PRIMARY]
GO