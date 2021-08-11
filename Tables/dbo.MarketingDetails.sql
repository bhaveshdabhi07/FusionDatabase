CREATE TABLE [dbo].[MarketingDetails] (
  [MarketingID] [int] IDENTITY,
  [CampaignName] [varchar](50) NULL,
  [CampaignTypeID] [int] NULL,
  [Notes] [varchar](8000) NULL,
  CONSTRAINT [PK_MarketingDetails] PRIMARY KEY CLUSTERED ([MarketingID])
)
ON [PRIMARY]
GO