CREATE TABLE [dbo].[EntityDeliveryDates] (
  [DeliveryDateID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [Day] [varchar](50) NULL,
  [TimeFrom] [time] NULL,
  [TimeTo] [time] NULL,
  CONSTRAINT [PK_EntityDeliveryDates] PRIMARY KEY CLUSTERED ([DeliveryDateID])
)
ON [PRIMARY]
GO