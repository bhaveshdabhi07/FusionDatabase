SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE   VIEW [dbo].[V_MOD_MODAS]
as
select m.ModuleID,
m.ProjectID,
m.ModuleName,
m.IsActive,
m.StartDate,
m.EndDate,
m.UseDates as UseDates,
ma.StartDate as MAStartDate,
ma.EndDate as MAEndDate,
ma.StaffID as MAStaffID,
m.TMComRequired,
m.TMrefRequired,
m.DisableBillingStatus,
m.BillingStatusID
from Modules m
join ModuleAssignees ma
on m.ModuleID = ma.ModuleID
GO