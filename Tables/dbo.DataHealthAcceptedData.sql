CREATE TABLE [dbo].[DataHealthAcceptedData] (
  [DocID] [bigint] NULL,
  [Date_Created] [datetime] NULL,
  [Username] [varchar](500) NULL,
  [Doc_Type] [varchar](50) NULL,
  [Doc_No] [bigint] NULL,
  [Item_Status] [varchar](500) COLLATE Latin1_General_BIN NULL,
  [Possible_Problem] [varchar](max) NULL,
  [Recommended_Action] [varchar](500) NULL,
  [lineId] [bigint] NULL,
  [Id] [bigint] IDENTITY,
  [AcceptedDateTime] [datetime] NULL DEFAULT (getdate())
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO