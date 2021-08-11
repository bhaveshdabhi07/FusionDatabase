CREATE TABLE [dbo].[GoogleAppointmentLog] (
  [GoogleApptLogID] [int] IDENTITY,
  [FusionApptID] [bigint] NULL,
  [GoogleApptID] [varchar](150) NULL,
  CONSTRAINT [PK_GoogleAppointmentLog] PRIMARY KEY CLUSTERED ([GoogleApptLogID])
)
ON [PRIMARY]
GO