CREATE TABLE [dbo].[UserModule] (
  [UserModuleId] [int] IDENTITY,
  [ModuleName] [nvarchar](50) NULL,
  [Description] [nvarchar](1) NULL,
  [IsCRMApp] [bit] NULL,
  PRIMARY KEY CLUSTERED ([UserModuleId])
)
ON [PRIMARY]
GO