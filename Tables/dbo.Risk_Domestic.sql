CREATE TABLE [dbo].[Risk_Domestic] (
  [DomesticID] [int] IDENTITY,
  [DateSent] [datetime] NULL,
  [ClientNo] [varchar](50) NULL,
  [PolicyNo] [varchar](50) NULL,
  [BrokerID] [int] NULL,
  [InsurerID] [int] NULL,
  [EntityAddressID] [int] NULL,
  [InuranceSum] [money] NULL,
  [AssessmentID] [int] NULL,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [SurveryorID] [int] NULL,
  [DateCreated] [datetime] NULL,
  [CreatedBy] [int] NULL,
  [AssessmentDate] [datetime] NULL,
  [DateReceived] [datetime] NULL,
  CONSTRAINT [PK_Risk_Domestic] PRIMARY KEY CLUSTERED ([DomesticID])
)
ON [PRIMARY]
GO