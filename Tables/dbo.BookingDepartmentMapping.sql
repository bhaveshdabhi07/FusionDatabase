CREATE TABLE [dbo].[BookingDepartmentMapping] (
  [BookingDepartmentMappingID] [int] IDENTITY,
  [StaffCalendarID] [int] NULL,
  [DepartmentID] [int] NULL,
  CONSTRAINT [PK_BookingDepartmentMapping] PRIMARY KEY CLUSTERED ([BookingDepartmentMappingID])
)
ON [PRIMARY]
GO