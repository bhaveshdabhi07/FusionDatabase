CREATE TABLE [dbo].[CallLogProducts] (
  [CallLogProductID] [int] IDENTITY NOT FOR REPLICATION,
  [CallLogID] [int] NULL,
  [ProductID] [int] NULL,
  CONSTRAINT [PK_CallLogProducts] PRIMARY KEY CLUSTERED ([CallLogProductID])
)
ON [PRIMARY]
GO