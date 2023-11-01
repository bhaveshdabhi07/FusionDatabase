CREATE TABLE [dbo].[StaffDetailJobRoleMapping] (
  [StaffDetailJobRoleMappingID] [int] IDENTITY,
  [StaffDetailID] [int] NULL,
  [JobRoleID] [int] NULL,
  CONSTRAINT [PK_StaffDetailJobRoleMapping] PRIMARY KEY CLUSTERED ([StaffDetailJobRoleMappingID])
)
ON [PRIMARY]
GO