CREATE TABLE [dbo].[StatusLog] (
  [LogID] [int] IDENTITY,
  [LogDate] [datetime] NULL,
  [UserID] [int] NULL,
  [OriginalValue] [varchar](200) NOT NULL,
  [CurrentValue] [varchar](200) NULL,
  [OrderID] [int] NULL,
  [EntityID] [int] NULL,
  [OrderType] [varchar](200) NULL,
  [AssignedTo] [varchar](200) NULL,
  CONSTRAINT [PK_StatusLog] PRIMARY KEY CLUSTERED ([LogID])
)
ON [PRIMARY]
GO