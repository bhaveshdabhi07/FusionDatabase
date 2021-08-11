CREATE TABLE [dbo].[LicenceMan] (
  [LicenceManID] [int] IDENTITY NOT FOR REPLICATION,
  [Entityid] [int] NULL,
  [entitycontactid] [int] NULL,
  [Billingdate] [datetime] NULL,
  [paymenttypeid] [int] NULL,
  [Amount] [money] NULL,
  [Description] [varchar](255) NULL,
  [MonthlyAmount] [money] NULL,
  [AccountManagerID] [int] NULL,
  [Status] [varchar](10) NULL,
  [BillingFrequency] [varchar](10) NULL,
  [ProjectID] [int] NULL,
  CONSTRAINT [PK_LicenceMan] PRIMARY KEY CLUSTERED ([LicenceManID])
)
ON [PRIMARY]
GO