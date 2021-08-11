CREATE TABLE [dbo].[Contract_Return_Prints] (
  [PrintID] [int] IDENTITY,
  [LineIDS] [int] NOT NULL,
  [DateReturnedS] [datetime] NOT NULL,
  [QtyStillHiredOut] [float] NOT NULL,
  [QtyToReturn] [float] NULL,
  [QtyReturned] [float] NULL,
  [LastReturnNote] [varchar](4000) NULL,
  CONSTRAINT [PK_Contract_Return_Prints] PRIMARY KEY CLUSTERED ([PrintID])
)
ON [PRIMARY]
GO