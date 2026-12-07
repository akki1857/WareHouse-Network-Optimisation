select * from Input_File$

select * , Destination_Latitude*Total_Demand as wat_lat
         , Destination_Longitude*Total_Demand as wat_long into #temp1
from ['Cluster Data$']

select * from #temp1

select ClusterNo , COUNT(ClusterNo) as count_of_clusterno ,
       SUM(Total_Demand) as sum_of_totaldemand,
	   SUM(wat_lat)as sum_of_watlat,
	   SUM(wat_long) as sum_of_watlong,
	   sum(wat_lat)/sum(Total_Demand) as wh_lat,
	   sum(wat_long)/sum(Total_Demand) as wh_long  into #temp2
from #temp1
group by ClusterNo
having COUNT(ClusterNo)>15

select * from #temp2

select sum_of_watlat/sum_of_totaldemand as wh_lat_0,
       sum_of_watlong/sum_of_totaldemand as wh_lon_0 into #loc1
from #temp2
where ClusterNo=0

select sum_of_watlat/sum_of_totaldemand as wh_lat_2,
       sum_of_watlong/sum_of_totaldemand as wh_lon_2 into #loc2
from #temp2 
where ClusterNo=2

select sum_of_watlat/sum_of_totaldemand as wh_lat_3,
       sum_of_watlong/sum_of_totaldemand as wh_lon_3 into #loc3
from #temp2
where ClusterNo=3

select * from #loc1
cross join #loc2
cross join #loc3

select * from #loc1,#loc2,#loc3

select * into #D1 from Input_File$,#loc1,#loc2,#loc3
select * from #D1
select *,
		2 * 6371 * ASIN(SQRT(
			(SIN((wh_lat_0 * (3.14159/180) - Destination_Latitude *(3.14159/180))/2)) *
		(SIN((wh_lat_0 * (3.14159/180) - Destination_Latitude *(3.14159/180))/2)) +
		COS(wh_lat_0 * (3.14159/180)) * COS(Destination_Latitude *(3.14159/180)) * 
		SIN(((wh_lon_0*(3.14159/180)- Destination_Longitude *(3.14159/180))/2)) * 
		SIN(((wh_lon_0*(3.14159/180)- Destination_Longitude *(3.14159/180))/2)))) as dist1,

			2 * 6371 * ASIN(SQRT(
		(SIN((wh_lat_2 * (3.14159/180) - Destination_Latitude *(3.14159/180))/2)) *
		(SIN((wh_lat_2 * (3.14159/180) - Destination_Latitude *(3.14159/180))/2)) +
		COS(wh_lat_2 * (3.14159/180)) * COS(Destination_Latitude *(3.14159/180)) * 
		SIN(((wh_lon_2*(3.14159/180)- Destination_Longitude *(3.14159/180))/2)) * 
		SIN(((wh_lon_2*(3.14159/180)- Destination_Longitude *(3.14159/180))/2)))) as dist2,

				2 * 6371 * ASIN(SQRT(
		(SIN((wh_lat_3 * (3.14159/180) - Destination_Latitude *(3.14159/180))/2)) *
		(SIN((wh_lat_3 * (3.14159/180) - Destination_Latitude *(3.14159/180))/2)) +
		COS(wh_lat_3 * (3.14159/180)) * COS(Destination_Latitude *(3.14159/180)) * 
		SIN(((wh_lon_3*(3.14159/180)- Destination_Longitude *(3.14159/180))/2)) * 
		SIN(((wh_lon_3*(3.14159/180)- Destination_Longitude *(3.14159/180))/2)))) as dist3

into #d2
from #D1

select * from #d2

select *,LEAST(dist1,dist2,dist3) as min_dist into #d3 from #d2

select *, IIF(min_dist=dist1,'wh 0',iif(min_dist=dist2,'wh 2','wh 3'))as wh_no into #d4 from #d3

select wh_no,MIN(min_dist) as min_dist,
             MAX(min_dist) as max_dist,
			 AVG(min_dist) as avg_dist,
			 COUNT(wh_no) as no_of_wh,
			 SUM(Total_Demand) as total_demand,
			 round(SUM(Total_Demand)/(select SUM(Total_Demand) from #d4)*100,2) as '%Contribution' into #d5
from #d4
group by wh_no

--method 1
select a.*,b.wh_lat,b.wh_long
from #d5 as a
left join #temp2 as b
on a.total_demand=b.sum_of_totaldemand

--method 2
WITH t1 AS(
    SELECT *, ROW_NUMBER() OVER(ORDER BY (SELECT NULL)) AS rn
    FROM #temp2 ),
t2 AS (
    SELECT *, ROW_NUMBER() OVER(ORDER BY (SELECT NULL)) AS rn
    FROM #d5 )
SELECT
    t2.*, t1.wh_lat, t1.wh_long
FROM t1
LEFT JOIN t2
ON t1.rn = t2.rn;

