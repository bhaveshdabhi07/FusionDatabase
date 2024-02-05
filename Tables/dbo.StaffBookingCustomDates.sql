CREATE TABLE [dbo].[StaffBookingCustomDates] (
  [BookingCustomDateMappingID] [int] IDENTITY,
  [StaffCalendarID] [int] NULL,
  [Date] [datetime] NULL,
  CONSTRAINT [PK_StaffBookingCustomDates] PRIMARY KEY CLUSTERED ([BookingCustomDateMappingID])
)
ON [PRIMARY]
GO