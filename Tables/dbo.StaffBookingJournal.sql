CREATE TABLE [dbo].[StaffBookingJournal] (
  [JournalID] [int] IDENTITY,
  [StaffCalendarID] [int] NOT NULL,
  [BookingDateID] [int] NOT NULL,
  [StartTime] [time] NULL,
  [EndTime] [time] NULL,
  [Hours] [float] NULL,
  [Payrate] [decimal](18, 2) NULL,
  [ChargeRate] [decimal](18, 2) NULL,
  [StatusID] [int] NULL,
  [AdjustmentTypeID] [int] NULL,
  [AdjustmentStatusID] [int] NULL,
  [Notes] [varchar](2000) NULL,
  [LunchBreakHours] [float] NULL,
  [TotalHours] [float] NULL,
  [DateCreated] [datetime] NULL,
  CONSTRAINT [PK_StaffBookingJournal] PRIMARY KEY CLUSTERED ([JournalID])
)
ON [PRIMARY]
GO