CREATE TABLE [dbo].[Sector3] (
  [Sec3ID] [int] IDENTITY,
  [Value] [varchar](500) NULL,
  [Sec2ID] [int] NULL,
  CONSTRAINT [PK_Sector3] PRIMARY KEY CLUSTERED ([Sec3ID])
)
ON [PRIMARY]
GO