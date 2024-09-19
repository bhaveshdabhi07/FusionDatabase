CREATE TABLE [dbo].[BookingShiftTypeConfig] (
  [ShiftDateConfigID] [int] IDENTITY,
  [ShiftTypeID] [int] NULL,
  [StartTime] [time] NULL,
  [hours] [int] NULL,
  [EndTime] [time] NULL,
  [IsPublicHoliday] [bit] NULL,
  [IsSunday] [bit] NULL,
  [IsSaturday] [bit] NULL,
  CONSTRAINT [PK_BookingShiftTypeConfig] PRIMARY KEY CLUSTERED ([ShiftDateConfigID])
)
ON [PRIMARY]
GO