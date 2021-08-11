CREATE TABLE [dbo].[OccupationCat_ViewColumns] (
  [UserViewColumnID] [int] IDENTITY,
  [UserID] [int] NULL,
  [ViewColumnID] [int] NULL,
  [IsHidden] [bit] NULL,
  [Position] [int] NULL,
  [RoleID] [int] NULL,
  CONSTRAINT [PK_OccupationCat_ViewColumns] PRIMARY KEY CLUSTERED ([UserViewColumnID])
)
ON [PRIMARY]
GO