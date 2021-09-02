CREATE TYPE [dbo].[UDTActivityCalendar] AS TABLE (
  [id] [int] NULL,
  [title] [varchar](1) NULL,
  [allDay] [bit] NULL,
  [StartDate] [datetime] NULL,
  [EnDate] [datetime] NULL,
  [UserName] [varchar](1) NULL,
  [Company] [varchar](1) NULL,
  [ContactList] [varchar](1) NULL,
  [EventType] [varchar](1) NULL,
  [isCompleted] [bit] NULL,
  [backgroundColor] [varchar](1) NULL,
  [textColor] [varchar](1) NULL
)
GO