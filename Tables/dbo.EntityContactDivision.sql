CREATE TABLE [dbo].[EntityContactDivision] (
  [ContactDivisionID] [int] IDENTITY NOT FOR REPLICATION,
  [EntitycontactID] [int] NULL,
  [DivisionID] [int] NULL,
  CONSTRAINT [PK_EntityContactDivision] PRIMARY KEY CLUSTERED ([ContactDivisionID])
)
ON [PRIMARY]
GO