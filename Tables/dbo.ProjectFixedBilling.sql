CREATE TABLE [dbo].[ProjectFixedBilling] (
  [ProjectFixedBillingID] [int] IDENTITY,
  [DateFrom] [datetime] NULL,
  [DateTo] [datetime] NULL,
  [Amount] [int] NULL,
  [ProjectID] [int] NULL,
  CONSTRAINT [PK_ProjectFixedBilling] PRIMARY KEY CLUSTERED ([ProjectFixedBillingID])
)
ON [PRIMARY]
GO