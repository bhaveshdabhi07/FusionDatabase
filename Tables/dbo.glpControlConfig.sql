CREATE TABLE [dbo].[glpControlConfig] (
  [ControlConfigID] [int] IDENTITY NOT FOR REPLICATION,
  [ControlPath] [varchar](100) NULL,
  [XMLConfig] [varchar](5000) NULL,
  CONSTRAINT [PK_glpControlConfig] PRIMARY KEY CLUSTERED ([ControlConfigID])
)
ON [PRIMARY]
GO