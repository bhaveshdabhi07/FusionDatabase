CREATE TABLE [dbo].[LMS_COURCE_ATTENDEE] (
  [AttendeeID] [int] IDENTITY,
  [CourceTicketID] [int] NULL,
  [CourceDateID] [int] NULL,
  [Firstname] [varchar](1000) NULL,
  [Surname] [varchar](1000) NULL,
  [GenderID] [int] NULL,
  [Initials] [varchar](50) NULL,
  [TitleID] [int] NULL,
  [IDPassportNo] [varchar](500) NULL,
  [RaceID] [int] NULL,
  [EmployerName] [varchar](1000) NULL,
  [EmployeeNo] [nchar](10) NULL,
  [WorkAddress] [nvarchar](max) NULL,
  [WorkAddressCode] [varchar](50) NULL,
  [PostalAddress] [nvarchar](max) NULL,
  [PostalAddressCode] [varchar](50) NULL,
  [HomeTelNo] [varchar](20) NULL,
  [WorkTelNo] [varchar](20) NULL,
  [MobileNo] [varchar](20) NULL,
  [AlternateNo] [varchar](20) NULL,
  [Email] [varchar](100) NULL,
  [EmergencyContactNumber] [varchar](20) NULL,
  [EmergencyContactName] [varchar](500) NULL,
  CONSTRAINT [PK_LMS_COURCE_ATTENDEE] PRIMARY KEY CLUSTERED ([AttendeeID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO