SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_NOTICEBOARD_LIST]
AS
select nb.AddedBy,
nb.CreatedDate,
nb.Details,nb.Division,nb.ExpDate,nb.HeaderTextColor,nb.Hyperlink,nb.Interval,nb.IsRepeatMessage,nb.MessageType,nb.NextDate,
nb.NoticeID,nb.NoticeStatus,nb.NoticeType,nb.Path,nb.StartDate,nb.StartTime,nb.Summary,
stf.IsActive,stf.FirstName+' '+stf.Surname as AddedByName,ntctyp.Value as NoticeTypeName,ntcstat.Value as NoticeStatusName from NoticeBoard nb
join Staff stf
on nb.AddedBy = stf.StaffID
left join Lookup ntctyp
on nb.NoticeType = ntctyp.LookupID
left join Lookup ntcstat
on nb.NoticeStatus = ntcstat.LookupID

GO