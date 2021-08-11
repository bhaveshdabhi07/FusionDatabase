CREATE TABLE [dbo].[ReviewStaff] (
  [ReviewMemberID] [int] IDENTITY,
  [ReviewID] [int] NOT NULL,
  [StaffID] [int] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [Status] [varchar](100) NULL,
  [DueDate] [datetime] NULL,
  [ReviewType] [int] NULL,
  [Comments] [nvarchar](max) NULL,
  [IsNotCreated] [bit] NULL,
  [LinkedReviewID] [int] NULL,
  CONSTRAINT [PK_ReviewStaff] PRIMARY KEY CLUSTERED ([ReviewMemberID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO