CREATE TABLE [dbo].[CustomFieldValues] (
  [CustomFieldValueID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [CustomFieldID] [int] NULL,
  [LinkedRateCardtblID] [int] NULL,
  [LinkedShipmenttblID] [int] NULL,
  [LinkedEntitytblID] [int] NULL,
  [LinkedContacttblID] [int] NULL,
  [LinkedQuoteID] [int] NULL,
  [CustomForm] [int] NULL,
  [Value] [nvarchar](max) NULL,
  [isText] [bit] NULL,
  [isList] [bit] NULL,
  [isDate] [bit] NULL,
  [isQF] [bit] NULL,
  [tempID] [int] NULL,
  [ProcessSent] [bit] NULL,
  [LinkedProjectID] [int] NULL,
  [Rate] [float] NULL,
  [RateTypeID] [int] NULL,
  [IsRateAfterHours] [bit] NULL,
  [RateAmountAfterHours] [float] NULL,
  [RateHoursAfter] [float] NULL,
  [ContractedHours] [float] NULL,
  [CapturedType] [int] NULL,
  [Signature] [image] NULL,
  [ImagePath] [varchar](max) NULL,
  [CreatedBy] [int] NULL,
  [CreatedDate] [datetime] NULL,
  [ModifiedBy] [int] NULL,
  [ModifiedDate] [datetime] NULL,
  [UserSignaturePath] [varchar](1000) NULL,
  [IsVerified] [bit] NOT NULL CONSTRAINT [DF_CustomFieldValues_IsVerified] DEFAULT (0),
  [VerifiedDate] [datetime] NULL,
  [VerifiedBy] [int] NULL,
  [SignaturePublicID] [uniqueidentifier] NULL,
  CONSTRAINT [PK_CustomFieldValues] PRIMARY KEY CLUSTERED ([CustomFieldValueID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX [IX_CustomFieldValues_CustomFieldID]
  ON [dbo].[CustomFieldValues] ([CustomFieldID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CustomFieldValues_EntityID]
  ON [dbo].[CustomFieldValues] ([EntityID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[CustomFieldValues]
  ADD CONSTRAINT [FK_CustomFieldValues_CustomFieldID] FOREIGN KEY ([CustomFieldID]) REFERENCES [dbo].[CustomFields] ([CustomFieldID])
GO

ALTER TABLE [dbo].[CustomFieldValues]
  ADD CONSTRAINT [FK_CustomFieldValues_FormID] FOREIGN KEY ([CustomForm]) REFERENCES [dbo].[CustomFieldForms] ([formID])
GO

ALTER TABLE [dbo].[CustomFieldValues]
  ADD CONSTRAINT [FK_CustomFieldValues_Users] FOREIGN KEY ([VerifiedBy]) REFERENCES [dbo].[Users] ([UserID])
GO