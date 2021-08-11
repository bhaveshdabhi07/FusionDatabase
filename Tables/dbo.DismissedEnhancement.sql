CREATE TABLE [dbo].[DismissedEnhancement] (
  [UserModuleID] [int] NOT NULL,
  [UserSubModuleID] [int] NOT NULL,
  [UserID] [int] NOT NULL,
  [Version] [varchar](800) NOT NULL,
  CONSTRAINT [PK_DismissedEnhancement] PRIMARY KEY CLUSTERED ([UserModuleID], [UserSubModuleID], [UserID], [Version])
)
ON [PRIMARY]
GO