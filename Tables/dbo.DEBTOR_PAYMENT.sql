CREATE TABLE [dbo].[DEBTOR_PAYMENT] (
  [DEBTOR_PAYMENTID] [bigint] IDENTITY NOT FOR REPLICATION,
  [PaymentDocID] [bigint] NULL,
  [InvoiceDocID] [bigint] NULL,
  [PaymentPortion] [money] NULL,
  [EntityID] [int] NULL,
  [SettlementDiscount] [float] NULL,
  [AmountTendered] [money] NULL,
  [Change] [money] NULL,
  [OBPeriodAllocation] [varchar](10) NULL,
  CONSTRAINT [PK_DEBTOR_PAYMENT] PRIMARY KEY CLUSTERED ([DEBTOR_PAYMENTID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_DEBTOR_PAYMENT_InvoiceDocID]
  ON [dbo].[DEBTOR_PAYMENT] ([InvoiceDocID] DESC)
  ON [PRIMARY]
GO

CREATE INDEX [IX_DEBTOR_PAYMENT_PaymentDocID]
  ON [dbo].[DEBTOR_PAYMENT] ([PaymentDocID] DESC)
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[DEBTOR_PAYMENT]
  ADD CONSTRAINT [FK_DEBTOR_PAYMENT_PAYMENTDOC] FOREIGN KEY ([PaymentDocID]) REFERENCES [dbo].[DEBTOR_MASTER] ([DocID])
GO