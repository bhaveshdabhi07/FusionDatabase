CREATE TABLE [dbo].[ClaimStatus_Log] (
  [ID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [DocID] [bigint] NOT NULL,
  [Status] [nvarchar](500) NULL,
  [Date] [datetime] NOT NULL,
  [UserID] [int] NOT NULL,
  [CurrentStatus] [nvarchar](500) NULL,
  [Type] [nvarchar](100) NOT NULL,
  CONSTRAINT [PK_ClaimStatus_Log] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO