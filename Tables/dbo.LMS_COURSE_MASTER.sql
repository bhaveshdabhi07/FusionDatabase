CREATE TABLE [dbo].[LMS_COURSE_MASTER] (
  [CourseID] [int] IDENTITY,
  [CourseName] [varchar](8000) NULL,
  [Description] [nvarchar](max) NULL,
  [AttendeeInstruction] [nvarchar](max) NULL,
  [EventImage] [varchar](8000) NULL,
  [EventAttachment] [varchar](8000) NULL,
  [Address1] [varchar](500) NULL,
  [Address2] [varchar](500) NULL,
  [Address3] [varchar](500) NULL,
  [Code] [varchar](50) NULL,
  [City] [varchar](500) NULL,
  [State] [varchar](500) NULL,
  [Country] [varchar](500) NULL,
  [MaxEventSize] [int] NULL,
  [StatusID] [int] NULL,
  [CourseTypeID] [int] NULL,
  [Notes] [nvarchar](max) NULL,
  [VenueID] [int] NULL,
  [CreatedBy] [int] NULL,
  [CreatedDate] [datetime] NULL,
  [ModifiedBy] [int] NULL,
  [ModifiedDate] [datetime] NULL,
  CONSTRAINT [PK_EMS_COURSE_MASTER] PRIMARY KEY CLUSTERED ([CourseID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO