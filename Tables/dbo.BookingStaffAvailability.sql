CREATE TABLE [dbo].[BookingStaffAvailability] (
  [StaffAvailabilityID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [FromDate] [datetime] NULL,
  [ToDate] [datetime] NULL,
  [ShiftTypeID] [int] NULL,
  [StaffAvailabilityStatusID] [int] NULL,
  CONSTRAINT [PK_BookingStaffAvailability] PRIMARY KEY CLUSTERED ([StaffAvailabilityID])
)
ON [PRIMARY]
GO