CREATE TABLE [dbo].[UDFPermissionFields] (
  [FieldPermissionID] [int] IDENTITY,
  [UDFPermissionID] [int] NULL,
  [CustomFieldID] [int] NULL,
  [IsRequired] [bit] NULL,
  [FieldPosition] [int] NULL,
  CONSTRAINT [PK_UDFPermissionFields] PRIMARY KEY CLUSTERED ([FieldPermissionID])
)
ON [PRIMARY]
GO