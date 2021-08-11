CREATE TABLE [dbo].[MachineStatus_Log] (
  [MachineStatusLogID] [int] IDENTITY,
  [MachineID] [int] NULL,
  [OldStatusID] [int] NULL,
  [StatusID] [int] NULL,
  [Date] [datetime] NULL,
  [UserID] [int] NULL,
  CONSTRAINT [PK_MachineStatus_Log] PRIMARY KEY CLUSTERED ([MachineStatusLogID])
)
ON [PRIMARY]
GO