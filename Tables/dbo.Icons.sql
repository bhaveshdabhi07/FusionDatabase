CREATE TABLE [dbo].[Icons] (
  [ID] [int] IDENTITY,
  [Name] [nvarchar](4000) NULL,
  [ImageURL] [nvarchar](4000) NULL,
  [Label] [nvarchar](4000) NULL,
  [Type] [nvarchar](4000) NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO