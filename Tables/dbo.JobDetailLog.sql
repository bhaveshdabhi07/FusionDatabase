CREATE TABLE [dbo].[JobDetailLog] (
  [ID] [int] IDENTITY,
  [JobID] [int] NULL,
  [Type] [nvarchar](50) NULL,
  [OldValue] [nvarchar](max) NULL,
  [NewValue] [nvarchar](max) NULL,
  [Date] [datetime] NULL,
  [UserID] [int] NULL,
  CONSTRAINT [PK_JobDetailLog] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO