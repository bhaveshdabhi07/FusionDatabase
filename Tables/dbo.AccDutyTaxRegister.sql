CREATE TABLE [dbo].[AccDutyTaxRegister] (
  [DutyTaxRegisterID] [bigint] IDENTITY,
  [CostPriceExFromCustoms] [float] NULL,
  [Qty] [float] NULL,
  [LandedWeight] [float] NULL,
  [ShippingContainerID] [bigint] NULL,
  [ClearingAgentID] [int] NULL,
  [ProcedureID] [int] NULL,
  [DutyTaxID] [bigint] NULL,
  [DocID] [bigint] NULL,
  [DocType] [varchar](500) NULL,
  [LineID] [bigint] NULL,
  [StockID] [bigint] NULL,
  [DutyRate] [float] NULL,
  [DutyValue] [float] NULL,
  [TaxValue] [float] NULL,
  CONSTRAINT [PK_AccDutyTaxRegister] PRIMARY KEY CLUSTERED ([DutyTaxRegisterID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_AccDutyTaxRegister_DutyTaxID]
  ON [dbo].[AccDutyTaxRegister] ([DutyTaxID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_AccDutyTaxRegister_StockID]
  ON [dbo].[AccDutyTaxRegister] ([StockID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccDutyTaxRegister]
  ADD CONSTRAINT [FK_AccDutyTaxRegister_AccDutyTax] FOREIGN KEY ([DutyTaxID]) REFERENCES [dbo].[AccDutyTax] ([DutyTaxID])
GO

ALTER TABLE [dbo].[AccDutyTaxRegister]
  ADD CONSTRAINT [FK_AccDutyTaxRegister_AccStock] FOREIGN KEY ([StockID]) REFERENCES [dbo].[AccStock] ([StockID])
GO

ALTER TABLE [dbo].[AccDutyTaxRegister]
  ADD CONSTRAINT [FK_AccDutyTaxRegister_ClearingAgent] FOREIGN KEY ([ClearingAgentID]) REFERENCES [dbo].[Entity] ([EntityID])
GO