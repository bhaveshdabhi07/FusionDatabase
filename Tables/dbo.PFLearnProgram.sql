CREATE TABLE [dbo].[PFLearnProgram] (
  [PFLearnProgramID] [int] IDENTITY,
  [QualificationID] [int] NULL,
  [DefaultFee] [money] NULL,
  [SDPRegNo] [varchar](50) NULL,
  [SDPExpiry] [datetime] NULL,
  [StatusID] [int] NULL,
  [Status] [varchar](50) NULL,
  [Code] [varchar](50) NULL,
  [CertificateText1] [varchar](200) NULL,
  [CertificateText2] [varchar](200) NULL,
  [ProgName] [varchar](150) NULL,
  [Type] [varchar](150) NULL,
  [Starttime] [datetime] NULL,
  [Endtime] [datetime] NULL,
  [Duration] [int] NULL,
  [MinLearners] [int] NULL,
  [MaxLearners] [int] NULL,
  [EntityContactID] [int] NULL,
  CONSTRAINT [PK_PFLearnProgram] PRIMARY KEY CLUSTERED ([PFLearnProgramID])
)
ON [PRIMARY]
GO