CREATE TABLE [dbo].[UDFUserGroupMapping] (
  [UDFGroupUserID] [int] IDENTITY,
  [UserID] [int] NULL,
  [GroupID] [int] NULL,
  CONSTRAINT [PK_UDFUserGroupMapping] PRIMARY KEY CLUSTERED ([UDFGroupUserID])
)
ON [PRIMARY]
GO