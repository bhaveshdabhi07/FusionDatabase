CREATE TABLE [dbo].[OnboardValidation] (
  [OnboardValidationID] [int] IDENTITY,
  [StaffDetailID] [int] NULL,
  [Validation] [nvarchar](max) NULL,
  [ValidationDatetime] [datetime] NULL,
  [ValidationMessage] [nvarchar](max) NULL,
  CONSTRAINT [PK_OnboardValidation] PRIMARY KEY CLUSTERED ([OnboardValidationID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO