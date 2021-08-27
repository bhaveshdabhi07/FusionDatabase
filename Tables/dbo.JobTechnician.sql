CREATE TABLE [dbo].[JobTechnician] (
  [JobTechnicianID] [int] IDENTITY,
  [ProjectID] [int] NULL,
  [StaffID] [int] NULL,
  CONSTRAINT [PK_JobTechnician] PRIMARY KEY CLUSTERED ([JobTechnicianID])
)
ON [PRIMARY]
GO

CREATE INDEX [PK_ProjectID_JobTech]
  ON [dbo].[JobTechnician] ([ProjectID])
  ON [PRIMARY]
GO

CREATE INDEX [PK_StaffID_JobTech]
  ON [dbo].[JobTechnician] ([StaffID])
  ON [PRIMARY]
GO