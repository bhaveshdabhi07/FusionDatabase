CREATE TYPE [dbo].[ForeCastTimeAllocation] AS TABLE (
  [SkillID] [int] NULL,
  [ModuleID] [int] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [Hours] [decimal](18, 6) NULL
)
GO