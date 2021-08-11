CREATE TABLE [dbo].[QuickAddNewModule] (
  [QuickAddNewModuleId] [int] IDENTITY,
  [ModuleName] [varchar](50) NULL,
  CONSTRAINT [PK_QuickAddNewModule] PRIMARY KEY CLUSTERED ([QuickAddNewModuleId])
)
ON [PRIMARY]
GO