CREATE TABLE [dbo].[DocFormSecu] (
  [secID] [int] IDENTITY NOT FOR REPLICATION,
  [Form] [varchar](50) NULL,
  [Alias] [varchar](50) NULL,
  CONSTRAINT [PK_DocFormSecu] PRIMARY KEY CLUSTERED ([secID])
)
ON [PRIMARY]
GO