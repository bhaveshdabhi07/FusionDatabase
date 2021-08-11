CREATE TABLE [dbo].[ImportLeads] (
  [TempID] [int] IDENTITY NOT FOR REPLICATION,
  [DIVISION] [nvarchar](255) NULL,
  [COMPANY] [nvarchar](255) NULL,
  [CONTACT FIRST NAME] [nvarchar](255) NULL,
  [CONTACT SURNAME] [nvarchar](255) NULL,
  [PHONE 1] [nvarchar](255) NULL,
  [PHONE 2] [nvarchar](255) NULL,
  [CELL] [nvarchar](255) NULL,
  [EMAIL] [nvarchar](255) NULL,
  [POSITION] [nvarchar](255) NULL,
  [INDUSTRY] [nvarchar](255) NULL,
  [REGION] [nvarchar](255) NULL,
  [LEAD FROM] [nvarchar](255) NULL,
  [STATUS] [nvarchar](255) NULL,
  [NEXT CONTACT DATE] [nvarchar](255) NULL,
  [LAST CONTACT DATE] [nvarchar](255) NULL,
  [NEXT ACTION] [nvarchar](255) NULL,
  [INITIAL AMOUNT (RANDS)] [nvarchar](255) NULL,
  [SALES CONSULTANT] [nvarchar](255) NULL,
  [COMMISSION %] [nvarchar](255) NULL,
  [SUB CONSULTANT] [nvarchar](255) NULL,
  [SUB COMMISION %] [nvarchar](255) NULL,
  CONSTRAINT [PK_ImportLeads] PRIMARY KEY CLUSTERED ([TempID])
)
ON [PRIMARY]
GO