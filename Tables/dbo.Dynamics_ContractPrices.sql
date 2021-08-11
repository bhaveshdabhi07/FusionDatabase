CREATE TABLE [dbo].[Dynamics_ContractPrices] (
  [ID] [int] IDENTITY,
  [Meter Code] [varchar](500) NULL,
  [Clicks] [varchar](500) NULL,
  [Unit Price] [varchar](500) NULL,
  [Inter Company Split] [varchar](500) NULL,
  [Company] [varchar](500) NULL,
  [Customer No_] [varchar](500) NULL,
  [Contract No_] [varchar](500) NULL,
  [Serial no_] [varchar](500) NULL,
  [Description] [varchar](500) NULL,
  [Billing Type] [varchar](500) NULL
)
ON [PRIMARY]
GO