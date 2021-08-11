CREATE TABLE [dbo].[LogBook] (
  [LogBookID] [bigint] NOT NULL,
  [LogBookTemplateID] [int] NULL,
  [FromDocID] [bigint] NULL,
  [UserID] [int] NULL,
  [DateCreated] [datetime] NULL,
  CONSTRAINT [PK_LogBook] PRIMARY KEY CLUSTERED ([LogBookID])
)
ON [PRIMARY]
GO