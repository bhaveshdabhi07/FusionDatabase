CREATE TABLE [dbo].[AccommodationContact] (
  [AccommodationContactID] [int] IDENTITY,
  [EntityContactID] [int] NULL,
  [AccommodationID] [int] NULL,
  [Datecaptured] [datetime] NULL CONSTRAINT [DF_AccommodationContact_Datecaptured] DEFAULT (getdate()),
  [DateFrom] [datetime] NULL,
  [DateTo] [datetime] NULL,
  [Status] [varchar](50) NULL,
  [CheckedinDate] [datetime] NULL,
  [CheckedoutDate] [datetime] NULL,
  [Iscomplete] [bit] NULL,
  CONSTRAINT [PK_AccommodationContact] PRIMARY KEY CLUSTERED ([AccommodationContactID])
)
ON [PRIMARY]
GO