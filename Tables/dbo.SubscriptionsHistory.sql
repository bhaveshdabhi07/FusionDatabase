CREATE TABLE [dbo].[SubscriptionsHistory] (
  [SubscriptionHistoryID] [int] IDENTITY,
  [SubscriptionID] [int] NULL,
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
  [DateModified] [datetime] NULL,
  [ModifiedByID] [int] NULL,
  [CreatedByID] [int] NULL,
  [DateCreated] [datetime] NULL,
  CONSTRAINT [PK_SubscriptionsHistory] PRIMARY KEY CLUSTERED ([SubscriptionHistoryID])
)
ON [PRIMARY]
GO