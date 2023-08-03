SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_STAFF_DISCIPLINARY_LIST]
AS
select 
sd.StaffDisciplinaryID,
sd.StaffID,
s.Firstname + ' ' + s.Surname as StaffName,
s.Email,
s.Cell as MobileNo,
s.StaffPicture,
dv.Value as Division,
bu.Value as BusinessUnit,
s.StaffNum,
sd.CaseName,
sd.CaseDescription,
sd.CompanyName,
sd.ContactNumber,
sd.RequesterName,
sd.DisciplinaryResult,
sd.DisciplinaryLearning,
sd.DisciplinaryBoardID,
b.Value as DisciplinaryBoard,
sd.DisciplinaryStatusID,
st.Value as DisciplinaryStatus,
sd.DisciplinaryRiskID,
r.Value as DisciplinaryRisk,
sd.DisciplinaryOutcomeID,
o.Value as DisciplinaryOutcome,
sd.DisciplinaryTypeID,
t.Value as DisciplinaryType,
sd.InvestigatedBy,
inv.Firstname + ' ' + inv.Surname as InvestigatedByName,
inv.StaffPicture InvestigatedByPicture,
sd.CreatedBy,
crb.Firstname + ' ' + crb.Surname as CreatedByName,
crb.StaffPicture CreatedByPicture,
sd.CreatedDate,
sd.ModifiedBy,
mdb.Firstname + ' ' + mdb.Surname as ModifiedByName,
mdb.StaffPicture ModifiedByPicture,
sd.ModifiedDate,
sd.OffenceDate
from StaffDisciplinary sd
LEFT JOIN Staff s on sd.StaffID = s.StaffID
LEFT JOIN Lookup dv on s.Departmentid = dv.LookupID
LEFT JOIN Lookup bu on s.JobDepartment = bu.LookupID
LEFT JOIN Staff inv on sd.InvestigatedBy = inv.StaffID
LEFT JOIN Lookup b on sd.DisciplinaryBoardID = b.LookupID
LEFT JOIN Lookup st on sd.DisciplinaryStatusID = st.LookupID
LEFT JOIN Lookup r on sd.DisciplinaryRiskID = r.LookupID
LEFT JOIN Lookup o on sd.DisciplinaryOutcomeID = o.LookupID
LEFT JOIN Lookup t on sd.DisciplinaryTypeID = t.LookupID
LEFT JOIN Staff crb on sd.CreatedBy = crb.StaffID
LEFT JOIN Staff mdb on sd.ModifiedBy = mdb.StaffID
GO