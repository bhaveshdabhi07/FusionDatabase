CREATE TABLE [dbo].[ProjectTypes] (
  [ProjectTypeID] [int] IDENTITY NOT FOR REPLICATION,
  [ProjectType] [varchar](50) NULL,
  CONSTRAINT [PK_ProjectTypes] PRIMARY KEY CLUSTERED ([ProjectTypeID])
)
ON [PRIMARY]
GO