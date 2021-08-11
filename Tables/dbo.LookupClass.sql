CREATE TABLE [dbo].[LookupClass] (
  [LookupClassID] [int] IDENTITY NOT FOR REPLICATION,
  [LookupClass] [nvarchar](255) COLLATE Latin1_General_CI_AS NULL,
  CONSTRAINT [PK_LookupClass] PRIMARY KEY CLUSTERED ([LookupClassID])
)
ON [PRIMARY]
GO