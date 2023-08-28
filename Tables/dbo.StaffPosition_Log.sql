CREATE TABLE [dbo].[StaffPosition_Log] (
  [ID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [ChangedToPositionID] [int] NULL,
  [CurrentPositionID] [int] NULL,
  [UserID] [int] NULL,
  [EffectiveDate] [datetime] NULL,
  [DateChanged] [datetime] NULL,
  [DPTIsUpdated] [bit] NULL,
  [ChangedFromPositionID] [int] NULL,
  [Position] [varchar](150) NULL,
  [CurrentPosition] [varchar](150) NULL,
  [ChangeReason] [varchar](250) NULL,
  CONSTRAINT [PK_StaffPosition_Log] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO