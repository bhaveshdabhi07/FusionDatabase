CREATE TABLE [dbo].[EntityDocumentLink] (
  [ID] [int] IDENTITY,
  [EntityDocumentID] [int] NOT NULL,
  [LinkEntityDocumentID] [int] NULL,
  [DebtorMasterID] [bigint] NULL,
  [DebtorDetailID] [bigint] NULL,
  [CreditorMasterID] [bigint] NULL,
  [CreditorDetailID] [bigint] NULL,
  [CostEstimateMasterID] [bigint] NULL,
  [CostEstimateDetailID] [bigint] NULL,
  [AccAssetID] [int] NULL,
  [AccStockID] [bigint] NULL,
  [JobChecklistID] [int] NULL,
  [StaffID] [int] NULL,
  [RiskRegisterID] [int] NULL,
  [MachineDetailsImageID] [int] NULL,
  [AccAssetImageID] [int] NULL,
  [MaterialLineID] [bigint] NULL,
  [MaintenanceID] [int] NULL,
  [ExpenditureMasterID] [bigint] NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[EntityDocumentLink]
  ADD CONSTRAINT [FK_EntityDocumentGroup_EntityDocument] FOREIGN KEY ([EntityDocumentID]) REFERENCES [dbo].[EntityDocument] ([EntityDocumentID])
GO

ALTER TABLE [dbo].[EntityDocumentLink]
  ADD CONSTRAINT [FK_EntityDocumentGroup_EntityDocument2] FOREIGN KEY ([LinkEntityDocumentID]) REFERENCES [dbo].[EntityDocument] ([EntityDocumentID])
GO

ALTER TABLE [dbo].[EntityDocumentLink]
  ADD CONSTRAINT [FK_EntityDocumentID_CostEstimateDetailID] FOREIGN KEY ([CostEstimateDetailID]) REFERENCES [dbo].[COST_ESTIMATE_DETAIL] ([LineID])
GO

ALTER TABLE [dbo].[EntityDocumentLink]
  ADD CONSTRAINT [FK_EntityDocumentID_CostEstimateMasterID] FOREIGN KEY ([CostEstimateMasterID]) REFERENCES [dbo].[COST_ESTIMATE_MASTER] ([DocID])
GO

ALTER TABLE [dbo].[EntityDocumentLink]
  ADD CONSTRAINT [FK_EntityDocumentID_CreditorDetailID] FOREIGN KEY ([CreditorDetailID]) REFERENCES [dbo].[CREDITOR_DETAIL] ([LineID])
GO

ALTER TABLE [dbo].[EntityDocumentLink]
  ADD CONSTRAINT [FK_EntityDocumentID_CreditorMasterID] FOREIGN KEY ([CreditorMasterID]) REFERENCES [dbo].[CREDITOR_MASTER] ([DocID])
GO

ALTER TABLE [dbo].[EntityDocumentLink]
  ADD CONSTRAINT [FK_EntityDocumentID_DebtorDetailID] FOREIGN KEY ([DebtorDetailID]) REFERENCES [dbo].[DEBTOR_DETAIL] ([LineID])
GO

ALTER TABLE [dbo].[EntityDocumentLink]
  ADD CONSTRAINT [FK_EntityDocumentID_DebtorMasterID] FOREIGN KEY ([DebtorMasterID]) REFERENCES [dbo].[DEBTOR_MASTER] ([DocID])
GO

ALTER TABLE [dbo].[EntityDocumentLink]
  ADD CONSTRAINT [FK_EntityDocumentLink_AccASSET] FOREIGN KEY ([AccAssetID]) REFERENCES [dbo].[AccASSET] ([AssetID])
GO

ALTER TABLE [dbo].[EntityDocumentLink]
  ADD CONSTRAINT [FK_EntityDocumentLink_AccAssetImageID] FOREIGN KEY ([AccAssetImageID]) REFERENCES [dbo].[AccASSET] ([AssetID])
GO

ALTER TABLE [dbo].[EntityDocumentLink]
  ADD CONSTRAINT [FK_EntityDocumentLink_AccMANUFACTURE_MATERIALS] FOREIGN KEY ([MaterialLineID]) REFERENCES [dbo].[AccMANUFACTURE_MATERIALS] ([LineID])
GO

ALTER TABLE [dbo].[EntityDocumentLink]
  ADD CONSTRAINT [FK_EntityDocumentLink_AccStock] FOREIGN KEY ([AccStockID]) REFERENCES [dbo].[AccStock] ([StockID])
GO

ALTER TABLE [dbo].[EntityDocumentLink]
  ADD CONSTRAINT [FK_EntityDocumentLink_EXPENDITURE_MASTER] FOREIGN KEY ([ExpenditureMasterID]) REFERENCES [dbo].[EXPENDITURE_MASTER] ([DocID])
GO

ALTER TABLE [dbo].[EntityDocumentLink]
  ADD CONSTRAINT [FK_EntityDocumentLink_FleetDriverID] FOREIGN KEY ([StaffID]) REFERENCES [dbo].[Staff] ([StaffID])
GO

ALTER TABLE [dbo].[EntityDocumentLink]
  ADD CONSTRAINT [FK_EntityDocumentLink_JobChecklist] FOREIGN KEY ([JobChecklistID]) REFERENCES [dbo].[JobChecklist] ([JobChecklistID])
GO

ALTER TABLE [dbo].[EntityDocumentLink]
  ADD CONSTRAINT [FK_EntityDocumentLink_MachineDetailsImageID] FOREIGN KEY ([MachineDetailsImageID]) REFERENCES [dbo].[MachineDetails] ([MachineConfigID])
GO

ALTER TABLE [dbo].[EntityDocumentLink]
  ADD CONSTRAINT [FK_EntityDocumentLink_Maintenance] FOREIGN KEY ([MaintenanceID]) REFERENCES [dbo].[Maintenance] ([MaintenanceID])
GO

ALTER TABLE [dbo].[EntityDocumentLink]
  ADD CONSTRAINT [FK_EntityDocumentLink_RiskRegister] FOREIGN KEY ([RiskRegisterID]) REFERENCES [dbo].[RiskRegister] ([RiskRegisterID])
GO