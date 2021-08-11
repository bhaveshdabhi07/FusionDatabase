CREATE TABLE [dbo].[Retainer] (
  [RetainerId] [int] IDENTITY,
  [Description] [varchar](255) NULL,
  [CompanyId] [int] NULL,
  [PrimaryRate] [varchar](50) NULL,
  [PrimaryRateDuration] [varchar](50) NULL,
  [SecondaryRate] [varchar](50) NULL,
  [BillingPeriod] [varchar](50) NULL,
  [DateFrom] [datetime] NULL,
  [DateTo] [datetime] NULL,
  PRIMARY KEY CLUSTERED ([RetainerId])
)
ON [PRIMARY]
GO