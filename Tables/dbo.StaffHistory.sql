CREATE TABLE [dbo].[StaffHistory] (
  [StaffHistoryId] [int] IDENTITY,
  [StaffDetailId] [int] NULL,
  [HistoryFrom] [datetime] NULL,
  [HistoryTo] [datetime] NULL,
  [Company] [nvarchar](50) NULL,
  [Position] [nvarchar](max) NULL,
  [Duties] [nvarchar](max) NULL,
  CONSTRAINT [PK_StaffHistory] PRIMARY KEY CLUSTERED ([StaffHistoryId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO