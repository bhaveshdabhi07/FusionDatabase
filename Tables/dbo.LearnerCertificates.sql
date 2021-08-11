CREATE TABLE [dbo].[LearnerCertificates] (
  [LearnerCertificateID] [int] IDENTITY,
  [LearnerID] [int] NULL,
  [CertificateName] [varchar](100) NULL,
  [CertificateNum] [varchar](100) NULL,
  [ExpiryDate] [datetime] NULL,
  [IssueDate] [datetime] NULL,
  [CourseScheduleEnrolementID] [int] NULL,
  [EndDate] [datetime] NULL
)
ON [PRIMARY]
GO