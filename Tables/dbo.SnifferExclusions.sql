CREATE TABLE [dbo].[SnifferExclusions] (
  [exclusionID] [int] IDENTITY,
  [emailID] [int] NULL,
  [exclusionSubject] [varchar](8000) NULL,
  [exclusionBody] [varchar](8000) NULL,
  [AndOr] [bit] NULL,
  CONSTRAINT [PK_SnifferExclusions] PRIMARY KEY CLUSTERED ([exclusionID])
)
ON [PRIMARY]
GO