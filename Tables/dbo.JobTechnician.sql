CREATE TABLE [dbo].[JobTechnician] (
  [JobTechnicianID] [int] IDENTITY,
  [ProjectID] [int] NULL,
  [StaffID] [int] NULL,
  [IsTechnician] [bit] NOT NULL DEFAULT (1),
  [IsEngineer] [bit] NOT NULL DEFAULT (0),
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

ALTER TABLE [dbo].[JobTechnician]
  ADD CONSTRAINT [FK_JobTechnician_Projects] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO

ALTER TABLE [dbo].[JobTechnician]
  ADD CONSTRAINT [FK_JobTechnician_Staff] FOREIGN KEY ([StaffID]) REFERENCES [dbo].[Staff] ([StaffID])
GO