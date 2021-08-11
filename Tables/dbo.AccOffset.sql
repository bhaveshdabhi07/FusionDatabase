CREATE TABLE [dbo].[AccOffset] (
  [DocID] [int] IDENTITY,
  [ToAmount] [money] NULL,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [EntityIDFrom] [int] NULL,
  [EntityIDTo] [int] NULL,
  [DateCompleted] [datetime] NULL,
  [IsComplete] [bit] NULL,
  [Ref] [varchar](50) NULL,
  [FromAmount] [money] NULL
)
ON [PRIMARY]
GO