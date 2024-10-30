CREATE TABLE [dbo].[UDFPermission] (
  [UDFPermissionID] [int] IDENTITY,
  [GroupID] [int] NULL,
  [SubGroupID] [int] NULL,
  [UserID] [int] NULL,
  [RoleID] [int] NULL,
  [Position] [int] NULL,
  [FormID] [int] NULL,
  [IsHidden] [bit] NULL,
  [ModuleID] [int] NULL,
  [StatusID] [int] NULL,
  [TypeID] [int] NULL,
  [SubTypeID] [int] NULL,
  CONSTRAINT [PK_UDFPermission] PRIMARY KEY CLUSTERED ([UDFPermissionID])
)
ON [PRIMARY]
GO