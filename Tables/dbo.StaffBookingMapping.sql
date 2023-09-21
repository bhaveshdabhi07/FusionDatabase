CREATE TABLE [dbo].[StaffBookingMapping] (
  [StaffBookingMappingID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [StaffCalendarID] [int] NULL,
  CONSTRAINT [PK_StaffBookingMapping] PRIMARY KEY CLUSTERED ([StaffBookingMappingID])
)
ON [PRIMARY]
GO