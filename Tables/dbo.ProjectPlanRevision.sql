CREATE TABLE [dbo].[ProjectPlanRevision] (
  [revisionID] [bigint] IDENTITY,
  [revisionDescription] [varchar](200) NULL,
  [revision] [int] NULL,
  [ProjectID] [bigint] NULL
)
ON [PRIMARY]
GO