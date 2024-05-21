CREATE TABLE [dbo].[QuotePayment] (
  [QuotePaymentID] [int] IDENTITY,
  [QuoteID] [int] NOT NULL,
  [StartDate] [datetime] NOT NULL,
  [QuotePaymentTypeID] [int] NULL,
  [PaymentTypeValue] [float] NULL,
  CONSTRAINT [PK_QuotePayment] PRIMARY KEY CLUSTERED ([QuotePaymentID])
)
ON [PRIMARY]
GO