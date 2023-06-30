SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Staff_Cost_From_Payroll] As


--Created by	:	Hal Fynn
--Created date	:	2017/03/28 17:12
--Modified by	:   Dylan
--Last modified	:	2023/06/09 07:06



INSERT INTO StaffCost (StaffID, ValidFrom, ValidTo, IsHourlyContractor, HoursPerDay, AnnualWorkDays, AnnualLeaveDays, ClientPaidAnnualLeaveDays,AnnualSickLeaveDays, IdleDays, EstAnnualWorkDays, EstWorkHours, 
ExchangeRateID, AnnualPayrollCosts, AnnualExpenseClaims, AnnualOverheadCosts,AnnualBonusProvisions, AdditionalCostPerBillingHour, EstAnnualCost, EstMonthlyCost, EstHourlyCost, OverrideEstHourlyCost)

SELECT 
	StaffID, 
	ValidFrom, 
	ValidTo, 
	IsHourlyContractor, 
	HoursPerDay, 
	AnnualWorkDays, 
	AnnualLeaveDays, 
	ClientPaidAnnualLeaveDays,
	AnnualSickLeaveDays, 
	IdleDays, 
	EstAnnualWorkDays, 
	EstWorkHours, 
	ExchangeRateID, 
	AnnualPayrollCosts, 
	AnnualExpenseClaims, 
	AnnualOverheadCosts,
	AnnualBonusProvisions, 
	AdditionalCostPerBillingHour, 
	AnnualPayrollCosts + AnnualExpenseClaims + AnnualOverheadCosts + AnnualBonusProvisions + (AdditionalCostPerBillingHour * EstWorkHours) as [EstAnnualCost], 
	(AnnualPayrollCosts + AnnualExpenseClaims + AnnualOverheadCosts + AnnualBonusProvisions + (AdditionalCostPerBillingHour * EstWorkHours)) / 12.0 as [EstMonthlyCost], 
	--(AnnualPayrollCosts + AnnualExpenseClaims + AnnualOverheadCosts + AnnualBonusProvisions + (AdditionalCostPerBillingHour * EstWorkHours)) / EstWorkHours as  [EstHourlyCost],
	CASE SUM(HoursDone) WHEN 0 THEN 0 ELSE (AnnualPayrollCosts + AnnualExpenseClaims + AnnualOverheadCosts + AnnualBonusProvisions + (AdditionalCostPerBillingHour * EstWorkHours)) /12 / SUM(HoursDone) END  as  [ActualHourlyCost],
	1 as [OverrideEstHourlyCost]
