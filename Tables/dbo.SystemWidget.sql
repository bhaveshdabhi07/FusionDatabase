CREATE TABLE [dbo].[SystemWidget] (
  [WidgetID] [int] IDENTITY,
  [WidgetName] [varchar](5000) NULL,
  [DefaultPosition] [int] NULL,
  [Label] [varchar](5000) NULL,
  [ModuleID] [int] NULL,
  [MainSection] [int] NULL,
  [Section] [int] NULL,
  CONSTRAINT [PK_SystemWidget] PRIMARY KEY CLUSTERED ([WidgetID])
)
ON [PRIMARY]
GO