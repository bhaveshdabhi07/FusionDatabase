CREATE TABLE [dbo].[StaffDoc] (
  [StaffDocId] [int] IDENTITY,
  [StaffDetailId] [int] NULL,
  [LabelName] [nvarchar](max) NULL,
  [FileName] [nvarchar](max) NULL,
  [Description] [nvarchar](max) NULL,
  [DocumentTypeId] [int] NULL,
  [DateAdded] [datetime] NULL,
  [IsSigned] [bit] NULL,
  [IsCorrect] [bit] NULL,
  [OnboardingID] [int] NULL,
  [DocumentTemplateID] [int] NULL,
  [ModifiedBy] [int] NULL,
  [ExpiryDate] [datetime] NULL,
  [RequiresManagerSignature] [bit] NOT NULL DEFAULT (0),
  CONSTRAINT [PK_StaffDoc] PRIMARY KEY CLUSTERED ([StaffDocId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO