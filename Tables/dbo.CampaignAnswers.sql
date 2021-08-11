CREATE TABLE [dbo].[CampaignAnswers] (
  [CampaignAnswerID] [int] IDENTITY NOT FOR REPLICATION,
  [EntitycontactID] [int] NULL,
  [CampaignID] [int] NULL,
  [QdataID] [int] NULL,
  [AdataID] [int] NULL,
  [TextBox] [varchar](50) NULL
)
ON [PRIMARY]
GO