CREATE TABLE [dbo].[Rental] (
  [RentalID] [bigint] IDENTITY,
  [DocType] [varchar](50) NULL,
  [DocID] [bigint] NULL,
  [LineID] [bigint] NULL,
  [Qty] [float] NULL,
  [Duration] [float] NULL,
  [RentalPeriodType] [int] NOT NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [BaseCostPriceEx] [float] NULL,
  [BasePriceEx] [float] NULL,
  [DateReturned] [datetime] NULL,
  [IsReturned] [bit] NULL,
  [IsOut] [bit] NULL,
  CONSTRAINT [PK_Rental] PRIMARY KEY CLUSTERED ([RentalID])
)
ON [PRIMARY]
GO