CREATE TABLE [dbo].[ActionTemplateUsers] (
  [ActionTemplateUserID] [int] IDENTITY,
  [ActionTemplateID] [int] NULL,
  [UserID] [int] NULL,
  CONSTRAINT [PK_ActionTemplateUsers] PRIMARY KEY CLUSTERED ([ActionTemplateUserID])
)
ON [PRIMARY]
GO