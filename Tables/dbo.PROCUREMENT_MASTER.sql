CREATE TABLE [dbo].[PROCUREMENT_MASTER] (
  [DocID] [bigint] IDENTITY,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [DateModified] [datetime] NULL,
  [DateCompleted] [datetime] NULL,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [ContractValue] [int] NULL,
  [StatusID] [int] NULL
)
ON [PRIMARY]
GO