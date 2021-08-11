CREATE TABLE [dbo].[UserDefinedContactOrder] (
  [UserDefinedContactOrderID] [int] IDENTITY,
  [UserID] [int] NULL,
  [LookupID] [int] NULL,
  [Rank] [int] NULL,
  CONSTRAINT [PK_UserDefinedContactOrder] PRIMARY KEY CLUSTERED ([UserDefinedContactOrderID])
)
ON [PRIMARY]
GO