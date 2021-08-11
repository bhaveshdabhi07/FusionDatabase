CREATE TABLE [dbo].[JobMachine] (
  [JobMachineID] [int] IDENTITY,
  [JOBID] [int] NULL,
  [MachineID] [int] NULL,
  [EntityID] [int] NULL,
  [Contract] [char](1) NULL,
  [Complete] [char](1) NULL,
  CONSTRAINT [PK_JobMachine] PRIMARY KEY CLUSTERED ([JobMachineID])
)
ON [PRIMARY]
GO