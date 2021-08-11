CREATE TABLE [dbo].[UserDefinedCompanyOrder] (
  [UserDefinedCompanyOrderID] [int] IDENTITY,
  [UserID] [int] NULL,
  [LookupID] [int] NULL,
  [Rank] [int] NULL,
  CONSTRAINT [PK_UserDefinedCompanyOrder] PRIMARY KEY CLUSTERED ([UserDefinedCompanyOrderID])
)
ON [PRIMARY]
GO