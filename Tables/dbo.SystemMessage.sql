CREATE TABLE [dbo].[SystemMessage] (
  [ID] [int] IDENTITY,
  [Name] [varchar](100) NULL,
  [Value] [varchar](1) NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO