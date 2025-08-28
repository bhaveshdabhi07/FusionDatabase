CREATE TABLE [dbo].[OTP_Messages] (
  [OTPID] [int] IDENTITY,
  [Module] [varchar](100) NULL,
  [UserID] [int] NULL,
  [DocID] [int] NULL,
  [TempID] [int] NULL,
  [DateSent] [datetime] NULL,
  [DateValidated] [datetime] NULL,
  [Status] [varchar](100) NULL,
  [OTP] [varchar](10) NULL,
  [OTPMessage] [nvarchar](max) NULL,
  [IsTemplate] [bit] NULL,
  [CellNumber] [varchar](100) NULL,
  [Signature] [image] NULL,
  CONSTRAINT [PK_OTP_Messages] PRIMARY KEY CLUSTERED ([OTPID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO