CREATE TYPE [dbo].[RegisterType] AS TABLE (
  [ID] [int] NOT NULL,
  [Firstname] [nvarchar](50) NULL,
  [Surname] [nvarchar](50) NULL,
  [Email] [nvarchar](100) NULL,
  [MobileNo] [nvarchar](20) NULL,
  [Password] [nvarchar](max) NULL,
  [CreatedDate] [datetime] NULL,
  [DepartmentID] [int] NULL,
  [RegionID] [int] NULL,
  [HowDidYouHereAboutUs] [int] NULL
)
GO