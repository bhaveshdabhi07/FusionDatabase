CREATE TABLE [dbo].[UDFPermissionFields] (
  [FieldPermissionID] [int] IDENTITY,
  [UDFPermissionID] [int] NULL,
  [CustomFieldID] [int] NULL,
  [IsRequired] [bit] NULL,
  [FieldPosition] [int] NULL,
  [IsDisabled] [bit] NOT NULL CONSTRAINT [DF_UDFPermissionFields_IsDisabled] DEFAULT (0),
  [IsRemovable] [bit] NOT NULL CONSTRAINT [DF_UDFPermissionFields_IIsRemovable] DEFAULT (1),
  CONSTRAINT [PK_UDFPermissionFields] PRIMARY KEY CLUSTERED ([FieldPermissionID])
)
ON [PRIMARY]
GO