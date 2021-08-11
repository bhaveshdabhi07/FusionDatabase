CREATE TABLE [dbo].[Seminars] (
  [seminarid] [int] IDENTITY,
  [CPDpoints] [varchar](50) NULL,
  [Cost] [money] NULL,
  [SeminarType] [text] NULL,
  [seminarName] [text] NULL,
  [date] [datetime] NULL,
  [Duration] [varchar](50) NULL,
  [Location] [text] NULL,
  [Venue] [text] NULL,
  [ValidationNo] [varchar](50) NULL,
  CONSTRAINT [PK_Seminars] PRIMARY KEY CLUSTERED ([seminarid])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO