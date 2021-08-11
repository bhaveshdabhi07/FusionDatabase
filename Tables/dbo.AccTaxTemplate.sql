CREATE TABLE [dbo].[AccTaxTemplate] (
  [TaxTemplateID] [int] IDENTITY,
  [DateCreated] [datetime] NULL,
  [ValidFrom] [datetime] NULL,
  [ValidTo] [datetime] NULL,
  [CreatedByID] [int] NULL,
  [StockID] [int] NULL,
  [DivisionID] [int] NULL,
  CONSTRAINT [PK_AccTaxTemplate] PRIMARY KEY CLUSTERED ([TaxTemplateID])
)
ON [PRIMARY]
GO