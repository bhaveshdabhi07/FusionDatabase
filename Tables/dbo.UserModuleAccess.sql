CREATE TABLE [dbo].[UserModuleAccess] (
  [ID] [int] IDENTITY,
  [UserID] [int] NULL,
  [ModuleID] [int] NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO