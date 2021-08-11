CREATE TABLE [dbo].[LogBookSelection] (
  [LogBookSelectionID] [bigint] IDENTITY,
  [Col07] [varchar](2000) NULL,
  [Col08] [varchar](2000) NULL,
  [Col09] [varchar](2000) NULL,
  [Col10] [varchar](2000) NULL,
  [Col11] [varchar](2000) NULL,
  [Col12] [varchar](2000) NULL,
  [Col13] [varchar](2000) NULL,
  [Col14] [varchar](2000) NULL,
  [Col15] [varchar](2000) NULL,
  [LogBookID] [bigint] NULL,
  [FullLogEntry] [varchar](8000) NULL,
  [Col01] [varchar](2000) NULL,
  [Col02] [varchar](2000) NULL,
  [Col03] [varchar](2000) NULL,
  [Col04] [varchar](2000) NULL,
  [Col05] [varchar](2000) NULL,
  [Col06] [varchar](2000) NULL,
  CONSTRAINT [PK_LogBookSelection] PRIMARY KEY CLUSTERED ([LogBookSelectionID])
)
ON [PRIMARY]
GO