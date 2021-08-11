CREATE TABLE [dbo].[PT_DealOfMonth] (
  [DealID] [int] IDENTITY,
  [DealName] [varchar](500) NULL,
  [Target] [float] NULL,
  [Actual] [float] NULL,
  CONSTRAINT [PK_PT_DealOfMonth] PRIMARY KEY CLUSTERED ([DealID])
)
ON [PRIMARY]
GO