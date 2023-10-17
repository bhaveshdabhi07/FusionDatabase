CREATE TABLE [dbo].[StaffBookingDate] (
  [BookingDateID] [int] IDENTITY,
  [StaffCalendarID] [int] NULL,
  [StaffID] [int] NULL,
  [Date] [datetime] NULL,
  [StartTime] [time] NULL,
  [EndTime] [time] NULL,
  [ShiftTypeID] [int] NULL,
  [Hours] [float] NULL,
  [Payrate] [decimal](18, 2) NULL,
  [ReplaceReasonID] [int] NULL,
  [ReplaceTo] [int] NULL,
  CONSTRAINT [PK_StaffBookingDate] PRIMARY KEY CLUSTERED ([BookingDateID])
)
ON [PRIMARY]
GO