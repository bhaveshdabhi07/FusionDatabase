CREATE TABLE [dbo].[CRMSetupOptionsAcc] (
  [AccOptionID] [int] IDENTITY,
  [OptionName] [varchar](255) NULL,
  [isComplete] [bit] NULL,
  [isHidden] [bit] NULL,
  [FormName] [varchar](200) NULL,
  [OrderRank] [int] NULL,
  CONSTRAINT [PK_CRMSetupOptionsAcc] PRIMARY KEY CLUSTERED ([AccOptionID])
)
ON [PRIMARY]
GO