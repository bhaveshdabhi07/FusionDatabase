CREATE TABLE [dbo].[Sector4] (
  [Sec4ID] [int] IDENTITY,
  [Value] [varchar](500) NULL,
  [Sec3ID] [int] NULL,
  CONSTRAINT [PK_Sector4] PRIMARY KEY CLUSTERED ([Sec4ID])
)
ON [PRIMARY]
GO