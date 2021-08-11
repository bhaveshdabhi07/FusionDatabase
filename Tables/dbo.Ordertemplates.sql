CREATE TABLE [dbo].[Ordertemplates] (
  [OrdertemplateID] [int] IDENTITY,
  [RiskTemplateID] [int] NULL,
  [OrderID] [int] NULL,
  CONSTRAINT [PK_Ordertemplates] PRIMARY KEY CLUSTERED ([OrdertemplateID])
)
ON [PRIMARY]
GO