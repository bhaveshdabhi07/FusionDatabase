CREATE TABLE [dbo].[ASSEMBLY_MASTER] (
  [DocID] [bigint] IDENTITY,
  [LastUpdated] [datetime] NULL,
  [DivisionID] [int] NULL,
  [Exported] [bit] NULL,
  [ExportedDoc] [varchar](100) NULL,
  [TechnicianStaffID] [int] NULL,
  [ContainerID] [int] NULL,
  [DocNo] [bigint] NULL,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [DateCompleted] [datetime] NULL,
  [DocType] [varchar](100) NULL,
  [DocStatus] [varchar](20) NULL,
  [Memo] [varchar](8000) NULL,
  [ClientPO] [varchar](500) NULL,
  CONSTRAINT [PK_ASSEMBLY_MASTER] PRIMARY KEY CLUSTERED ([DocID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[ASSEMBLY_MASTER]
  ADD CONSTRAINT [FK_ASSEMBLY_MASTER_ASSEMBLY_MASTER_CreatedBy] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[Users] ([UserID])
GO

ALTER TABLE [dbo].[ASSEMBLY_MASTER]
  ADD CONSTRAINT [FK_ASSEMBLY_MASTER_ASSEMBLY_MASTER_DivisionID] FOREIGN KEY ([DivisionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO