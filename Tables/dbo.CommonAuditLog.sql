CREATE TABLE [dbo].[CommonAuditLog] (
  [CommonAuditLogID] [int] IDENTITY,
  [TYPE] [nvarchar](max) NULL,
  [TableID] [int] NULL,
  [FieldName] [nvarchar](max) NULL,
  [OLDValue] [nvarchar](max) NULL,
  [NewValue] [nvarchar](max) NULL,
  [UpdatedDate] [datetime] NULL,
  [UpdatedBy] [int] NULL,
  CONSTRAINT [PK_StaffAuditLog] PRIMARY KEY CLUSTERED ([CommonAuditLogID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO