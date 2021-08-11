CREATE TABLE [dbo].[CourseCompany] (
  [CompanyCourseID] [int] IDENTITY,
  [CourseID] [int] NULL,
  [CreatedBy] [int] NULL,
  [ModifiedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [ModifiedDate] [datetime] NULL,
  [Students] [int] NULL,
  [entityID] [int] NULL,
  [Status] [varchar](50) NULL,
  [DocID] [int] NULL,
  [Collect] [bit] NULL,
  [Delivery] [bit] NULL,
  [SalesOrderID] [int] NULL,
  [InvoiceNum] [varchar](50) NULL,
  [SpecialArrangements] [varchar](500) NULL,
  [DeliveryAddress] [varchar](500) NULL,
  [Dispatched] [bit] NULL,
  [LabelDetail] [varchar](500) NULL,
  [EntityContactID] [int] NULL,
  CONSTRAINT [PK_CourseCompany] PRIMARY KEY CLUSTERED ([CompanyCourseID])
)
ON [PRIMARY]
GO