CREATE TABLE [dbo].[SubLinkLookup] (
  [SubLinkLookupID] [int] IDENTITY,
  [Class] [varchar](500) NULL,
  [Value] [varchar](500) NULL,
  [LinkedTo] [int] NULL,
  [IsLinkedLookup] [bit] NULL,
  PRIMARY KEY CLUSTERED ([SubLinkLookupID])
)
ON [PRIMARY]
GO