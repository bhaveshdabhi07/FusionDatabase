CREATE TABLE [dbo].[Subscriptions] (
  [SubscriptionID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [ReaderTypeID] [int] NULL,
  [isBackOrder] [bit] NULL,
  [BackOrderDate] [datetime] NULL,
  [BackOrderQTY] [int] NULL,
  [DeliveryMethodID] [int] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [SubStatusID] [int] NULL,
  [NumCopies] [int] NULL,
  [DeliveryAreaID] [int] NULL,
  [CountryID] [int] NULL,
  [PublisherID] [int] NULL,
  [PaymentTypeID] [int] NULL,
  [Rate] [money] NULL,
  [CreatedByID] [int] NULL,
  [DateCreated] [datetime] NULL,
  [PreferredRoute] [varchar](50) NULL,
  [Stacopies] [int] NULL,
  CONSTRAINT [PK_Subscriptions] PRIMARY KEY CLUSTERED ([SubscriptionID])
)
ON [PRIMARY]
GO