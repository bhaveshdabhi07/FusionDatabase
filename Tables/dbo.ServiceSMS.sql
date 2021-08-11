CREATE TABLE [dbo].[ServiceSMS] (
  [ServiceSMStID] [int] IDENTITY,
  [SMSType] [varchar](80) NOT NULL,
  [SMSTemplate] [varchar](8000) NULL
)
ON [PRIMARY]
GO