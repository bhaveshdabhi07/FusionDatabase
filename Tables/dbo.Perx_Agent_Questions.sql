CREATE TABLE [dbo].[Perx_Agent_Questions] (
  [AgentQuestionID] [int] IDENTITY,
  [AgentRefNum] [varchar](100) NULL,
  [AgentFirstName] [varchar](500) NULL,
  [AgentSurName] [varchar](500) NULL,
  [DivisionID] [int] NULL,
  [BusUnit] [int] NULL,
  [Answer1] [bit] NULL,
  [Answer2] [bit] NULL,
  [Answer3] [bit] NULL,
  [Answer4] [varchar](5000) NULL,
  [Answer5] [varchar](5000) NULL,
  [Answer6] [varchar](max) NULL,
  [AgentID] [int] NULL,
  [Answer7] [bit] NULL,
  [CapturedDate] [datetime] NULL,
  CONSTRAINT [PK_Perx_Agent_Questions] PRIMARY KEY CLUSTERED ([AgentQuestionID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO