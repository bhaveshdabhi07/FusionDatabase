CREATE TABLE [dbo].[CourseScheduleDays] (
  [CourseScheduleDaysID] [int] IDENTITY,
  [Date] [datetime] NULL,
  [StartTime] [datetime] NULL,
  [EndTime] [datetime] NULL,
  [Descr] [varchar](100) NULL,
  [CourseScheduleID] [int] NULL,
  [isFollowUp] [bit] NULL,
  [RoomID] [int] NULL,
  [VenueID] [int] NULL,
  CONSTRAINT [PK_CourseScheduleDays] PRIMARY KEY CLUSTERED ([CourseScheduleDaysID])
)
ON [PRIMARY]
GO