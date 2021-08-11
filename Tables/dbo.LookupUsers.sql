CREATE TABLE [dbo].[LookupUsers] (
  [LookupUserID] [int] IDENTITY,
  [LookupID] [int] NULL,
  [UserID] [int] NULL,
  CONSTRAINT [PK_LookupUsers_LookupUserID] PRIMARY KEY CLUSTERED ([LookupUserID])
)
ON [PRIMARY]
GO