CREATE TABLE [dbo].[DeliverySchedule] (
  [DelScheduleID] [int] IDENTITY,
  [DocID] [int] NULL,
  [WarehouseID] [int] NULL,
  [DeliveryDate] [datetime] NULL,
  [VehicleNoID] [int] NULL,
  [POD] [int] NULL,
  [isReturn] [int] NULL,
  [Comments] [varchar](8000) NULL,
  [isBatched] [int] NULL,
  [DateReceived] [datetime] NULL,
  [tonnageValueID] [int] NULL,
  [ConAmount] [int] NULL,
  CONSTRAINT [PK_DeliverySchedule] PRIMARY KEY CLUSTERED ([DelScheduleID])
)
ON [PRIMARY]
GO