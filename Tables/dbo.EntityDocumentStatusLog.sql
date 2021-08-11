CREATE TABLE [dbo].[EntityDocumentStatusLog] (
  [EntityDocumentStatusLogID] [bigint] IDENTITY,
  [EntityDocumentID] [bigint] NULL,
  [UserID] [int] NULL,
  [CheckedOutToInternalStaff] [bit] NULL,
  [StaffID] [int] NULL,
  [EntityContactID] [int] NULL,
  [DocStatusChangeDate] [datetime] NULL,
  [DocStatusID] [int] NULL,
  CONSTRAINT [PK_EntityDocumentCheckOut] PRIMARY KEY CLUSTERED ([EntityDocumentStatusLogID])
)
ON [PRIMARY]
GO