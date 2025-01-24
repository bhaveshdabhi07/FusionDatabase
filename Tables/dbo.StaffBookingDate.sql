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
  [StatusID] [int] NULL,
  [Notes] [varchar](max) NULL,
  [ImagePath] [varchar](100) NULL,
  [TimesheetPONumber] [varchar](50) NULL,
  [ChargeRate] [decimal](18, 2) NULL,
  [IsPublicHoliday] [bit] NULL,
  [IsSaturday] [bit] NULL,
  [IsSunday] [bit] NULL,
  [LunchBreakHours] [float] NULL,
  [TotalHours] [float] NULL,
  [Reference] [varchar](800) NULL,
  [DateExported] [datetime] NULL,
  [ExportedBy] [int] NULL,
  [ModuleID] [int] NULL,
  [InvoiceID] [bigint] NULL,
  [DateCreated] [datetime] NULL,
  [JobRoleID] [int] NULL,
  [DepartmentID] [int] NULL,
  CONSTRAINT [PK_StaffBookingDate] PRIMARY KEY CLUSTERED ([BookingDateID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[StaffBookingDate]
  ADD CONSTRAINT [FK_StaffBookingDate_Lookup_DepartmentID] FOREIGN KEY ([DepartmentID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO