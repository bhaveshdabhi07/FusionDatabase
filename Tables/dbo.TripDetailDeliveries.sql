CREATE TABLE [dbo].[TripDetailDeliveries] (
  [ID] [int] IDENTITY,
  [TripID] [bigint] NULL,
  [LineID] [bigint] NULL,
  [ReceivedQTY] [float] NULL,
  [GoodStock] [float] NULL,
  [LostStock] [float] NULL,
  [DamagedStock] [float] NULL,
  [DateDelivered] [datetime] NULL,
  [ReasonID] [int] NULL,
  [AODValue] [float] NULL,
  [IsSent] [bit] NULL,
  [Comments] [varchar](8000) NULL,
  [QtyReturned] [float] NULL,
  [ReturnType] [varchar](50) NULL,
  [RedeliveryDate] [date] NULL,
  [CreditNoteLineID] [int] NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[TripDetailDeliveries]
  ADD CONSTRAINT [FK_LineID_Debtor_Detail] FOREIGN KEY ([LineID]) REFERENCES [dbo].[DEBTOR_DETAIL] ([LineID])
GO

ALTER TABLE [dbo].[TripDetailDeliveries]
  ADD CONSTRAINT [FK_TripID_TripDetails] FOREIGN KEY ([TripID]) REFERENCES [dbo].[TRIP_DETAIL] ([DocID])
GO