CREATE TABLE [dbo].[AccSignature] (
  [SignatureID] [bigint] IDENTITY,
  [DocID] [bigint] NULL,
  [DocType] [varchar](100) NULL,
  [SignaturePath] [varchar](max) NULL,
  [PrintName] [varchar](max) NULL,
  [SignatureDate] [datetime] NULL,
  CONSTRAINT [PK_AccSignature] PRIMARY KEY CLUSTERED ([SignatureID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO