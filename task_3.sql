WITH
	tInspector as (
		SELECT id, CASE
				WHEN FName is NULL AND LName is NULL
				THEN CONCAT('Inspector ', id)
				ELSE CONCAT(FName, ' ', LName)
				END AS 'InspectorName'
		FROM dbo.Account
	),
	tCompletedInspection as (
		SELECT OwnerID, FORMAT(ClosedDate, 'MM yyyy') as InspectionsPeriod, COUNT(ID) as InspectionsCount, AVG(DATEDIFF(DAY, CreatedDate, ClosedDate)) as InspectionsDuration 
		FROM dbo.WFActivity
		WHERE ClosedDate is not NULL
		GROUP BY OwnerID, FORMAT(ClosedDate, 'MM yyyy')
	)
SELECT
    CASE
        WHEN tI.id is NULL
        THEN 'Unassigned'
        ELSE tI.InspectorName
        END AS 'Inspector'
	,CASE
        WHEN tCI.OwnerID is NULL
        THEN ''
        ELSE tCI.InspectionsPeriod
        END AS 'Period'
	,CASE
        WHEN tCI.OwnerID is NULL
        THEN 0
        ELSE tCI.InspectionsCount
        END AS 'Completed'
	,CASE
        WHEN tCI.OwnerID is NULL
        THEN 0
        ELSE tCI.InspectionsDuration
        END AS 'AvgDuration'
FROM tInspector as tI
LEFT JOIN tCompletedInspection as tCI on tI.id = tCI.OwnerID 
ORDER BY 'Inspector', 'Period'
