CREATE TABLE [dbo].[Dynamics_ServiceItem] (
  [ID] [int] IDENTITY,
  [ShiptoName] [varchar](500) NULL,
  [ShiptoCity] [varchar](500) NULL,
  [HoldingCompany] [varchar](500) NULL,
  [SerialNo] [varchar](500) NULL,
  [Description] [varchar](500) NULL,
  [CustomerNo] [varchar](500) NULL,
  [DealType] [varchar](500) NULL,
  [FinanceCompany] [varchar](500) NULL,
  [RentalPeriod] [varchar](500) NULL,
  [RentalEnd] [varchar](500) NULL,
  [AnnualEscalation] [varchar](500) NULL,
  [InitialRental] [varchar](500) NULL,
  [ServiceItemBlocked] [varchar](500) NULL,
  [ContractStatus] [varchar](500) NULL,
  [Company] [varchar](500) NULL,
  [RentalStart] [varchar](500) NULL,
  [ShiptoAddress] [varchar](500) NULL,
  [ShiptoAddress2] [varchar](500) NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO