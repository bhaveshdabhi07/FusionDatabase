CREATE TABLE [dbo].[MachineMeterReading] (
  [MachineMeterReadingID] [bigint] IDENTITY,
  [MachineConfigID] [int] NULL,
  [MachineContractItemID] [bigint] NULL,
  [MeterReading] [float] NULL,
  [ReadingDate] [datetime] NULL,
  [CreatedBy] [int] NULL,
  [ModifiedBy] [int] NULL,
  [DateModified] [datetime] NULL,
  [IsInvoiced] [bit] NULL,
  [Source] [varchar](20) NULL,
  [Reasons] [varchar](500) NULL,
  [Random] [varchar](50) NULL,
  [StockID] [bigint] NULL,
  [InvoiceLineID] [bigint] NULL,
  [PriceCat] [int] NULL,
  [Pricecost] [float] NULL,
  [MachineID] [int] NULL,
  [Counter] [int] NULL,
  [MeterReadings] [int] NULL,
  [DatePosted] [datetime] NULL,
  [Posted] [bit] NULL,
  [PrevReadings] [int] NULL,
  CONSTRAINT [PK_MachineMeterReading] PRIMARY KEY CLUSTERED ([MachineMeterReadingID])
)
ON [PRIMARY]
GO