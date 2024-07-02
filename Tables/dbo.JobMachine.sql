CREATE TABLE [dbo].[JobMachine] (
  [JobMachineID] [int] IDENTITY,
  [JOBID] [int] NULL,
  [MachineID] [int] NULL,
  [EntityID] [int] NULL,
  [Contract] [char](1) NULL,
  [Complete] [char](1) NULL,
  [JobMachineStatusID] [int] NULL,
  CONSTRAINT [PK_JobMachine] PRIMARY KEY CLUSTERED ([JobMachineID])
)
ON [PRIMARY]
GO

CREATE INDEX [FK_JobMachine_JobID]
  ON [dbo].[JobMachine] ([JOBID])
  ON [PRIMARY]
GO

CREATE INDEX [FK_JobMachine_MachineID]
  ON [dbo].[JobMachine] ([MachineID])
  ON [PRIMARY]
GO