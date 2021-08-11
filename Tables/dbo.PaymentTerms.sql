CREATE TABLE [dbo].[PaymentTerms] (
  [PaymentTermID] [int] IDENTITY,
  [Type] [varchar](50) NULL,
  [DocID] [int] NULL,
  [Number] [int] NULL,
  [Description] [varchar](8000) NULL,
  [AmountPerc] [int] NULL,
  [Date] [datetime] NULL,
  [Value] [money] NULL,
  [Selected] [bit] NULL
)
ON [PRIMARY]
GO