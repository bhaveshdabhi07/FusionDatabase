CREATE TABLE [dbo].[StaffCalendar] (
  [StaffCalendarID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [StaffCalendarTypeID] [int] NULL,
  [StaffCalendarStatusID] [int] NULL,
  [Description] [nvarchar](max) NULL,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [JobID] [int] NULL,
  [ShiftTypeID] [int] NULL,
  [BookingTypeID] [int] NULL,
  [AddressID] [int] NULL,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [ModifiedBy] [int] NULL,
  [DateModified] [datetime] NULL,
  [DepartmentContactID] [int] NULL,
  [StartTime] [time] NULL,
  [EndTime] [time] NULL,
  [JobRoleID] [int] NULL,
  [PONumber] [varchar](10) NULL,
  [UseCustomDates] [bit] NULL,
  [LunchBreakHours] [float] NULL,
  [ProjectID] [int] NULL,
  [InvoiceID] [bigint] NULL,
  CONSTRAINT [PK_StaffCalendar] PRIMARY KEY CLUSTERED ([StaffCalendarID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO