CREATE TABLE [dbo].[JobAssignedStaff] (
  [JobStaffID] [int] IDENTITY,
  [JobID] [int] NULL,
  [StaffID] [int] NULL,
  CONSTRAINT [PK_JobAssignedStaff] PRIMARY KEY CLUSTERED ([JobStaffID])
)
ON [PRIMARY]
GO