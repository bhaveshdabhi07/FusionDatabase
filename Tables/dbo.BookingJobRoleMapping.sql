CREATE TABLE [dbo].[BookingJobRoleMapping] (
  [BookingJobRoleMappingID] [int] IDENTITY,
  [StaffCalendarID] [int] NULL,
  [JobRoleID] [int] NULL,
  CONSTRAINT [PK_BookingJobRoleMapping] PRIMARY KEY CLUSTERED ([BookingJobRoleMappingID])
)
ON [PRIMARY]
GO