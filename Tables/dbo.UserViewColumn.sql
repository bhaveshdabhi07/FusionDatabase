CREATE TABLE [dbo].[UserViewColumn] (
  [UserViewColumnID] [int] IDENTITY,
  [UserID] [int] NULL,
  [ViewColumnID] [int] NULL,
  [IsHidden] [bit] NULL,
  [Position] [int] NULL,
  [RoleID] [int] NULL,
  [NewColumnName] [varchar](500) NULL,
  [ID] [int] NULL,
  [ViewColumn] [nvarchar](50) NULL,
  [ListType] [nvarchar](50) NULL,
  [IsDefaultSort] [bit] NULL,
  [SortType] [varchar](50) NULL,
  [DisplayOnApp] [bit] NULL,
  [TypeID] [int] NULL,
  CONSTRAINT [PK_UserViewColumn] PRIMARY KEY CLUSTERED ([UserViewColumnID])
)
ON [PRIMARY]
GO