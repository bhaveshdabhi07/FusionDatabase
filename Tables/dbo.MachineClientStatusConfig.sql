CREATE TABLE [dbo].[MachineClientStatusConfig] (
  [ClientStatusID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [StatusID] [int] NULL,
  CONSTRAINT [PK_MachineClientStatusConfig] PRIMARY KEY CLUSTERED ([ClientStatusID])
)
ON [PRIMARY]
GO