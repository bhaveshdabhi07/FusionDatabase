CREATE TYPE [dbo].[ForeCastProject] AS TABLE (
  [ProjectID] [int] NULL,
  [IsInActive] [bit] NULL,
  [DateStart] [datetime] NULL,
  [DateEnd] [datetime] NULL,
  [HoursSpent] [float] NULL
)
GO