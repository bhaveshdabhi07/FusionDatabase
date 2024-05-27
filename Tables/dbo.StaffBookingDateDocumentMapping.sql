CREATE TABLE [dbo].[StaffBookingDateDocumentMapping] (
  [MappingID] [int] IDENTITY,
  [EntityDocumentID] [int] NULL,
  [BookingStaffID] [int] NULL,
  [BookingDateID] [int] NULL,
  CONSTRAINT [PK_StaffBookingDateDocumentMapping] PRIMARY KEY CLUSTERED ([MappingID])
)
ON [PRIMARY]
GO