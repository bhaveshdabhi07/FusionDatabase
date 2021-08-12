SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Audit_Log]
(
@Filter int = null,
@Description varchar(5000) = null,
@FromDate datetime = null,
@ToDate datetime = null,
@Module varchar(5000) = null,
@DocID int = null
)
AS
select 
'AuditLog' as Type,
al.FormName as TableName,
al.RecordID as TableID,
al.FieldName,
al.OldValue,
al.NewValue,
al.UserID as UpdatedBy,
al.LogDate as UpdatedDate,
al.LogDate as StartDate,
al.RecordID as ReferenceID,
u.FirstName + ' ' +u.Surname as UpdatedByName,
s.StaffPicture as UpdatedByPicture
from AuditTrail al
left join Users u on al.UserID = u.UserID
left join Staff s on u.StaffID = s.StaffID
where
(@Module is null OR al.RefNo = @Module)
AND (@DocID is null OR al.RecordID = @DocID)
AND (@FromDate is null OR CAST(al.LogDate as DATE) >= CAST(@FromDate as DATE))
AND (@ToDate is null OR CAST(al.LogDate as DATE) <= CAST(@ToDate as DATE))
AND (@Description is null OR al.FormName LIKE '%'+@Description+'%' OR al.FieldName LIKE '%'+@Description+'%'
	OR (al.OldValue) LIKE '%'+@Description+'%' OR al.NewValue LIKE '%'+@Description+'%')
AND (@Filter IS NULL OR @Filter = 0 OR al.LogDate >= DATEADD(day, -@Filter, GetDate()))
order by al.LogDate desc
GO