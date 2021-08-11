CREATE TABLE [dbo].[BusDetails] (
  [BusID] [int] IDENTITY,
  [BusName] [varchar](5000) NULL,
  [BusMake] [varchar](5000) NULL,
  [BusNo] [varchar](100) NULL,
  [RegistrationNo] [varchar](100) NULL,
  [NoOfSeats] [int] NULL,
  [Notes] [nvarchar](max) NULL,
  [DateAdded] [datetime] NULL,
  [AddedBy] [int] NULL,
  [DateModified] [datetime] NULL,
  [ModifiedBy] [int] NULL,
  [StatusID] [int] NULL,
  CONSTRAINT [PK_BusDetails] PRIMARY KEY CLUSTERED ([BusID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO