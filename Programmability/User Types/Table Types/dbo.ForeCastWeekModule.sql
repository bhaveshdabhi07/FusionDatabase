CREATE TYPE [dbo].[ForeCastWeekModule] AS TABLE (
  [ModuleID] [int] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [WeekHours] [decimal](18, 6) NULL
)
GO