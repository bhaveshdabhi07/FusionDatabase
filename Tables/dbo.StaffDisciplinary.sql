CREATE TABLE [dbo].[StaffDisciplinary] (
  [StaffDisciplinaryID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [CaseName] [nvarchar](max) NULL,
  [CaseDescription] [nvarchar](max) NULL,
  [DisciplinaryTypeID] [int] NULL,
  [DisciplinaryResult] [nvarchar](max) NULL,
  [DisciplinaryStatusID] [int] NULL,
  [CreatedDate] [datetime] NULL,
  [CreatedBy] [int] NULL,
  [ModifiedDate] [datetime] NULL,
  [ModifiedBy] [int] NULL,
  [InvestigatedBy] [int] NULL,
  [DisciplinaryBoardID] [int] NULL,
  [CompanyName] [varchar](5000) NULL,
  [RequesterName] [varchar](5000) NULL,
  [ContactNumber] [varchar](50) NULL,
  [DisciplinaryOutcomeID] [int] NULL,
  [DisciplinaryRiskID] [int] NULL,
  [DisciplinaryLearning] [nvarchar](max) NULL,
  [DivID] [int] NULL,
  [OffenceDate] [datetime] NULL,
  CONSTRAINT [PK_StaffDisciplinary] PRIMARY KEY CLUSTERED ([StaffDisciplinaryID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO