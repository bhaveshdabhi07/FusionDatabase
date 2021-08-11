CREATE TYPE [dbo].[DevappointmentData] AS TABLE (
  [UniqueGroupID] [bigint] NULL,
  [projectID] [int] NULL,
  [ModuleID] [int] NULL,
  [Day] [varchar](1) NULL,
  [Date] [datetime] NULL,
  [ClientActivityListID] [int] NULL,
  [ClientActivityListItemID] [int] NULL,
  [GeneralDescription] [varchar](1) NULL,
  [Notes] [varchar](1) NULL,
  [NeedInvoice] [int] NULL,
  [EntityID] [int] NULL,
  [CreateUserId] [int] NULL,
  [ForUserId] [int] NULL,
  [EndDate] [datetime] NULL,
  [DevApptStatus] [int] NULL,
  [Completed] [bit] NULL
)
GO