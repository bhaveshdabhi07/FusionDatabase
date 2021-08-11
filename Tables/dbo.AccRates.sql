CREATE TABLE [dbo].[AccRates] (
  [RateID] [int] IDENTITY,
  [PaymentPeriodID] [int] NULL,
  [Duration] [int] NULL,
  [Interest] [float] NULL,
  [TotalFrom] [money] NULL,
  [TotalTo] [money] NULL,
  CONSTRAINT [PK_AccRates] PRIMARY KEY CLUSTERED ([RateID])
)
ON [PRIMARY]
GO