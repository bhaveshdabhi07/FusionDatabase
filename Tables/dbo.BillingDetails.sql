CREATE TABLE [dbo].[BillingDetails] (
  [BillingdetailsID] [int] IDENTITY,
  [Comunication] [int] NULL,
  [Company] [varchar](50) NULL,
  [Startdate] [datetime] NULL,
  [Enddate] [datetime] NULL,
  [EntityContactID] [int] NULL,
  [EntityId] [int] NULL,
  [Billingdate] [datetime] NULL,
  [BillingFrequancy] [int] NULL,
  [Status] [int] NULL,
  PRIMARY KEY CLUSTERED ([BillingdetailsID])
)
ON [PRIMARY]
GO