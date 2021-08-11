CREATE TABLE [dbo].[Assign] (
  [AssignID] [int] IDENTITY NOT FOR REPLICATION,
  [SPersonID] [int] NULL,
  [CampaignID] [int] NULL,
  CONSTRAINT [assID] PRIMARY KEY NONCLUSTERED ([AssignID])
)
ON [PRIMARY]
GO