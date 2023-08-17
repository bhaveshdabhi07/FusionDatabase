CREATE TABLE [dbo].[Project_Dates] (
  [ProjectDateID] [int] IDENTITY,
  [ProjectID] [int] NULL,
  [DateFrom] [datetime] NULL,
  [DateTo] [datetime] NULL,
  [Description] [varchar](500) NULL,
  [Notes] [nvarchar](max) NULL,
  [AddedBy] [int] NULL,
  [Effort] [float] NULL,
  [PriorityID] [int] NULL,
  [IsCompleted] [bit] NULL,
  [DateCompleted] [datetime] NULL,
  CONSTRAINT [PK_Project_Dates] PRIMARY KEY CLUSTERED ([ProjectDateID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO