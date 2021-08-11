CREATE TABLE [dbo].[BILLING_INCREASE] (
  [IncreaseID] [bigint] IDENTITY,
  [DocID] [int] NULL,
  [StockID] [int] NULL,
  [PriceEx] [money] NULL,
  [IncreasePerc] [float] NULL,
  [IncreaseDate] [datetime] NULL,
  [UserID] [int] NULL,
  CONSTRAINT [PK_BILLING_INCREASE] PRIMARY KEY CLUSTERED ([IncreaseID])
)
ON [PRIMARY]
GO