CREATE TABLE [dbo].[BilligTable] (
  [BillingTableID] [int] IDENTITY,
  [RiskAssessmentID] [int] NULL,
  [BillTemplateID] [int] NULL,
  [BaseFee] [money] NULL,
  [NegotiatedBaseFee] [money] NULL,
  [UserID] [int] NULL
)
ON [PRIMARY]
GO