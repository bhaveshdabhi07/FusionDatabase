CREATE TABLE [dbo].[TripDetailCalculation] (
  [ID] [int] IDENTITY,
  [ReasonID] [int] NOT NULL,
  [IsChargeable] [bit] NOT NULL,
  [CreateAOD] [bit] NOT NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[TripDetailCalculation]
  ADD CONSTRAINT [FK_ReasonID_Lookup] FOREIGN KEY ([ReasonID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO