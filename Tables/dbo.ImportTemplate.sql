CREATE TABLE [dbo].[ImportTemplate] (
  [TemplateID] [bigint] IDENTITY,
  [TemplateName] [varchar](50) NULL,
  [EntityID] [bigint] NULL,
  [DivisionID] [bigint] NULL,
  [TaxTypeID] [bigint] NULL,
  [CurrencyID] [bigint] NULL,
  [ROE] [int] NULL,
  [MatchStock] [bigint] NULL,
  [ContainerID] [bigint] NULL,
  [HandlingFeePerc] [int] NULL,
  [PriceCategoryID] [bigint] NULL
)
ON [PRIMARY]
GO