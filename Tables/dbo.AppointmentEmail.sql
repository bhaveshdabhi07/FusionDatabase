CREATE TABLE [dbo].[AppointmentEmail] (
  [RecordID] [int] IDENTITY,
  [AppointmentID] [bigint] NOT NULL,
  [Datecaptured] [datetime] NOT NULL CONSTRAINT [DF_AppintmentEmail_Datecaptured] DEFAULT (getdate()),
  [Issent] [bit] NULL,
  [Datesent] [datetime] NULL,
  [Attendees] [nvarchar](1000) NULL,
  [IsCancel] [bit] NULL,
  CONSTRAINT [PK_AppintmentEmail] PRIMARY KEY CLUSTERED ([RecordID])
)
ON [PRIMARY]
GO