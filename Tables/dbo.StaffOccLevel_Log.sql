CREATE TABLE [dbo].[StaffOccLevel_Log] (
  [ID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [ChangedToOccLevelID] [int] NULL,
  [CurrentOccLevelID] [int] NULL,
  [UserID] [int] NULL,
  [EffectiveDate] [datetime] NULL,
  [DateChanged] [datetime] NULL,
  [DPTIsUpdated] [bit] NULL,
  [ChangedFromOccLevelID] [int] NULL,
  [OccupationalLevel] [varchar](500) NULL,
  [CurrentOccupationalLevel] [varchar](500) NULL,
  [ChangeReason] [varchar](250) NULL,
  CONSTRAINT [PK_StaffOccLevel_Log] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO