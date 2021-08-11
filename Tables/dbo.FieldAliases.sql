CREATE TABLE [dbo].[FieldAliases] (
  [FieldAliasID] [int] IDENTITY NOT FOR REPLICATION,
  [Aliases] [nvarchar](1000) NULL,
  CONSTRAINT [PK_FieldAliases] PRIMARY KEY CLUSTERED ([FieldAliasID])
)
ON [PRIMARY]
GO