CREATE TABLE [dbo].[CostEstimatePaymentTerm] (
  [ID] [int] IDENTITY,
  [DocID] [int] NOT NULL,
  [StartDate] [datetime] NOT NULL,
  [PaymentTermTypeID] [int] NOT NULL,
  [PaymentTermValue] [float] NOT NULL,
  CONSTRAINT [PK_QuotePayment] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO