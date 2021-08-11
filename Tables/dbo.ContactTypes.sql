CREATE TABLE [dbo].[ContactTypes] (
  [ContactTypeID] [int] IDENTITY NOT FOR REPLICATION,
  [ContactType] [nvarchar](100) NULL,
  [Colour] [varchar](50) NULL
)
ON [PRIMARY]
GO