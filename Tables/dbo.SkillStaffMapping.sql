CREATE TABLE [dbo].[SkillStaffMapping] (
  [StaffMappingID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [RequestID] [int] NULL,
  CONSTRAINT [PK_SkillStaffMapping] PRIMARY KEY CLUSTERED ([StaffMappingID])
)
ON [PRIMARY]
GO