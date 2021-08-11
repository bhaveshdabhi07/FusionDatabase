CREATE TABLE [dbo].[ClientUserConfig] (
  [ClientUserConfigID] [int] IDENTITY,
  [UserID] [int] NULL,
  [LookupID] [int] NULL,
  [Type] [varchar](100) NULL,
  [LookupValue] [varchar](5000) NULL,
  CONSTRAINT [PK_ClientUserConfig] PRIMARY KEY CLUSTERED ([ClientUserConfigID])
)
ON [PRIMARY]
GO