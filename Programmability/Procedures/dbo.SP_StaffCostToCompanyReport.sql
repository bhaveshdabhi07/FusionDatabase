SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_StaffCostToCompanyReport]

(@Start AS INT,

@Length AS INT,

@SortColumn as int ,

@SortDir as Nvarchar(max),

@StaffID nvarchar(max),

@BasicData nvarchar(max),

@ValidFrom datetime,

@ValidTo datetime)

AS

--Created By	:	Freddy
--Created Date	:	2021-03-30
--Modified by : Hashir    
--Last modified : 2025/07/14      
--Comments    : Rectify the valid from filter

--DECLARE @StaffID nvarchar(max) = NULL

--DECLARE @ValidFrom datetime = NULL

--DECLARE @ValidTo datetime = NULL


if @Start IS NULL Set @Start = 0


if @Length = 0 Set @Length = 2147483647


if @SortDir IS NULL Set @SortDir = 'desc'


if @SortColumn IS NULL Set @SortColumn = 0



SELECT outtbl.* into #tmptbl

FROM (

SELECT

COUNT (*) OVER () AS ROW_COUNT,

ROW_NUMBER() OVER (ORDER BY

CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.StaffID END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.StaffID END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.StaffID END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.StaffID END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.StaffName END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.StaffName END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.StaffNum END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.StaffNum END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.EstAnnualWorkDays END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.EstAnnualWorkDays END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.EstWorkHours END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.EstWorkHours END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.AnnualPayrollCosts END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.AnnualPayrollCosts END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.AnnualExpenseClaims END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.AnnualExpenseClaims END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.AnnualOverheadCosts END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.AnnualOverheadCosts END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.AnnualBonusProvisions END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.AnnualBonusProvisions END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.EstAnnualCost END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.EstAnnualCost END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN B.EstMonthlyCost END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN B.EstMonthlyCost END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN B.EstHourlyCost END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN B.EstHourlyCost END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN B.ValidFrom END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN B.ValidFrom END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 14 THEN B.ValidTo END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 14 THEN B.ValidTo END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 15 THEN B.HoursPerDay END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 15 THEN B.HoursPerDay END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 16 THEN B.AnnualWorkDays END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 16 THEN B.AnnualWorkDays END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 17 THEN B.AnnualLeaveDays END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 17 THEN B.AnnualLeaveDays END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 18 THEN B.AnnualSickLeaveDays END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 18 THEN B.AnnualSickLeaveDays END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 19 THEN B.IdleDays END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 19 THEN B.IdleDays END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 20 THEN B.AdditionalCostPerBillingHour END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 20 THEN B.AdditionalCostPerBillingHour END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 21 THEN B.ClientPaidAnnualLeaveDays END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 21 THEN B.ClientPaidAnnualLeaveDays END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 22 THEN B.IsHourlyContractor END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 22 THEN B.IsHourlyContractor END desc,

CASE WHEN @SortDir = 'asc' AND @SortColumn = 23 THEN B.OverrideEstHourlyCost END,

CASE WHEN @SortDir = 'desc' AND @SortColumn = 23 THEN B.OverrideEstHourlyCost END desc

--DateCreated

) AS [Key],*

FROM

(

Select 

S.StaffID,

S.FirstName + ' ' + S.Surname as StaffName,

S.StaffPicture,

S.StaffNum,

SC.EstAnnualWorkDays,

SC.EstWorkHours,

SC.AnnualPayrollCosts,

SC.AnnualExpenseClaims,

SC.AnnualOverheadCosts,

SC.AnnualBonusProvisions,

SC.EstAnnualCost,

SC.EstMonthlyCost,

SC.EstHourlyCost,

SC.ValidFrom,

SC.ValidTo,

SC.HoursPerDay,

SC.AnnualWorkDays,

SC.AnnualLeaveDays,

SC.AnnualSickLeaveDays,

SC.IdleDays,

SC.AdditionalCostPerBillingHour,

SC.ClientPaidAnnualLeaveDays,

SC.IsHourlyContractor,

SC.OverrideEstHourlyCost

From StaffCost SC

Left Join Staff S

ON SC.StaffID = S.StaffID

Where S.StaffID IS NOT NULL

AND (
    (@ValidFrom IS NULL OR @ValidTo IS NULL) 
    OR (SC.ValidFrom <= @ValidTo AND SC.ValidTo >= @ValidFrom)
)

AND (@StaffID IS NULL OR CharIndex(',' + convert(varchar,SC.StaffID) +',' ,  ',' + @StaffID + ',') > 0)

) B

) outtbl


SELECT C.*

FROM #tmptbl C

WHERE C.[Key] > @Start AND (C.[Key] <= (@length + @Start) OR @Length = -1)


Drop Table #tmptbl


GO