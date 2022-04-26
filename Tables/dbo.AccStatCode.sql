CREATE TABLE [dbo].[AccStatCode] (
  [AccStatCodeID] [int] IDENTITY,
  [Code] [varchar](1000) NULL,
  [Description] [varchar](1000) NULL,
  [StatGroupID] [int] NULL,
  CONSTRAINT [PK_AccStatCode] PRIMARY KEY CLUSTERED ([AccStatCodeID])
)
ON [PRIMARY]
GO