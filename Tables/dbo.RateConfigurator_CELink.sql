CREATE TABLE [dbo].[RateConfigurator_CELink] (
  [ID] [int] IDENTITY,
  [DocID] [int] NULL,
  [LineID] [int] NULL,
  [RateConfigID] [int] NULL,
  CONSTRAINT [PK_RateConfigurator_CELink] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO