CREATE TABLE [dbo].[StaffCalendar] (
  [StaffCalendarID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [StaffCalendarTypeID] [int] NULL,
  [StaffCalendarStatusID] [int] NULL,
  [Description] [nvarchar](max) NULL,
  CONSTRAINT [PK_StaffCalendar] PRIMARY KEY CLUSTERED ([StaffCalendarID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO