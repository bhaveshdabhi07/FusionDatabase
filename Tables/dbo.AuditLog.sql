CREATE TABLE [dbo].[AuditLog] (
  [logid] [int] IDENTITY NOT FOR REPLICATION,
  [DateModified] [datetime] NULL,
  [userid] [int] NULL,
  [event] [varchar](50) NULL,
  [Object] [varchar](50) NULL,
  [description] [varchar](50) NULL,
  CONSTRAINT [PK_AuditLog] PRIMARY KEY CLUSTERED ([logid])
)
ON [PRIMARY]
GO