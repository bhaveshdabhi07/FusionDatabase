CREATE TABLE [dbo].[StaffAuditLog] (
  [StaffAuditLogID] [int] IDENTITY,
  [TYPE] [nvarchar](max) NULL,
  [TableID] [int] NULL,
  [FieldName] [nvarchar](max) NULL,
  [OLDValue] [nvarchar](max) NULL,
  [NewValue] [nvarchar](max) NULL,
  [ReferenceID] [int] NULL,
  [UpdatedDate] [datetime] NULL,
  [UpdatedBy] [nvarchar](max) NULL,
  CONSTRAINT [PK_StaffAuditLog] PRIMARY KEY CLUSTERED ([StaffAuditLogID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO