CREATE TABLE [dbo].[PanicController] (
  [ID] [int] IDENTITY,
  [ticketCreated] [bit] NULL,
  [MSISDN] [varchar](250) NULL,
  [Identifier] [varchar](250) NULL,
  [Description] [varchar](250) NULL,
  [Alerttime] [varchar](250) NULL,
  [Latitude] [varchar](250) NULL,
  [Longitude] [varchar](250) NULL,
  [Radius] [varchar](250) NULL,
  [Time] [varchar](250) NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO