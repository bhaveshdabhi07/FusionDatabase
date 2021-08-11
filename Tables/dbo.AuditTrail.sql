CREATE TABLE [dbo].[AuditTrail] (
  [AuditTrailID] [bigint] IDENTITY,
  [RefNo] [varchar](500) NULL,
  [LogDate] [datetime] NULL,
  [UserID] [int] NULL,
  [DeviceName] [varchar](500) NULL,
  [FormName] [varchar](500) NULL,
  [FieldName] [varchar](500) NULL,
  [OldValue] [varchar](8000) NULL,
  [NewValue] [varchar](8000) NULL,
  [RecordID] [bigint] NULL,
  CONSTRAINT [PK_AuditTrail] PRIMARY KEY CLUSTERED ([AuditTrailID])
)
ON [PRIMARY]
GO