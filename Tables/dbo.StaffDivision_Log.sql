CREATE TABLE [dbo].[StaffDivision_Log] (
  [ID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [ChangedToDivisionID] [int] NULL,
  [CurrentDivisionID] [int] NULL,
  [UserID] [int] NULL,
  [EffectiveDate] [datetime] NULL,
  [DateChanged] [datetime] NULL,
  [DPTIsUpdated] [bit] NULL,
  [ChangedFromDivisionID] [int] NULL,
  [Division] [varchar](150) NULL,
  [CurrentDivision] [varchar](150) NULL,
  [ChangeReason] [varchar](250) NULL,
  CONSTRAINT [PK_StaffDivision_Log] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO