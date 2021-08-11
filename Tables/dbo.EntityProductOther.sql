CREATE TABLE [dbo].[EntityProductOther] (
  [EntityProductID] [int] IDENTITY NOT FOR REPLICATION,
  [TypeID] [int] NULL,
  [MakeModel] [varchar](50) NULL,
  [ContractTypeID] [int] NULL,
  [Supplier] [varchar](50) NULL,
  [FinanceCompany] [varchar](50) NULL,
  [StartDate] [datetime] NULL,
  [ExpiryDate] [datetime] NULL,
  [Amount] [money] NULL,
  [Notes] [varchar](8000) NULL,
  [EntityID] [int] NULL,
  [LeadID] [int] NULL,
  [RentalAmount] [money] NULL,
  [Escalation] [varchar](50) NULL,
  [ServiceProvider] [varchar](50) NULL,
  [GoldMIne] [varchar](50) NULL,
  [Remind] [bit] NULL,
  [ReminderDate] [datetime] NULL,
  [CreatedbyID] [int] NULL,
  [CreatedDate] [datetime] NULL,
  [ModifiedbyID] [int] NULL,
  [ModifiedDate] [datetime] NULL,
  CONSTRAINT [PK_EntityProductOther] PRIMARY KEY CLUSTERED ([EntityProductID])
)
ON [PRIMARY]
GO