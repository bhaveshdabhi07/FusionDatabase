CREATE TABLE [dbo].[StaffDisciplinaryStatus_Log] (
  [DisciplinaryStatusLogID] [int] IDENTITY,
  [StaffDisciplinaryID] [int] NULL,
  [OldStatusID] [int] NULL,
  [StatusID] [int] NULL,
  [Date] [datetime] NULL,
  [UserID] [int] NULL,
  [DisciplinaryBoardFromID] [int] NULL,
  [DisciplinaryBoardToID] [int] NULL,
  CONSTRAINT [PK_StaffDisciplinaryStatus_Log] PRIMARY KEY CLUSTERED ([DisciplinaryStatusLogID])
)
ON [PRIMARY]
GO