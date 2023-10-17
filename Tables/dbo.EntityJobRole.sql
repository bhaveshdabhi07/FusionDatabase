CREATE TABLE [dbo].[EntityJobRole] (
  [EntityJobRoleID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [JobRoleID] [int] NULL,
  CONSTRAINT [PK_EntityJobRole] PRIMARY KEY CLUSTERED ([EntityJobRoleID])
)
ON [PRIMARY]
GO