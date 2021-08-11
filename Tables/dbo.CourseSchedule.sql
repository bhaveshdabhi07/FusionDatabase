CREATE TABLE [dbo].[CourseSchedule] (
  [CourseScheduleID] [int] IDENTITY,
  [AssessorID] [int] NULL,
  [Signatory1] [int] NULL,
  [Signatory2] [int] NULL,
  [CertText] [varchar](200) NULL,
  [Division] [int] NULL,
  [CourseTitle] [varchar](50) NULL,
  [PFLearnProgramID] [int] NULL,
  [TrainerID] [int] NULL,
  [VenueID] [int] NULL,
  [Confirmed] [bit] NULL,
  [Inhouse] [bit] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [Color] [bigint] NULL,
  [DocID] [int] NULL,
  [faccilitatorID] [int] NULL,
  [courselocked] [bit] NULL,
  [MediatorID] [int] NULL,
  [ExpiryDate] [datetime] NULL,
  [CertPrefix] [varchar](50) NULL,
  [StatusID] [int] NULL,
  [InspectionRep] [int] NULL,
  CONSTRAINT [PK_CourseSchedule] PRIMARY KEY CLUSTERED ([CourseScheduleID])
)
ON [PRIMARY]
GO