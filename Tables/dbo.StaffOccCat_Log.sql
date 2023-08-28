CREATE TABLE [dbo].[StaffOccCat_Log] (
  [ID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [ChangedToOccCatID] [int] NULL,
  [CurrentOccCatID] [int] NULL,
  [UserID] [int] NULL,
  [EffectiveDate] [datetime] NULL,
  [DateChanged] [datetime] NULL,
  [DPTIsUpdated] [bit] NULL,
  [ChangedFromOccCatID] [int] NULL,
  [OccupationalCategory] [varchar](500) NULL,
  [CurrentOccupationalCategory] [varchar](500) NULL,
  [ChangeReason] [varchar](250) NULL,
  CONSTRAINT [PK_StaffOccCat_Log] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO