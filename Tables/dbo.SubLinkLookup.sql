CREATE TABLE [dbo].[SubLinkLookup] (
  [SubLinkLookupID] [int] IDENTITY,
  [Class] [varchar](500) NULL,
  [Value] [nvarchar](max) COLLATE Latin1_General_BIN NULL,
  [LinkedTo] [int] NULL,
  [IsLinkedLookup] [bit] NULL,
  PRIMARY KEY CLUSTERED ([SubLinkLookupID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO