CREATE TABLE [dbo].[LinkedTicketMapping] (
  [LinkTicketMappingID] [int] IDENTITY,
  [TicketID] [int] NULL,
  [LinkedTicketID] [int] NULL,
  CONSTRAINT [PK_LinkedTicketMapping] PRIMARY KEY CLUSTERED ([LinkTicketMappingID])
)
ON [PRIMARY]
GO