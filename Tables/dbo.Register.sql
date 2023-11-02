CREATE TABLE [dbo].[Register] (
  [ID] [int] IDENTITY,
  [Firstname] [nvarchar](50) NULL,
  [Surname] [nvarchar](50) NULL,
  [Email] [nvarchar](100) NULL,
  [MobileNo] [nvarchar](20) NULL,
  [Password] [nvarchar](max) NULL,
  [CreatedDate] [datetime] NULL,
  [UserLevelID] [int] NULL,
  [ResetPasswordGUID] [uniqueidentifier] NULL,
  [HasCriminalRecord] [bit] NULL,
  [AllowCriminialRecord] [bit] NULL,
  [RegionID] [int] NULL,
  [DepartmentID] [int] NULL,
  [HowDidYouHereAboutUs] [int] NULL,
  [WelcomeDisplayed] [bit] NULL,
  [CreatedBy] [int] NULL,
  CONSTRAINT [PK_Register] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO