CREATE TABLE [dbo].[ProjectBilling] (
  [ProjectBillingID] [int] IDENTITY,
  [ProjectID] [bigint] NULL,
  [BillingTypeID] [int] NULL,
  PRIMARY KEY CLUSTERED ([ProjectBillingID])
)
ON [PRIMARY]
GO