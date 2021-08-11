CREATE TABLE [dbo].[tmpDate] (
  [DateVal] [datetime] NULL,
  [TotalHours] [int] NULL,
  [DayInCycle] [datetime] NULL,
  [isWorkDay] [bit] NULL,
  [isHolday] [bit] NULL,
  [ClientActivityListID] [int] NULL,
  [ClientActivityListItemID] [int] NULL,
  [ProjectID] [int] NULL,
  [ModuleID] [int] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [UserID] [int] NULL,
  [HourPerDay] [int] NULL
)
ON [PRIMARY]
GO