CREATE TABLE [dbo].[Options] (
  [OptName] [varchar](30) NOT NULL,
  [OptVal] [varchar](500) NULL,
  [OptNumVal] [decimal] NULL,
  [OptStrVal] [varchar](50) NULL,
  CONSTRAINT [PK_Options] PRIMARY KEY CLUSTERED ([OptName])
)
ON [PRIMARY]
GO