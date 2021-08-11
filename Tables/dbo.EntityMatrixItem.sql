CREATE TABLE [dbo].[EntityMatrixItem] (
  [EntityMatrixItemID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityID] [int] NULL,
  [MatrixItemID] [int] NULL,
  [CliRepairer] [bit] NULL,
  [CliReseller] [bit] NULL,
  [CliCompetitor] [bit] NULL,
  [SupEndUser] [bit] NULL,
  [SupConsultant] [bit] NULL,
  [SupOEMManufacturer] [bit] NULL,
  CONSTRAINT [PK_EntityMatrixItem] PRIMARY KEY CLUSTERED ([EntityMatrixItemID])
)
ON [PRIMARY]
GO