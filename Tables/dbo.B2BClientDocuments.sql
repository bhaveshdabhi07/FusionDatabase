CREATE TABLE [dbo].[B2BClientDocuments] (
  [B2BDocID] [int] IDENTITY,
  [ClientID] [int] NULL,
  [Name] [nvarchar](300) NULL,
  [Path] [nvarchar](500) NULL,
  [DocTypeID] [int] NULL,
  [Keywords] [varchar](200) NULL,
  [Description] [varchar](4000) NULL,
  CONSTRAINT [PK_B2BClientDocuments] PRIMARY KEY CLUSTERED ([B2BDocID])
)
ON [PRIMARY]
GO