CREATE TABLE [dbo].[TripDetailCalculation] (
  [ID] [int] IDENTITY,
  [ReasonID] [int] NOT NULL,
  [IsChargeable] [bit] NOT NULL,
  [CreateAOD] [bit] NOT NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO