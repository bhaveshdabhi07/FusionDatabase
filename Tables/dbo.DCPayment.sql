CREATE TABLE [dbo].[DCPayment] (
  [DCPaymentID] [int] IDENTITY,
  [InvNo] [int] NULL,
  [PayDate] [datetime] NULL,
  [PayAmtEx] [money] NULL,
  [PayAmtIncl] [money] NULL,
  [PayAmtVat] [money] NULL,
  [Reference] [varchar](100) NULL,
  PRIMARY KEY CLUSTERED ([DCPaymentID])
)
ON [PRIMARY]
GO