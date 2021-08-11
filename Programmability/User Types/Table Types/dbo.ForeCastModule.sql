CREATE TYPE [dbo].[ForeCastModule] AS TABLE (
  [ModuleID] [int] NULL,
  [DueDate] [datetime] NULL,
  [Status] [int] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [EstHours] [decimal] NULL
)
GO