CREATE TABLE [dbo].[RiskRegisterOwner] (
  [RiskOwnerID] [int] IDENTITY,
  [OwnerID] [int] NULL,
  [RiskRegisterID] [int] NULL,
  [DateCreated] [datetime] NULL,
  [DateModified] [datetime] NULL,
  [IsComplete] [bit] NOT NULL CONSTRAINT [DF_RiskRegisterOwner_IsComplete] DEFAULT (0),
  [Description] [varchar](5000) NULL,
  [DueDate] [datetime] NULL,
  CONSTRAINT [PK_RiskRegisterOwner] PRIMARY KEY CLUSTERED ([RiskOwnerID])
)
ON [PRIMARY]
GO