FROM (
		SELECT AP.StaffID,U.UserID, 
		CASE WHEN  Day(AP.FromDate) < 15 THEN
			Convert(varchar, year(AP.FromDate)) +'/' + Convert(varchar, Month(AP.FromDate)) +'/01'
		ELSE
			Convert(varchar, year(Dateadd(month,1,AP.FromDate))) +'/' + Convert(varchar, Month(Dateadd(month,1,AP.FromDate))) +'/01'
		END as [ValidFrom], 
		CASE WHEN  Day(AP.ToDate) > 15 THEN
			Dateadd(second, -1,Convert(varchar, year(Dateadd(month,1,AP.ToDate))) +'/' + Convert(varchar, Month(Dateadd(month,1,AP.ToDate))) +'/01')
		ELSE
			Dateadd(second, -1,Convert(varchar, year(AP.ToDate)) +'/' + Convert(varchar, Month(AP.ToDate)) +'/01')
		END as [ValidTo],  
		isnull(SC.IsHourlyContractor, S.ISContractor) as [IsHourlyContractor],
		isnull(SC.HoursPerDay, isnull(LPD.HoursPerDay,8)) as [HoursPerDay],
		isnull(SC.AnnualWorkDays, 365 - 104 - isnull([HolidayCount],0)) as [AnnualWorkDays],
		isnull(SC.AnnualLeaveDays, isnull(LPD.CalcLEave,0)) as [AnnualLeaveDays],
		isnull(SC.ClientPaidAnnualLeaveDays,0) as [ClientPaidAnnualLeaveDays],
		isnull(SC.AnnualSickLeaveDays, 0) as [AnnualSickLeaveDays],
		isnull(SC.IdleDays,0) as [IdleDays],
		isnull(SC.EstAnnualWorkDays,(isnull(SC.AnnualWorkDays, 365 - 104 - isnull([HolidayCount],0) - isnull(SC.AnnualLeaveDays, isnull(LPD.CalcLEave,0)) + isnull(SC.ClientPaidAnnualLeaveDays,0) - isnull(SC.AnnualSickLeaveDays, 0) -isnull(SC.IdleDays,0)))) as [EstAnnualWorkDays],
		isnull(SC.EstWorkHours, isnull(SC.HoursPerDay, isnull(LPD.HoursPerDay,8)) * (isnull(SC.EstAnnualWorkDays,(isnull(SC.AnnualWorkDays, 365 - 104 - isnull([HolidayCount],0) - isnull(SC.AnnualLeaveDays, isnull(LPD.CalcLEave,0)) + isnull(SC.ClientPaidAnnualLeaveDays,0) - isnull(SC.AnnualSickLeaveDays, 0) -isnull(SC.IdleDays,0)))))) as [EstWorkHours],
		SC.ExchangeRateID,
		((isnull(PE.[EarnAndBenefit],0) + isnull(PD.[CompanyContribution],0))/ (CASE WHEN Ceiling(DateDiff(day,AP.FromDate,AP.ToDate) /30) = 0 THEN 1 ELSE Ceiling(DateDiff(day,AP.FromDate,AP.ToDate) /30)  END)) * 12 as [AnnualPayrollCosts],
		0 as [AnnualExpenseClaims],
		isnull(SCO.OverheadAmtPerPerson,0) *12 as [AnnualOverheadCosts],
		0 as [AnnualBonusProvisions], 
		isnull(SC.AdditionalCostPerBillingHour,0) as [AdditionalCostPerBillingHour], 
		null as [EstAnnualCost], 
		null as [EstMonthlyCost], 
		null as [EstHourlyCost]
		FROM AccPayroll AP
		LEFT JOIN (SELECT DocID, sum(Amount) as [EarnAndBenefit] FROM AccPayrollEarnings WHERE isnull(IsBenefit,0) = 0 Group By DocID) PE
			ON AP.DocID = PE.DocID
		LEFT JOIN (SELECT DocID, sum(Amount) as [CompanyContribution] FROM AccPayrollDeductions WHERE isnull(IsEmployerDeduction,0) = 1 GROUP BY DocID) PD
			ON AP.DocID = PD.DocID
		LEFT JOIN (SELECT Max(StaffCostID) as [LastStaffCostID], StaffID FROM StaffCost GROUP BY StaffID) LSC
			ON AP.StaffID = LSC.StaffID
		LEFT JOIN (SELECT * FROM StaffCost) SC
			ON LSC.LastStaffCostID = SC.StaffCostID
		LEFT JOIN (SELECT StaffID, IsContractor, LeaveProfileID FROM Staff) S
			ON AP.StaffID = S.StaffID
		LEFT JOIN (SELECT * FROM LeaveProfileDetails) LPD
			ON S.LEaveProfileID = LPD.LeaveDefaultID
		LEFT JOIN (SELECT Count(PublicHolidayID) as [HolidayCount], CountryID FROM PublicHoliday where (isnull(thisYear,0) = 0 OR (isnull(thisYear,0) = 1 and year([Date]) = year(getdate()))) GROUP BY CountryID ) PH
			ON LPD.CountryID =  PH.CountryID
		LEFT JOIN (SELECT * FROM StaffCostOverhead) SCO
			ON dateadd(day,10,SCO.Period ) between AP.FromDate AND  AP.ToDate
		LEFT JOIN (SELECT StaffID, ValidFrom, ValidTo FROM StaffCost) SCExists
			ON AP.StaffID = SCExists.StaffID AND  (AP.FromDate BETWEEN SCExists.[ValidFrom] AND SCExists.[ValidTo] OR AP.TODate BETWEEN SCExists.[ValidFrom] AND SCExists.[ValidTo] OR (AP.FromDate <= SCExists.[ValidFrom] AND AP.ToDate >= SCExists.[ValidTo]))
		LEFT JOIN (SELECT UserID, StaffID FROM users) U
			ON S.StaffID = U.StaffID
		WHERE 
		isnull(S.StaffID,0) <> 0
		AND SCExists.StaffID is null
		
	) A
