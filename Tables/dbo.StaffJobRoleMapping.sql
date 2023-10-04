CREATE TABLE [dbo].[StaffJobRoleMapping] (
  [JobRoleMappingID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [JobRoleID] [int] NULL,
  CONSTRAINT [PK_StaffJobRoleMapping] PRIMARY KEY CLUSTERED ([JobRoleMappingID])
)
ON [PRIMARY]
GO