CREATE TABLE [dbo].[RiskRegister_Log] (
  [ID] [int] IDENTITY,
  [RiskRegisterID] [int] NULL,
  [Type] [varchar](50) NULL,
  [OldValue] [varchar](200) NULL,
  [NewValue] [varchar](200) NULL,
  [Date] [datetime] NULL,
  [UserID] [int] NULL,
  CONSTRAINT [PK_RiskRegister_Log] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[RiskRegister_Log]
  ADD CONSTRAINT [FK_RiskRegister_Log_RiskRegister] FOREIGN KEY ([RiskRegisterID]) REFERENCES [dbo].[RiskRegister] ([RiskRegisterID])
GO