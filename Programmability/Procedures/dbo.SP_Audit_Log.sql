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
al.Operation,
al.TableName,
al.TableID,
al.FieldName,
al.OldValue,
al.NewValue,
al.UpdatedBy,
al.UpdatedDate,
al.UpdatedDate as StartDate,
al.ReferenceID,
u.FirstName + ' ' +u.Surname as UpdatedByName,
s.StaffPicture as UpdatedByPicture
from GlobAuditLog al
left join Users u on al.UpdatedBy = u.UserID
left join Staff s on u.StaffID = s.StaffID
where
(@Module is null OR al.Module = @Module)
AND (@DocID is null OR al.ReferenceID = @DocID)
AND (@FromDate is null OR CAST(al.UpdatedDate as DATE) >= CAST(@FromDate as DATE))
AND (@ToDate is null OR CAST(al.UpdatedDate as DATE) <= CAST(@ToDate as DATE))
AND (@Description is null OR al.TableName LIKE '%'+@Description+'%' OR al.FieldName LIKE '%'+@Description+'%'
	OR (al.OldValue) LIKE '%'+@Description+'%' OR al.NewValue LIKE '%'+@Description+'%')
AND (@Filter IS NULL OR @Filter = 0 OR al.UpdatedDate >= DATEADD(day, -@Filter, GetDate()))
order by al.UpdatedDate desc
GO