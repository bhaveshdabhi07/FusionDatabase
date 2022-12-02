CREATE TABLE [dbo].[LMS_COURSE_TICKET_COST] (
  [CourseTicketID] [int] IDENTITY,
  [CourseID] [int] NULL,
  [TicketName] [varchar](800) NULL,
  [TicketDetails] [nvarchar](max) NULL,
  [TicketCostType] [varchar](50) NULL,
  [TicketCost] [float] NULL,
  [NoOfTicketsAvailable] [int] NULL,
  [ShowThisTicket] [bit] NULL,
  [GroupTicket] [bit] NULL,
  [SellTo] [varchar](5000) NULL,
  [StockID] [bigint] NULL,
  CONSTRAINT [PK_LMS_COURSE_TICKET_COST] PRIMARY KEY CLUSTERED ([CourseTicketID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO