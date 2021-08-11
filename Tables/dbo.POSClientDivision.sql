CREATE TABLE [dbo].[POSClientDivision] (
  [POSClientID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [DivisionID] [int] NULL,
  CONSTRAINT [PK_POSClientDivision] PRIMARY KEY CLUSTERED ([POSClientID])
)
ON [PRIMARY]
GO