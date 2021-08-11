CREATE TABLE [dbo].[CreditorPayment] (
  [CreditorPaymentID] [int] IDENTITY NOT FOR REPLICATION,
  [InvNo] [int] NULL,
  [PayDate] [datetime] NULL,
  [PayAmtEx] [money] NULL,
  [PayAmtIncl] [money] NULL,
  [PayAmtVat] [money] NULL,
  [Reference] [varchar](100) NULL,
  CONSTRAINT [PK_CreditorPayment] PRIMARY KEY CLUSTERED ([CreditorPaymentID])
)
ON [PRIMARY]
GO