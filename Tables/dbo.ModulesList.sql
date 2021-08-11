CREATE TABLE [dbo].[ModulesList] (
  [ModuleID] [int] IDENTITY,
  [ParentModuleID] [int] NULL,
  [DisplayName] [varchar](100) NULL,
  [Link] [varchar](100) NULL,
  [Image] [varchar](100) NULL,
  [MasterPageIcons] [varchar](50) NULL,
  [HoverMasterPageIcons] [varchar](50) NULL,
  [ParentModuleName] [varchar](100) NULL
)
ON [PRIMARY]
GO