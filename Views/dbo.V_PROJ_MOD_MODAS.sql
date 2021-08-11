SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_PROJ_MOD_MODAS]
as
select p.ProjectID,p.ProjectName,p.ProjectNum,p.isBillable,p.BillingStatusID,p.IsInActive as PIsInActive,p.DateStart as PDateStart,p.DateEnd as PDateEnd,p.UseDates as PUseDates,ma.StartDate as MAStartDate,ma.EndDate as MAEndDate,ma.StaffID as MAStaffID from Projects p
join Modules m
on p.ProjectID = m.ProjectID
join ModuleAssignees ma
on m.ModuleID = ma.ModuleID
GO