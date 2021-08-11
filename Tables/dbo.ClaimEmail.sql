CREATE TABLE [dbo].[ClaimEmail] (
  [ClaimEmailID] [int] IDENTITY,
  [DocID] [bigint] NULL,
  [IsSent] [bit] NULL,
  CONSTRAINT [PK_ClaimEmail] PRIMARY KEY CLUSTERED ([ClaimEmailID])
)
ON [PRIMARY]
GO