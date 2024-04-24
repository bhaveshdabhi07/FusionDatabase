CREATE TABLE [dbo].[StaffCalendarLinkDocs] (
  [ID] [int] IDENTITY,
  [StaffCalendarID] [int] NULL,
  [DebtorMasterID] [bigint] NULL,
  [CreditorMasterID] [bigint] NULL,
  [ExpenditureMasterID] [bigint] NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO