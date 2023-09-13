CREATE TABLE [dbo].[EntityContact_EntityChangeLog] (
  [EntityLogID] [int] IDENTITY,
  [EntityContactID] [int] NULL,
  [OldEntityID] [int] NULL,
  [NewEntityID] [int] NULL,
  [Date] [datetime] NULL,
  [UserID] [int] NULL,
  CONSTRAINT [PK_EntityContact_EntityChangeLog] PRIMARY KEY CLUSTERED ([EntityLogID])
)
ON [PRIMARY]
GO