SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

Create Procedure [dbo].[SP_Staff_Document_List]
(@Start BIGINT = null,
@Length BIGINT = null,
@SortColumn AS INT = null,
@SortDir AS NVARCHAR(10) = null,
@StaffDetailId AS INT = null)
as
Begin
select COUNT(*) OVER () AS ROW_COUNT,sd.*,sdt.Value DocumentTypeName from StaffDoc sd
left join Lookup sdt on sd.DocumentTypeId=sdt.LookupID
where sd.StaffDetailId=@StaffDetailId
End
GO