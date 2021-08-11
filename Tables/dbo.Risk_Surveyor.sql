CREATE TABLE [dbo].[Risk_Surveyor] (
  [RiskSurveyorID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [AppointmentTime] [datetime] NULL,
  [YouOnTime] [bit] NULL,
  [ClientOnTime] [bit] NULL,
  [SurveyWhom] [varchar](200) NULL,
  [CoOperative] [bit] NULL,
  [CoOpReason] [varchar](200) NULL,
  [HomeMaintenance] [text] NULL,
  [Comments] [bit] NULL,
  [CommentsDetails] [text] NULL,
  [Impression] [text] NULL,
  [SurveyorID] [int] NULL,
  [SupervisorID] [int] NULL,
  [KMTravelled] [varchar](200) NULL,
  [isDebitOrder] [bit] NULL,
  [Actions] [text] NULL,
  [CreatedBy] [int] NULL,
  [ModifiedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [DateModified] [datetime] NULL,
  CONSTRAINT [PK_Risk_Surveyor] PRIMARY KEY CLUSTERED ([RiskSurveyorID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO