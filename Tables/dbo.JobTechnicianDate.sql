CREATE TABLE [dbo].[JobTechnicianDate] (
  [Id] [int] IDENTITY,
  [DateFrom] [date] NOT NULL,
  [DateTo] [date] NOT NULL,
  [TechnicianID] [int] NOT NULL,
  CONSTRAINT [PK_JobTechnicianDate] PRIMARY KEY CLUSTERED ([Id])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[JobTechnicianDate]
  ADD CONSTRAINT [FK_JobTechnicianDate_Staff] FOREIGN KEY ([TechnicianID]) REFERENCES [dbo].[Staff] ([StaffID])
GO