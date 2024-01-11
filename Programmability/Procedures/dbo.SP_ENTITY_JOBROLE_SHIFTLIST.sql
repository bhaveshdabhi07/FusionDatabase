SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_ENTITY_JOBROLE_SHIFTLIST](  
@EntityJobRoleID AS INT
)  
AS 
--Created by : MUBIN SAIYED
--Created date : 2020/12/26
--Modified by : 
--Last modified :
--Comments    : 

select js.ShiftTypeID,count(js.EntityJobRoleShiftRateID) ShiftCount into #ShiftCounts from EntityJobRoleShiftRate js
join EntityJobRole jr on js.EntityJobRoleID=jr.EntityJobRoleID
where jr.EntityJobRoleID=@EntityJobRoleID
group by js.ShiftTypeID

Declare @ShiftCount int=(select  count(EntityJobRoleShiftID) from EntityJobRoleShift where EntityJobRoleID=@EntityJobRoleID)

select st.LookupID ID,st.Value [Name] into #TempShift from Lookup st
left join EntityJobRoleShift es on st.LookupID=es.ShiftTypeID and es.EntityJobRoleID=@EntityJobRoleID
where Class='ShiftType' 
and (@ShiftCount=0 or es.EntityJobRoleShiftID is not null)

Select st.ID ShiftTypeID,st.Name ShiftTypeName,sr.PayRate,sr.ChargeRate,@EntityJobRoleID EntityJobRoleID,
isnull(sc.ShiftCount,0) ShiftCount from #TempShift st 
left join EntityJobRoleShiftRate sr on st.ID=sr.ShiftTypeID and sr.EntityJobRoleID=@EntityJobRoleID
left join #ShiftCounts sc on st.ID=sc.ShiftTypeID
GO