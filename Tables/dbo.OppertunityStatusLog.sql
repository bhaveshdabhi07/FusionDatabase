CREATE TABLE [dbo].[OppertunityStatusLog] (
  [LogID] [int] IDENTITY,
  [oppertunityID] [bigint] NOT NULL,
  [StatusID] [int] NULL,
  [DateChanged] [datetime] NULL,
  [UserID] [bigint] NULL,
  [OldStatusID] [int] NULL,
  CONSTRAINT [PK_OppertunityStatusLog] PRIMARY KEY CLUSTERED ([LogID])
)
ON [PRIMARY]
GO