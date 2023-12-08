CREATE TABLE [dbo].[ExchangeRates] (
  [ExchangeRateID] [int] IDENTITY,
  [Currency] [varchar](20) NULL,
  [Rate] [float] NULL,
  [IsDefault] [bit] NULL,
  [CurrencyCode] [varchar](3) NULL,
  [CurrencyDescription] [varchar](1000) NULL,
  PRIMARY KEY CLUSTERED ([ExchangeRateID])
)
ON [PRIMARY]
GO