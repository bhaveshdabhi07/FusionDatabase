CREATE TABLE [dbo].[ManagedTypes] (
  [TypeID] [int] IDENTITY NOT FOR REPLICATION,
  [TypeName] [varchar](100) NULL,
  [CLSID] [uniqueidentifier] NULL,
  [CodeBase] [varchar](1000) NULL,
  [Version] [varchar](50) NULL,
  [ImplementedCategoriesCLSID] [uniqueidentifier] NULL
)
ON [PRIMARY]
GO