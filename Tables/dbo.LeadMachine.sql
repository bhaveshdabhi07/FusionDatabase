CREATE TABLE [dbo].[LeadMachine] (
  [LeadMachineMappingID] [int] IDENTITY,
  [LeadID] [int] NULL,
  [MachineID] [int] NULL,
  CONSTRAINT [PK_LeadMachine] PRIMARY KEY CLUSTERED ([LeadMachineMappingID])
)
ON [PRIMARY]
GO