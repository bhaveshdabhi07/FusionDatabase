CREATE TABLE [dbo].[LookupTimeFrame] (
  [ID] [int] IDENTITY,
  [LookupID] [int] NULL,
  [HourValue] [decimal](18, 2) NULL,
  CONSTRAINT [PK_LookupTimeFrame] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO