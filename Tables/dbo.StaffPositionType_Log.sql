CREATE TABLE [dbo].[StaffPositionType_Log] (
  [ID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [ChangedToPositionTypeID] [int] NULL,
  [CurrentPositionTypeID] [int] NULL,
  [UserID] [int] NULL,
  [EffectiveDate] [datetime] NULL,
  [DateChanged] [datetime] NULL,
  [DPTIsUpdated] [bit] NULL,
  [ChangedFromPositionTypeID] [int] NULL,
  [PositionType] [varchar](150) NULL,
  [CurrentPositionType] [varchar](150) NULL,
  [ChangeReason] [varchar](250) NULL,
  CONSTRAINT [PK_StaffPositionType_Log] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO