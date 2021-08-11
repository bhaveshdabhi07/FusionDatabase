CREATE TABLE [dbo].[History] (
  [HistoryId] [int] IDENTITY,
  [StaffID] [int] NULL,
  [HistoryFrom] [datetime] NULL,
  [HistoryTo] [datetime] NULL,
  [Company] [nvarchar](50) NULL,
  [Position] [nvarchar](max) NULL,
  CONSTRAINT [PK_History] PRIMARY KEY CLUSTERED ([HistoryId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO