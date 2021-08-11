CREATE TABLE [dbo].[ContactBillTemplateDetails] (
  [DetailID] [bigint] IDENTITY,
  [EntitycontactID] [int] NULL,
  [BillTemplateID] [int] NULL,
  [AssessmentTypeID] [int] NULL,
  [isDefault] [bit] NULL,
  PRIMARY KEY CLUSTERED ([DetailID])
)
ON [PRIMARY]
GO