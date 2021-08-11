CREATE TABLE [dbo].[ActionTemplateEmailUsers] (
  [ActionTemplateEmailUserID] [int] IDENTITY,
  [ActionTemplateID] [int] NULL,
  [UserID] [int] NULL,
  CONSTRAINT [PK_ActionTemplateEmailUsers] PRIMARY KEY CLUSTERED ([ActionTemplateEmailUserID])
)
ON [PRIMARY]
GO