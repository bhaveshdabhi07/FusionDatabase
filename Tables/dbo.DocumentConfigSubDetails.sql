CREATE TABLE [dbo].[DocumentConfigSubDetails] (
  [DocConfigSubDetailID] [int] IDENTITY,
  [DocTypeID] [int] NULL,
  [HelpText] [nvarchar](max) NULL,
  [DocumentName] [varchar](500) NULL,
  [URL] [varchar](500) NULL,
  [IsApprove] [bit] NULL,
  [IsReject] [bit] NULL,
  [IsOTPSignature] [bit] NULL,
  [IsSendOTPLink] [bit] NULL,
  [IsDigitalSignature] [bit] NULL,
  [IsSendSignatureLink] [bit] NULL,
  [IsViewAttachment] [bit] NULL,
  [IsPreviewTemplate] [bit] NULL,
  [IsRemoveAttachment] [bit] NULL,
  [IsPushToMiDocs] [bit] NULL,
  [RequiresExpiryDate] [bit] NULL,
  [RequiresManagerSignature] [bit] NOT NULL DEFAULT (0),
  CONSTRAINT [PK_DocumentConfigSubDetails] PRIMARY KEY CLUSTERED ([DocConfigSubDetailID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO