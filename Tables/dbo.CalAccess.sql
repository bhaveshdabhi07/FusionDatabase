CREATE TABLE [dbo].[CalAccess] (
  [CalAccessID] [int] IDENTITY NOT FOR REPLICATION,
  [UserID] [int] NULL,
  [UserCalID] [int] NULL,
  CONSTRAINT [PK_CalAccess_1] PRIMARY KEY CLUSTERED ([CalAccessID])
)
ON [PRIMARY]
GO