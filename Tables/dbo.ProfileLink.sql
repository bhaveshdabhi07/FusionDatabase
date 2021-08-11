CREATE TABLE [dbo].[ProfileLink] (
  [ProfileLinkID] [bigint] IDENTITY,
  [ProfileID] [int] NULL,
  [BaseTable] [varchar](100) NULL,
  [LinkID] [bigint] NULL,
  CONSTRAINT [PK_ProfileLink] PRIMARY KEY CLUSTERED ([ProfileLinkID])
)
ON [PRIMARY]
GO