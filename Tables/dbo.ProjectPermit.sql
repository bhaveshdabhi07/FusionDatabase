CREATE TABLE [dbo].[ProjectPermit] (
  [ID] [int] IDENTITY,
  [PermitID] [int] NOT NULL,
  [ProjectID] [int] NOT NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[ProjectPermit]
  ADD CONSTRAINT [FK_PermitID_ProjectPermit] FOREIGN KEY ([PermitID]) REFERENCES [dbo].[Permit] ([ID])
GO

ALTER TABLE [dbo].[ProjectPermit]
  ADD CONSTRAINT [FK_ProjectID_ProjectPermit] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO