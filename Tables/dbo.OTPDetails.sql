CREATE TABLE [dbo].[OTPDetails] (
  [OTPID] [int] IDENTITY,
  [UserID] [int] NULL,
  [OTP] [nvarchar](6) NULL,
  [Page] [nvarchar](max) NULL,
  [IsValidate] [bit] NULL,
  CONSTRAINT [PK_PayrollOTP] PRIMARY KEY CLUSTERED ([OTPID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO