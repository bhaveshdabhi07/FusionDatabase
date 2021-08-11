CREATE TABLE [dbo].[MaxJobPerDay] (
  [Id] [int] IDENTITY,
  [DateFrom] [date] NOT NULL,
  [DateTo] [date] NOT NULL,
  [MaxJob] [int] NOT NULL,
  CONSTRAINT [PK_MaxJobPerDay] PRIMARY KEY CLUSTERED ([Id])
)
ON [PRIMARY]
GO