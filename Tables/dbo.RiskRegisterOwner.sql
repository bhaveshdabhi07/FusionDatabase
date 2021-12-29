CREATE TABLE [dbo].[RiskRegisterOwner] (
  [RiskOwnerID] [int] IDENTITY,
  [OwnerID] [int] NULL,
  [RiskRegisterID] [int] NULL,
  CONSTRAINT [PK_RiskRegisterOwner] PRIMARY KEY CLUSTERED ([RiskOwnerID])
)
ON [PRIMARY]
GO