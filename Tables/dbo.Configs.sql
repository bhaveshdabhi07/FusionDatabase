CREATE TABLE [dbo].[Configs] (
  [ID] [int] IDENTITY,
  [Name] [nvarchar](4000) NULL,
  [Label] [nvarchar](4000) NULL,
  [Value] [nvarchar](4000) NULL,
  [Type] [nvarchar](4000) NULL,
  [Category] [nvarchar](250) NULL,
  [DisplayOrder] [int] NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO