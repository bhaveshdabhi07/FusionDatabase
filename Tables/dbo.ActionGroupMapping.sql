CREATE TABLE [dbo].[ActionGroupMapping] (
  [Id] [int] IDENTITY,
  [ActionGroupId] [int] NULL,
  [ClassType] [nvarchar](500) NULL,
  [UserId] [int] NULL,
  [isHidden] [bit] NULL,
  CONSTRAINT [PK_ActionGroupMapping] PRIMARY KEY CLUSTERED ([Id])
)
ON [PRIMARY]
GO