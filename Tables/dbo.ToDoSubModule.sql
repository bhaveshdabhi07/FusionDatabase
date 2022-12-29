CREATE TABLE [dbo].[ToDoSubModule] (
  [UserSubModuleID] [int] IDENTITY,
  [UserModuleID] [int] NOT NULL,
  [SubModuleName] [nvarchar](100) NOT NULL,
  CONSTRAINT [PK_UserSubModule] PRIMARY KEY CLUSTERED ([UserSubModuleID])
)
ON [PRIMARY]
GO