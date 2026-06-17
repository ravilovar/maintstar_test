WITH
	tPaidAmount as (
		SELECT ProjectID, SUM(Amount) as AmountPaid
		FROM dbo.Receipt 
		WHERE PaidDate is not NULL
		GROUP BY ProjectID
	),
	tLastCompletedInspection as (
		SELECT tWFA1.ProjectID, tAST.Name as LastType
		FROM dbo.WFActivity tWFA1
		INNER JOIN (
			SELECT ProjectID, MAX(ID) AS MaxValue
			FROM dbo.WFActivity
			WHERE ClosedDate is not NULL
			GROUP BY ProjectID
		) tWFA2
		ON tWFA1.ProjectID = tWFA2.ProjectID AND tWFA1.ID = tWFA2.MaxValue
		JOIN dbo.ActivitySubType as tAST on tWFA1.ActivitySubType = tAST.id
	),
	tInspectionsInProgress as (
		SELECT ProjectID, COUNT(ID) as InspectionsCount
		FROM dbo.WFActivity  
		WHERE ClosedDate is not NULL
		GROUP BY ProjectID
	)
SELECT
	tP.HumanName as 'HumanName'
	,tPT.Name as 'ProjectType'
	,tP.CreatedDate as 'CreatedDate'
	,CASE
        WHEN tPA.ProjectID is NULL
        THEN 0
        ELSE tPA.AmountPaid
        END AS 'PaidAmount'
	,CASE
        WHEN tLCI.ProjectID is NULL
        THEN ''
        ELSE tLCI.LastType
        END AS 'LastCompletedInspection'
	,CASE
        WHEN tIP.ProjectID is NULL
        THEN 0
        ELSE tIP.InspectionsCount
        END AS 'InspectionsInProgress'
FROM dbo.Project as tP
JOIN dbo.ProjectType as tPT on tP.ProjectType = tPT.id
LEFT JOIN tPaidAmount as tPA on tP.id = tPA.ProjectID
LEFT JOIN tLastCompletedInspection as tLCI on tP.id = tLCI.ProjectID
LEFT JOIN tInspectionsInProgress as tIP on tP.id = tIP.ProjectID
