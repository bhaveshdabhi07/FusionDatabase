CREATE TABLE [dbo].[StaffSilo_Log] (
  [ID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [ChangedToStaffSiloID] [int] NULL,
  [CurrentStaffSiloID] [int] NULL,
  [UserID] [int] NULL,
  [EffectiveDate] [datetime] NULL,
  [DateChanged] [datetime] NULL,
  [DPTIsUpdated] [bit] NULL,
  [ChangedFromStaffSiloID] [int] NULL,
  [StaffSilo] [varchar](150) NULL,
  [CurrentStaffSilo] [varchar](150) NULL,
  [ChangeReason] [varchar](250) NULL,
  CONSTRAINT [PK_StaffSilo_Log] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO