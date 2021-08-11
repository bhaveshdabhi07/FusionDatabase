CREATE TABLE [dbo].[ProjectMachine] (
  [ProjectMachineID] [int] IDENTITY,
  [ProjectID] [int] NULL,
  [MachineID] [int] NULL,
  PRIMARY KEY CLUSTERED ([ProjectMachineID])
)
ON [PRIMARY]
GO