CREATE TABLE [dbo].[SHIPPING_MANIFEST] (
  [ShippingManifestID] [bigint] IDENTITY,
  [ShippingDate] [datetime] NULL,
  [OriginalETA] [datetime] NULL,
  [CurrentETA] [datetime] NULL,
  [ContentsValue] [money] NULL,
  [InsurableValue] [money] NULL,
  [Currency] [varchar](50) NULL,
  [ROE] [float] NULL,
  [StatusID] [int] NULL,
  [IsComplete] [bit] NULL,
  [Notes] [varchar](6000) NULL,
  [MRNNumber] [varchar](255) NULL,
  [LRNNumber] [varchar](255) NULL,
  [BLNumber] [varchar](255) NULL,
  [WeightOfContents] [float] NULL,
  [VesselName] [varchar](255) NULL,
  [OriginPort] [varchar](255) NULL,
  [DesitinationPort] [varchar](255) NULL,
  [ShippingTermsID] [int] NULL,
  [ExpectedShippingDate] [datetime] NULL,
  [TotalCustomsValue] [float] NULL,
  [TotalDutyValue] [float] NULL,
  [TotalDutyCertificateValue] [float] NULL,
  [DateCompleted] [datetime] NULL,
  [DivisionID] [int] NULL,
  [TotalRebateValue] [float] NULL,
  [ClearingAgentID] [int] NULL,
  [LEDGER_ADJUST_DocID] [bigint] NULL,
  [TotalTaxesValue] [float] NULL,
  [DutyInvoiceDocID] [bigint] NULL,
  [TaxesInvoiceDocID] [bigint] NULL,
  [DateCreated] [datetime] NULL,
  [CreatedBy] [int] NULL,
  CONSTRAINT [PK_SHIPPING_MANIFEST] PRIMARY KEY CLUSTERED ([ShippingManifestID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_SHIPPING_MANIFEST_ClearingAgentID]
  ON [dbo].[SHIPPING_MANIFEST] ([ClearingAgentID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[SHIPPING_MANIFEST]
  ADD CONSTRAINT [FK_SHIPPING_MANIFEST_SHIPPING_MANIFEST_ClearingAgentID] FOREIGN KEY ([ClearingAgentID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[SHIPPING_MANIFEST]
  ADD CONSTRAINT [FK_SHIPPING_MANIFEST_SHIPPING_MANIFEST_LedgerAdjustDocID] FOREIGN KEY ([LEDGER_ADJUST_DocID]) REFERENCES [dbo].[LEDGER_ADJUST_MASTER] ([DocID])
GO