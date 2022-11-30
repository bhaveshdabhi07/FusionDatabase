CREATE TABLE [dbo].[LMS_ATTANDEE_LINK] (
  [LinkID] [int] IDENTITY,
  [DocID] [int] NULL,
  [Type] [varchar](50) NULL,
  [CourceTicketID] [int] NULL,
  [CourceDateID] [int] NULL,
  CONSTRAINT [PK_LMS_ATTANDEE_LINK] PRIMARY KEY CLUSTERED ([LinkID])
)
ON [PRIMARY]
GO