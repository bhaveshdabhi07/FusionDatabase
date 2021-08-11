CREATE TABLE [dbo].[CRMSetup] (
  [crmSetupID] [int] IDENTITY NOT FOR REPLICATION,
  [Description] [varchar](50) NULL,
  [Variable] [varchar](50) NULL,
  [Selected] [bit] NULL,
  [custValue] [varchar](1000) NULL,
  [ExpireDate] [datetime] NULL,
  [FormName] [varchar](100) NULL,
  CONSTRAINT [PK_sysSetup] PRIMARY KEY CLUSTERED ([crmSetupID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_Description_Variable]
  ON [dbo].[CRMSetup] ([Description])
  ON [PRIMARY]
GO