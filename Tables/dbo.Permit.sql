CREATE TABLE [dbo].[Permit] (
  [ID] [int] IDENTITY,
  [PermitTypeID] [int] NOT NULL,
  [PermitValue] [varchar](100) NULL,
  [ExpiryDate] [datetime] NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[Permit]
  ADD CONSTRAINT [FK_PermittypeID_lookup] FOREIGN KEY ([PermitTypeID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO