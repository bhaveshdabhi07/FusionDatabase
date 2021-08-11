CREATE TABLE [dbo].[EmailTemplateUsers] (
  [EmailTemplateUserID] [int] IDENTITY,
  [ActionTemplateID] [int] NOT NULL,
  [UserID] [int] NOT NULL,
  CONSTRAINT [PK_EmailTemplateUsers] PRIMARY KEY CLUSTERED ([EmailTemplateUserID])
)
ON [PRIMARY]
GO