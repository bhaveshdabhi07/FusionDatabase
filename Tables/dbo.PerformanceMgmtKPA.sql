CREATE TABLE [dbo].[PerformanceMgmtKPA] (
  [KPAID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [ContractFrom] [int] NULL,
  [ContractTo] [int] NULL,
  [InterimFrom] [int] NULL,
  [InterimTo] [int] NULL,
  [FinalFrom] [int] NULL,
  [FinalTo] [int] NULL,
  CONSTRAINT [PK_PerformanceMgmtKPA] PRIMARY KEY CLUSTERED ([KPAID])
)
ON [PRIMARY]
GO