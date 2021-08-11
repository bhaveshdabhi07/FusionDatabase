CREATE TABLE [dbo].[MailLog] (
  [EntryID] [int] NOT NULL,
  [UserID] [int] NOT NULL,
  [Recipients] [varchar](50) NULL,
  [Sender] [varchar](50) NULL,
  [Folder] [varchar](1) NULL,
  [Subject] [varchar](50) NULL,
  [Date] [char](10) NULL,
  PRIMARY KEY CLUSTERED ([EntryID])
)
ON [PRIMARY]
GO