CREATE TABLE [dbo].[RateConfigurator_Master] (
  [RateConfiguratorID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [TemplateName] [varchar](500) NULL,
  [DateCreated] [datetime] NULL,
  [DateModified] [datetime] NULL,
  [CreatedbyID] [int] NULL,
  [ModifiedbyID] [int] NULL,
  [IsTemplate] [int] NULL,
  [ValidFrom] [datetime] NULL,
  [ValidTo] [datetime] NULL,
  CONSTRAINT [PK_RateConfigurator_Master] PRIMARY KEY CLUSTERED ([RateConfiguratorID])
)
ON [PRIMARY]
GO