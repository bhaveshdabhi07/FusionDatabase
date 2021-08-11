CREATE TABLE [dbo].[Hosting] (
  [HostID] [int] IDENTITY,
  [PayStart] [datetime] NULL,
  [ProductID] [int] NULL,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [HostingTypeID] [int] NULL,
  [PaymentTypeID] [int] NULL,
  [Description] [varchar](255) NULL,
  [Amount] [int] NULL,
  [DateStart] [datetime] NULL,
  [PayableBy] [datetime] NULL,
  PRIMARY KEY CLUSTERED ([HostID])
)
ON [PRIMARY]
GO