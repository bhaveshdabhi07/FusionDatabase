CREATE TABLE [dbo].[ViewColumn] (
  [ViewColumnID] [int] IDENTITY,
  [ColumnName] [nvarchar](50) NULL,
  [Label] [nvarchar](4000) NULL,
  [ListType] [nvarchar](50) NULL,
  [DefaultPosition] [int] NULL,
  [LinkID] [int] NULL,
  [IsOption] [bit] NULL,
  CONSTRAINT [PK_ViewColumn] PRIMARY KEY CLUSTERED ([ViewColumnID])
)
ON [PRIMARY]
GO