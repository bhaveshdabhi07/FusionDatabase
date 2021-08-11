CREATE TABLE [dbo].[ShiftType] (
  [ShiftTypeID] [int] IDENTITY,
  [ShiftType] [varchar](500) NULL,
  [DivisionID] [int] NULL,
  [Color] [varchar](50) NULL,
  [StartTime] [time] NULL,
  [EndTime] [time] NULL,
  [BusinessUnit] [int] NULL,
  [BreakTime] [float] NULL,
  [NightShiftStart] [time] NULL,
  [NightShiftEnd] [time] NULL,
  [LunchDinnerStartTime] [time] NULL,
  [LunchDinnerEndTime] [time] NULL,
  CONSTRAINT [PK_ShiftType] PRIMARY KEY CLUSTERED ([ShiftTypeID])
)
ON [PRIMARY]
GO