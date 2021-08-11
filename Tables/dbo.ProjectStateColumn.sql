CREATE TABLE [dbo].[ProjectStateColumn] (
  [ProjectStateColumnId] [int] IDENTITY,
  [UserId] [int] NULL,
  [ProjectStateId] [int] NULL,
  [Colour] [varchar](50) NULL,
  [RoleId] [int] NULL,
  [isHidden] [bit] NULL,
  [Position] [int] NULL,
  CONSTRAINT [PK_ProjectStateColumn] PRIMARY KEY CLUSTERED ([ProjectStateColumnId])
)
ON [PRIMARY]
GO