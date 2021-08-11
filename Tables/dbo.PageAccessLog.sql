CREATE TABLE [dbo].[PageAccessLog] (
  [PageAccessLogID] [int] IDENTITY,
  [UserID] [int] NULL,
  [UserModulePermissionID] [int] NULL,
  [DateTime] [datetime] NULL,
  CONSTRAINT [PK_PageAccessLog] PRIMARY KEY CLUSTERED ([PageAccessLogID])
)
ON [PRIMARY]
GO