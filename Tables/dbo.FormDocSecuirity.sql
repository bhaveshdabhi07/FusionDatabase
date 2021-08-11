CREATE TABLE [dbo].[FormDocSecuirity] (
  [formid] [int] IDENTITY NOT FOR REPLICATION,
  [Form] [int] NULL,
  [docid] [int] NULL,
  [UserLevelID] [int] NULL,
  CONSTRAINT [PK_FormDocSecuirity] PRIMARY KEY CLUSTERED ([formid])
)
ON [PRIMARY]
GO