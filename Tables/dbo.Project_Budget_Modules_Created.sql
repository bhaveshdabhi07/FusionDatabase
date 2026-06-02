CREATE TABLE [dbo].[Project_Budget_Modules_Created] (
  [ProjectID] [bigint] NULL,
  [LineID] [bigint] NULL,
  [ModuleID] [bigint] NULL,
  [ID] [bigint] IDENTITY,
  CONSTRAINT [PK_Project_Budget_Modules_Created] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO