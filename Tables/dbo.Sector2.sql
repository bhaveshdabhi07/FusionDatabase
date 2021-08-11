CREATE TABLE [dbo].[Sector2] (
  [Sec2ID] [int] IDENTITY,
  [Value] [varchar](500) NULL,
  [Sec1ID] [int] NULL,
  CONSTRAINT [PK_Sector2] PRIMARY KEY CLUSTERED ([Sec2ID])
)
ON [PRIMARY]
GO