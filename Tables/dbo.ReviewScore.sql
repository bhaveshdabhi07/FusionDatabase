CREATE TABLE [dbo].[ReviewScore] (
  [ReviewScoreID] [int] IDENTITY,
  [Rate] [nvarchar](50) NULL,
  [Ratescore] [nvarchar](250) NULL,
  [ReviewID] [int] NULL,
  [ReviewDetailID] [int] NULL,
  [RateText] [varchar](5000) NULL,
  CONSTRAINT [PK_ReviewScore] PRIMARY KEY CLUSTERED ([ReviewScoreID])
)
ON [PRIMARY]
GO