CREATE TABLE [dbo].[BillingTable] (
  [BillingTableID] [int] IDENTITY,
  [RiskAssessmentID] [int] NULL,
  [BillTemplateID] [int] NULL,
  [Fee] [money] NULL,
  [NegotiatedFee] [money] NULL,
  [ByUserID] [int] NULL,
  [Description] [varchar](3000) NULL,
  [BillingItemID] [int] NULL,
  CONSTRAINT [PK_BillingTable] PRIMARY KEY CLUSTERED ([BillingTableID])
)
ON [PRIMARY]
GO