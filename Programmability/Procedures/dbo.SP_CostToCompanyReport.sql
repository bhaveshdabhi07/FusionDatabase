SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[SP_CostToCompanyReport]

@StaffID nvarchar(4000),
@BusinessUnitID nvarchar(4000)

As


SELECT DISTINCT
	S.StaffID,
	L.Value AS [Division],
	L2.Value AS [Business Unit],
	ISNULL(S.Firstname ,'') + ' ' + ISNULL(S.Surname ,'') As [Staff Member],
	CASE ISNULL(SC.IsHourlyContractor,0) WHEN 1 THEN 'Yes' ELSE 'No' END As [Hourly Contractor],
	ISNULL(SC.HoursPerDay,0) AS [Hours Worked Per Day],
	ISNULL(SC.AnnualWorkDays ,0) AS [Work Days Per Annum],
	ISNULL(SC.AnnualLeaveDays ,0) AS [Paid Leave Days Per Annum],
	ISNULL(SC.ClientPaidAnnualLeaveDays ,0) AS [Client Paid Leave Days Per Annum],
	ISNULL(SC.AnnualSickLeaveDays ,0) AS [Est. Sick Leave Days Per Annum],
	ISNULL(SC.IdleDays ,0) AS [Est. Idle Days Per Annum], 
	ISNULL(SC.EstAnnualWorkDays,0) As [Est. Work Days Per Annum],
	ISNULL(SC.EstWorkHours,0) As [Est. Work Hours Per Annum],
	(ISNULL(SC.EstAnnualWorkDays,0) / AnnualWorkDays) * 100 As [Est Billable Utilisation %],
	
	ER.Currency AS [Payroll Currency],
	ISNULL(SC.AnnualPayrollCosts,0) AS [Est. Payroll Costs Per Annum],
	ISNULL(SC.AnnualExpenseClaims,0) AS [Est. Claims/Allowances Per Annum],
	ISNULL(SC.AnnualOverheadCosts,0) AS [Est. Overhead Costs Per Annum],
	ISNULL(SC.AnnualBonusProvisions,0) AS [Est. Bonus Per Annum],
	ISNULL(SC.AdditionalCostPerBillingHour,0) AS [Est. Cost Per Billable Hour],
	ISNULL(SC.EstAnnualCost,0) AS [Est. Total Cost Per Annum],
	ISNULL(SC.EstMonthlyCost,0) AS [Est. Total Cost Per Month],
	CASE ISNULL(SC.OverrideEstHourlyCost,0) WHEN 1 THEN 'Yes' ELSE 'No' END AS [Override Hourly Cost],
	ISNULL(SC.EstHourlyCost,0) AS [Est. Total Cost Per Hour]
FROM StaffCost SC
LEFT JOIN Staff S
	ON SC.StaffID = S.StaffID
LEFT JOIN ExchangeRates ER
	ON ER.ExchangeRateID = SC.ExchangeRateID
LEFT JOIN Lookup L
	ON L.LookupID = S.Departmentid
LEFT JOIN Lookup L2
	ON L2.LookupID = S.JobDepartment
WHERE 
	(@StaffID = '0' OR  CharIndex( ',' + convert(varchar,S.Departmentid) +',' ,  ',' + @StaffID + ',') > 0)
	AND
	(@BusinessUnitID = '0' OR  CharIndex( ',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnitID + ',') > 0)
GO