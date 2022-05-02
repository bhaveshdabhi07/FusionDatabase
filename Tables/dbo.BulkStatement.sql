CREATE TABLE [dbo].[BulkStatement] (
  [StatementID] [int] IDENTITY,
  [Params] [nvarchar](4000) NULL,
  [UserID] [int] NULL,
  [DocID] [int] NULL,
  [Attachment] [int] NULL,
  [DocType] [char](100) COLLATE Latin1_General_BIN NULL,
  [Email] [nvarchar](1000) COLLATE Latin1_General_BIN NULL,
  [Sent] [bit] NULL,
  [DivID] [int] NULL,
  [EntityID] [int] NULL,
  [StatementDate] [datetime] NULL,
  [Currency] [varchar](5) NULL,
  [StartDate] [datetime] NULL,
  [AtDate] [datetime] NULL,
  CONSTRAINT [PK_BulkStatement] PRIMARY KEY CLUSTERED ([StatementID])
)
ON [PRIMARY]
GO