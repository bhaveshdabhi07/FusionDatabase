SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_ENTITY_JOBROLE_SHIFTLIST](  
@EntityJobRoleID AS INT,
@DateRangeID AS INT = null
)  
AS 
--Created by : MUBIN SAIYED
--Created date : 2020/12/26
--Modified by : BHAVESH DABHI
--Last modified : 2024/09/19
--Comments    : Added Daterange id for filter the rates
select st.LookupID ID,st.Value [Name] into #TempShift from Lookup st
left join EntityJobRoleShift es on st.LookupID=es.ShiftTypeID and es.EntityJobRoleID=@EntityJobRoleID
where Class='ShiftType' 
and (es.EntityJobRoleShiftID is not null)

Select st.ID ShiftTypeID,st.Name ShiftTypeName,sr.PayRate,sr.ChargeRate,@EntityJobRoleID EntityJobRoleID
from #TempShift st 
left join EntityJobRoleShiftRate sr on st.ID=sr.ShiftTypeID and sr.EntityJobRoleID=@EntityJobRoleID
AND ((@DateRangeID IS NULL AND sr.DateRangeID IS NULL) OR (@DateRangeID IS NOT NULL AND sr.DateRangeID = @DateRangeID))
order by st.Name
GO