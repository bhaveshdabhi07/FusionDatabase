CREATE TABLE [dbo].[BusMan_BaggageCostsMaster] (
  [BaggageCostID] [int] IDENTITY,
  [PassengerID] [int] NULL,
  [DateCreated] [datetime] NULL,
  [TimeCreated] [datetime] NULL,
  [CreatedBY] [int] NULL,
  [HasPaid] [bit] NULL,
  [EntityID] [int] NULL,
  [Currency] [nvarchar](max) NULL,
  [ROE] [float] NULL,
  [Tax] [float] NULL,
  [TaxTypeID] [int] NULL,
  [DivisionID] [int] NULL,
  CONSTRAINT [PK_BusMan_BaggageCostsMaster] PRIMARY KEY CLUSTERED ([BaggageCostID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO