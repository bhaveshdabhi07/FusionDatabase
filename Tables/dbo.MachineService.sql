CREATE TABLE [dbo].[MachineService] (
  [ServiceID] [int] IDENTITY,
  [MachineID] [int] NULL,
  [MonthID] [int] NULL,
  CONSTRAINT [PK_MachineService] PRIMARY KEY CLUSTERED ([ServiceID])
)
ON [PRIMARY]
GO