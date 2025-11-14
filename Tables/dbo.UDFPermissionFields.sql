CREATE TABLE [dbo].[UDFPermissionFields] (
  [FieldPermissionID] [int] IDENTITY,
  [UDFPermissionID] [int] NULL,
  [CustomFieldID] [int] NULL,
  [IsRequired] [bit] NULL,
  [FieldPosition] [int] NULL,
  [IsDisabled] [bit] NOT NULL CONSTRAINT [DF_UDFPermissionFields_IsDisabled] DEFAULT (0),
  [IsRemovable] [bit] NOT NULL CONSTRAINT [DF_UDFPermissionFields_IsRemovable] DEFAULT (1),
  CONSTRAINT [PK_UDFPermissionFields] PRIMARY KEY CLUSTERED ([FieldPermissionID])
)
ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_UDFPermissionFields_UDFPermissionId] ON [dbo].[UDFPermissionFields]
(
	[UDFPermissionID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

ALTER TABLE [dbo].[UDFPermissionFields]  WITH CHECK ADD  CONSTRAINT [FK_UDFPermissionFields_UDFPermission] FOREIGN KEY([UDFPermissionID])
REFERENCES [dbo].[UDFPermission] ([UDFPermissionID])
GO
