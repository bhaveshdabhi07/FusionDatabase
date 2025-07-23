CREATE TABLE [dbo].[TimeAndAttendanceTemp] (
  [ID] [int] IDENTITY,
  [StaffID] [int] NOT NULL,
  [GeoLocation] [geography] NULL,
  [ClockIn] [datetime] NOT NULL,
  [ClockOut] [datetime] NULL,
  [ClockPhoto] [nvarchar](max) NULL,
  [JobTitle] [varchar](1000) NULL,
  [ShiftType] [varchar](1000) NULL,
  [Comments] [varchar](4000) NULL,
  CONSTRAINT [PK_TimeAndAttendanceTemp] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO