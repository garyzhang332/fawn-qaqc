DELIMITER $$
CREATE PROCEDURE `wx_step_mean_std_loop_loc`(IN dist INT, IN MID INT)
BEGIN

	-- declare all needed parameters in here
	DECLARE loc_done INTEGER DEFAULT 0;
    DECLARE loc INTEGER DEFAULT 110;
	-- DECLARE ruleid  INTEGER DEFAULT 0;
	DECLARE loc_cur
		cursor FOR
			Select LocID
			from testfawn.station where district = dist;
            
                DECLARE CONTINUE HANDLER FOR NOT FOUND SET loc_done = 1;
                OPEN loc_cur;
					looploc: LOOP
						FETCH loc_cur into loc;
						IF loc_done = 1 THEN  
							LEAVE looploc;
						END IF;
-- 						drop table if exists Temp_base1;
-- 						drop table if exists Temp_base2;
-- 						drop table if exists time_interval1;
-- 						drop table if exists time_interval2;
-- 						drop table if exists result;
-- 						
-- 						insert into debug
-- 							select loc, MID;
-- 						
-- 						-- select hourly measurement from table
-- 						CREATE TEMPORARY TABLE Temp_base1
-- 							SELECT Loc_ID, M_ID, Time_UTC, sensor_reading FROM testfawn.wx_latest
-- 							where M_ID = MID and Loc_ID = loc and quality_flag <> 4 and MINUTE(Time_UTC) = 0;
-- 						
--                         
-- 						-- select Time_UTC with 4-hour interval from table
-- 						CREATE TEMPORARY TABLE Temp_base2
-- 							SELECT Loc_ID, M_ID, Time_UTC
-- 							FROM (
-- 							select Loc_ID, M_ID, MIN(Time_UTC) AS Time_UTC, UNIX_TIMESTAMP(Time_UTC) DIV (3600*4) as diff_col 
-- 							from wx_latest
-- 							where M_ID = MID and Loc_ID = loc and quality_flag <> 4 and MINUTE(Time_UTC) = 0 
-- 							GROUP BY M_ID, Loc_ID, diff_col ) t1;

-- 						-- select measurement with 4-hour interval from table
-- 						create temporary table time_interval1 
-- 							SELECT tab1.Loc_ID as Loc_ID, tab1.M_ID as M_ID, tab1.Time_UTC as Time_UTC, tab1.sensor_reading as sensor_reading FROM Temp_base1 as tab1
-- 							inner join Temp_base2 as tab2
-- 							on tab1.Loc_ID = tab2.Loc_ID and tab1.M_ID = tab2.M_ID and tab1.Time_UTC = tab2.Time_UTC;
--                             
-- 						-- calculate difference of measurement with 4-hour interval
-- 						create temporary table time_interval2 
-- 							SELECT * from time_interval1; 

-- 						create temporary table result
-- 							select m.Time_UTC as Start_Time, n.Time_UTC as End_Time, m.Loc_ID as Loc_ID, m.M_ID as M_ID, n.sensor_reading-m.sensor_reading as step_change
-- 							from time_interval1 as m
-- 							left join time_interval2 as n
-- 							on TIMESTAMPDIFF(hour,m.Time_UTC,n.Time_UTC) = 4 AND m.M_ID = n.M_ID AND m.Loc_ID = n.Loc_ID;

-- 						-- calculate avg and std of difference of air temperature, as well as the bound of difference range
-- 						-- select (avg(step_change)-3*STDDEV_SAMP(step_change)) , (avg(step_change)+3*STDDEV_SAMP(step_change))
-- 						-- into @LowerBound, @UpperBound
-- 						-- from result;
-- 						INSERT INTO step_mean_std
-- 							SELECT Loc_ID, M_ID, avg(step_change) as mean, STDDEV_SAMP(step_change) as std
-- 							from result
-- 							group by Loc_ID, M_ID;
-- 						-- calculate avg and std of difference of air temperature, as well as the bound of difference range
                        DROP TABLE IF EXISTS t1;
						DROP TABLE IF EXISTS t2;
                        
                        Create temporary table t1
						select Loc_ID, M_ID, Time_UTC, sensor_reading
						from wx_latest
						where M_ID = MID and Loc_ID = loc and quality_flag <> 4 and MINUTE(Time_UTC) = 0 and HOUR(Time_UTC) % 4 = 0;

						-- SET @count=NULL;
						-- select  Loc_ID, M_ID, Time_UTC, @count as lag_sensor_reading, @count:=sensor_reading as sensor_reading
						--   from t1 order by Loc_ID, M_ID, Time_UTC;

						SET @prev_time=NULL;
						SET @prev_sensor=NULL;

						create temporary table t2 
						select Loc_ID, M_ID, StartTime, EndTime, TIMESTAMPDIFF(HOUR, StartTime, EndTime) as TimeDiff, curr_sensor_reading - pre_sensor_reading as SensorDiff from   
						(select Loc_ID, M_ID, date_format(@prev_time,'%Y-%m-%d %H:%i:%S')as StartTime, @prev_time:=Time_UTC as EndTime, round(@prev_sensor,2) as pre_sensor_reading, @prev_sensor:=sensor_reading as curr_sensor_reading
						  from t1 order by Loc_ID, M_ID) temp1
						  where StartTime is not null and pre_sensor_reading is not null;

						insert into wx_latest_step_mean_std
							select Loc_ID, M_ID, avg(SensorDiff) as mean, stddev(SensorDiff) as std
							from
							(select * from t2 where TimeDiff = 4) temp2
							group by Loc_ID, M_ID;

                    END LOOP looploc;
                CLOSE loc_cur;
	
END$$
DELIMITER ;
