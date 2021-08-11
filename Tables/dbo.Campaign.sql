CREATE TABLE [dbo].[Campaign] (
  [CampaignID] [int] IDENTITY NOT FOR REPLICATION,
  [CampaignName] [varchar](50) NULL,
  [DateStart] [datetime] NULL,
  [DateEnd] [datetime] NULL,
  [UserCreatedID] [int] NULL,
  [DateCreated] [datetime] NULL,
  CONSTRAINT [CampID] PRIMARY KEY NONCLUSTERED ([CampaignID])
)
ON [PRIMARY]
GO