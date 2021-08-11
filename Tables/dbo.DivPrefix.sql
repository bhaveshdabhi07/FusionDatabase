CREATE TABLE [dbo].[DivPrefix] (
  [divprefixid] [int] IDENTITY,
  [lookupid] [int] NULL,
  [prefix] [varchar](50) NULL,
  [Division] [varchar](50) NULL,
  PRIMARY KEY CLUSTERED ([divprefixid])
)
ON [PRIMARY]
GO