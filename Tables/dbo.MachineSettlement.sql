CREATE TABLE [dbo].[MachineSettlement] (
  [SettlementID] [int] IDENTITY,
  [MonthPeriod] [int] NULL,
  [PaymentAmount] [float] NULL,
  [MachineID] [int] NULL,
  [UserID] [int] NULL,
  PRIMARY KEY CLUSTERED ([SettlementID])
)
ON [PRIMARY]
GO