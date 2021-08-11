CREATE TABLE [dbo].[ClientBatch] (
  [ClientBatchID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityContactID] [int] NULL,
  [CampaignID] [int] NULL,
  [Completed] [tinyint] NULL,
  [ProdGroupID] [int] NULL,
  [StaffID] [int] NULL,
  CONSTRAINT [clientbID] PRIMARY KEY NONCLUSTERED ([ClientBatchID])
)
ON [PRIMARY]
GO