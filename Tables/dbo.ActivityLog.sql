CREATE TABLE [dbo].[ActivityLog] (
  [ID] [int] IDENTITY,
  [CallLogID] [int] NULL,
  [AssessmentID] [int] NULL,
  [OrderID] [int] NULL,
  [AppointmentID] [int] NULL,
  [DateCaptured] [datetime] NULL,
  [Type] [varchar](200) NULL,
  [AddedBy] [int] NULL,
  [Notes] [varchar](1500) NULL,
  [AssignedTo] [varchar](250) NULL
)
ON [PRIMARY]
GO