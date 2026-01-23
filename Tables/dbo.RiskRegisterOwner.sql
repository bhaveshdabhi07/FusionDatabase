CREATE TABLE [dbo].[RiskRegisterOwner] (
  [RiskOwnerID] [int] IDENTITY,
  [OwnerID] [int] NULL,
  [RiskRegisterID] [int] NULL,
  [DateCreated] [datetime] NULL,
  [DateModified] [datetime] NULL,
  [IsComplete] [bit] NULL,
  [Description] [varchar](max) NULL,
  [DueDate] [datetime] NULL,
  CONSTRAINT [PK_RiskRegisterOwner] PRIMARY KEY CLUSTERED ([RiskOwnerID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO