CREATE TABLE [dbo].[StaffPaypoint_Log] (
  [ID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [ChangedToPaypointID] [int] NULL,
  [CurrentPaypointID] [int] NULL,
  [UserID] [int] NULL,
  [EffectiveDate] [datetime] NULL,
  [DateChanged] [datetime] NULL,
  [DPTIsUpdated] [bit] NULL,
  [ChangedFromPaypointID] [int] NULL,
  [Paypoint] [varchar](150) NULL,
  [CurrentPaypoint] [varchar](150) NULL,
  [ChangeReason] [varchar](250) NULL,
  CONSTRAINT [PK_StaffPaypoint_Log] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO