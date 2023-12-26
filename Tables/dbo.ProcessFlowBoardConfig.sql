CREATE TABLE [dbo].[ProcessFlowBoardConfig] (
  [ProcessFlowID] [int] IDENTITY,
  [Module] [varchar](100) NULL,
  [BoardFromID] [int] NULL,
  [BoardFromStatusID] [int] NULL,
  [BoardToID] [int] NULL,
  [BoardToStatusID] [int] NULL,
  [IsDealStatus] [bit] NULL,
  CONSTRAINT [PK_ProcessFlowBoardConfig] PRIMARY KEY CLUSTERED ([ProcessFlowID])
)
ON [PRIMARY]
GO