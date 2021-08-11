CREATE TABLE [dbo].[StaffScript] (
  [ScriptID] [int] IDENTITY,
  [LookupID] [int] NULL,
  [Content] [varchar](8000) NULL,
  CONSTRAINT [PK_StaffScript] PRIMARY KEY CLUSTERED ([ScriptID])
)
ON [PRIMARY]
GO