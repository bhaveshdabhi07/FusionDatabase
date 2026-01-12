CREATE TABLE [dbo].[CustomFields] (
  [CustomFieldID] [int] IDENTITY,
  [FormName] [int] NULL,
  [GroupID] [int] NULL,
  [SubGroupID] [int] NULL,
  [Fieldname] [varchar](300) NULL,
  [FieldType] [varchar](50) NULL,
  [ControlType] [varchar](50) NULL,
  [ListItems] [nvarchar](max) NULL,
  [DefaultVal] [varchar](50) NULL,
  [qfSQL] [varchar](500) NULL,
  [qfType] [varchar](50) NULL,
  [FieldDescription] [varchar](500) NULL,
  [isRequired] [int] NULL,
  [LineColour] [varchar](50) NULL,
  [DisableOnApp] [bit] NULL,
  [DisableOnOnline] [bit] NULL,
  [DoNotPrint] [bit] NULL,
  [SignatureRequired] [bit] NULL,
  [ImageRequired] [bit] NULL,
  [TempID] [int] NULL,
  [Order] [int] NULL,
  [UserLevelID] [int] NULL,
  [IsUserSignature] [bit] NULL,
  [IsRequireScan] [bit] NULL,
  [ShowDefaultImage] [bit] NULL,
  [IsDisplayInDetails] [bit] NOT NULL DEFAULT (0),
  [InActive] [bit] NOT NULL CONSTRAINT [DF_CustomFields_InActive] DEFAULT (0),
  CONSTRAINT [PK_CustomFields] PRIMARY KEY CLUSTERED ([CustomFieldID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX [IX_CustomFields_GroupID]
  ON [dbo].[CustomFields] ([GroupID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CustomFields_SubGroupID]
  ON [dbo].[CustomFields] ([SubGroupID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[CustomFields]
  ADD CONSTRAINT [FK_CustomFields_FormID] FOREIGN KEY ([FormName]) REFERENCES [dbo].[CustomFieldForms] ([formID])
GO