CREATE TABLE [dbo].[StaffCompetency] (
  [StaffCompID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [CompetencyID] [int] NULL,
  CONSTRAINT [PK_StaffCompetency] PRIMARY KEY CLUSTERED ([StaffCompID])
)
ON [PRIMARY]
GO