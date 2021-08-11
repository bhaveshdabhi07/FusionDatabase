CREATE TABLE [dbo].[GlobAuditLog] (
  [ID] [int] IDENTITY,
  [Operation] [varchar](500) NULL,
  [Module] [varchar](1000) NULL,
  [TableName] [varchar](500) NULL,
  [TableID] [int] NULL,
  [FieldName] [varchar](1000) NULL,
  [OldValue] [varchar](5000) NULL,
  [NewValue] [varchar](5000) NULL,
  [UpdatedBy] [int] NULL,
  [UpdatedDate] [datetime] NULL,
  [ReferenceID] [int] NULL,
  CONSTRAINT [PK_GlobAuditLog] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO