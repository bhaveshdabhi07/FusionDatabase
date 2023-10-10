CREATE TABLE [dbo].[LeadContactMapping] (
  [LeadContactID] [int] IDENTITY,
  [EntityContactID] [int] NULL,
  [LeadID] [int] NULL,
  [JobID] [int] NULL,
  [MachineID] [int] NULL,
  CONSTRAINT [PK_LeadContactMapping] PRIMARY KEY CLUSTERED ([LeadContactID])
)
ON [PRIMARY]
GO