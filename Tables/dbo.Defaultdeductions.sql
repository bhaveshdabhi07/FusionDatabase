CREATE TABLE [dbo].[Defaultdeductions] (
  [defaultid] [int] IDENTITY,
  [defaultname] [varchar](50) NULL,
  [UiF] [int] NULL,
  [SDL] [int] NULL,
  [PAYE] [int] NULL,
  [isdefault] [bit] NULL,
  PRIMARY KEY CLUSTERED ([defaultid])
)
ON [PRIMARY]
GO