CREATE TABLE [dbo].[JobTechnician] (
  [JobTechnicianID] [int] IDENTITY,
  [ProjectID] [int] NULL,
  [StaffID] [int] NULL,
  CONSTRAINT [PK_JobTechnician] PRIMARY KEY CLUSTERED ([JobTechnicianID])
)
ON [PRIMARY]
GO