LEFT JOIN (SELECT DeveloperID,TimesheetDate,sum(isnull(HoursDone,0)) as HoursDone FROM Timesheet GROUP BY DeveloperID,TimesheetDate) SHours
			ON SHours.DeveloperID = A.UserID
				AND SHours.TimesheetDate BETWEEN A.ValidFrom AND A.ValidTo 

GROUP BY StaffID, 
	ValidFrom, 
	ValidTo, 
	IsHourlyContractor, 
	HoursPerDay, 
	AnnualWorkDays, 
	AnnualLeaveDays, 
	ClientPaidAnnualLeaveDays,
	AnnualSickLeaveDays, 
	IdleDays, 
	EstAnnualWorkDays, 
	EstWorkHours, 
	ExchangeRateID, 
	AnnualPayrollCosts, 
	AnnualExpenseClaims, 
	AnnualOverheadCosts,
	AnnualBonusProvisions, 
	AdditionalCostPerBillingHour

ORDER BY A.StaffID, A.ValidFrom





UPDATE Staff SET
CosttoCompany = SC.[HourlyCost] 
FROM Staff S
LEFT JOIN (SELECT StaffID, max(EstHourlyCost) as [HourlyCost] FROM StaffCost where getdate() >= ValidFrom Group By StaffID) SC
ON S.StaffID = SC.StaffID 
WHERE SC.StaffID is not null
AND isnull(S.CosttoCompany,0) <>  isnull(SC.[HourlyCost],0)

--Update overlapping dates
UPDATE StaffCost SET
ValidFrom = SUP.NewFromDate 
FROM StaffCost S
LEFT JOIN ( SELECT SC.StaffID,  convert(varchar,dateadd(day,1,SC.ValidTo),111) as [NewFromDate], SCO.ValidFrom , SCO.ValidTo, SCO.StaffCostID 
			FROM StaffCost SC
			LEFT JOIN (SELECT * FROM StaffCost) SCO
			ON SC.StaffID = SCO.StaffID  
			AND SC.StaffCostID < SCO.StaffCostID 
			AND (SC.ValidFrom BETWEEN SCO.ValidFrom  AND SCO.ValidTo OR SC.ValidTO BETWEEN SCO.ValidFrom  AND SCO.ValidTo OR (SC.ValidFrom <= SCO.ValidFROM AND SC.ValidTo >= SCO.ValidTo))
			WHERE SCO.StaffCostID is not null
			) SUP
		ON S.StaffCostID = SUP.StaffCostID 
WHERE SUP.StaffCostID is not null

--Correct the Est. Hourly Cost after date range overlap correction
UPDATE StaffCost SET
EstHourlyCost = (AnnualPayrollCosts + AnnualExpenseClaims + AnnualOverheadCosts + AnnualBonusProvisions + (AdditionalCostPerBillingHour * EstWorkHours)) /12 / (SELECT  sum(isnull(HoursDone,0)) FROM Timesheet WHERE DeveloperID = U.UserID AND TimesheetDate BETWEEN SC.ValidFrom AND SC.ValidTo )  
FROM StaffCost SC
LEFT JOIN (SELECT StaffID, UserID FROM users) U
ON SC.StaffID = U.StaffID
WHERE SC.OverrideEstHourlyCost = 1
GO