-- USE md_water_servicesvisits-- 

-- SELECT
--    l.province_name,
--    l.town_name,
--    v.visit_count,
--    l.location_id
-- FROM location AS l
-- JOIN
--    visits AS v
-- ON
--    l.location_id = v.location_id;
--    

-- SELECT
--    l.province_name,
--    l.town_name,
--    v.visit_count,
--    l.location_id,
--    w.type_of_water_source,
--    w.number_of_people_served
-- FROM
--    location AS l
-- JOIN
--    visits AS v
-- ON
--    l.location_id = v.location_id
-- JOIN
--    water_source AS w
-- ON
--    v.source_id = w.source_id
--    WHERE v.visit_count =1 
-- WHERE v.location_id = 'AkHa00103'--

-- SELECT
--    l.province_name,
--    l.town_name,
--    w.type_of_water_source,
--    w.number_of_people_served,
--    v.time_in_queue
-- FROM
--    location AS l
-- JOIN
--    visits AS v
-- ON
--    l.location_id = v.location_id
-- JOIN
--    water_source AS w
-- ON
--    v.source_id = w.source_id
--    WHERE v.visit_count =1 

-- CREATE VIEW combined_analysis_table AS
-- SELECT
--    water_source.type_of_water_source AS source_type,
--    location.town_name,
--    location.province_name,
--    location.location_type,
--    water_source.number_of_people_served AS people_served,
--    visits.time_in_queue,
--    well_pollution.results
-- FROM
--    visits
-- LEFT JOIN
--    well_pollution
-- ON 
--    well_pollution.source_id = visits.source_id
-- INNER JOIN
--    location
-- ON
--    location.location_id = visits.location_id
-- INNER JOIN
--    water_source
-- ON 
--    water_source.source_id = visits.source_id
-- WHERE
--    visits.visit_count = 1;
   
   USE md_water_services;

-- Drop the view if it already exists (prevents Error 1050)
-- DROP VIEW IF EXISTS combined_analysis_table;

-- -- Create the view
-- CREATE VIEW combined_analysis_table AS
-- SELECT
--    water_source.type_of_water_source AS source_type,
--    location.town_name,
--    location.province_name,
--    location.location_type,
--    water_source.number_of_people_served AS people_served,
--    visits.time_in_queue,
--    well_pollution.results
-- FROM
--    visits
-- LEFT JOIN
--    well_pollution
--    ON well_pollution.source_id = visits.source_id
-- INNER JOIN
--    location
--    ON location.location_id = visits.location_id
-- INNER JOIN
--    water_source
--    ON water_source.source_id = visits.source_id
-- WHERE
--    visits.visit_count = 1

-- SELECT * FROM combined_analysis_table LIMIT 10;
-- SELECT * FROM md_water_services.combined_analysis_table;

-- Main analysis query
-- WITH province_totals AS (
--     SELECT
--         province_name,
--         SUM(people_served) AS total_ppl_serv
--     FROM
--         combined_analysis_table
--     GROUP BY
--         province_name
-- )
-- SELECT
--     ct.province_name,
--     ROUND((SUM(CASE WHEN source_type = 'river' THEN people_served ELSE 0 END) * 100.0 / pt.total_ppl_serv), 0) AS river,
--     ROUND((SUM(CASE WHEN source_type = 'shared_tap' THEN people_served ELSE 0 END) * 100.0 / pt.total_ppl_serv), 0) AS shared_tap,
--     ROUND((SUM(CASE WHEN source_type = 'tap_in_home' THEN people_served ELSE 0 END) * 100.0 / pt.total_ppl_serv), 0) AS tap_in_home,
--     ROUND((SUM(CASE WHEN source_type = 'tap_in_home_broken' THEN people_served ELSE 0 END) * 100.0 / pt.total_ppl_serv), 0) AS tap_in_home_broken,
--     ROUND((SUM(CASE WHEN source_type = 'well' THEN people_served ELSE 0 END) * 100.0 / pt.total_ppl_serv), 0) AS well,
--     pt.total_ppl_serv
-- FROM
--     combined_analysis_table ct
-- JOIN
--     province_totals pt ON ct.province_name = pt.province_name
-- GROUP BY
--     ct.province_name, pt.total_ppl_serv
-- ORDER BY
--     ct.province_name;
-- WITH province_totals AS (-- This CTE calculates the population of each province
-- SELECT
-- province_name,
-- SUM(people_served) AS total_ppl_serv
-- FROM
-- combined_analysis_table
-- GROUP BY
-- province_name
-- )
-- SELECT
-- ct.province_name,
-- -- These case statements create columns for each type of source.
-- -- The results are aggregated and percentages are calculated
-- ROUND((SUM(CASE WHEN source_type = 'river'
-- THEN people_served ELSE 0 END) * 100.0 / pt.total_ppl_serv), 0) AS river,
-- ROUND((SUM(CASE WHEN source_type = 'shared_tap'
-- THEN people_served ELSE 0 END) * 100.0 / pt.total_ppl_serv), 0) AS shared_tap,
-- ROUND((SUM(CASE WHEN source_type = 'tap_in_home'
-- THEN people_served ELSE 0 END) * 100.0 / pt.total_ppl_serv), 0) AS tap_in_home,
-- ROUND((SUM(CASE WHEN source_type = 'tap_in_home_broken'
-- THEN people_served ELSE 0 END) * 100.0 / pt.total_ppl_serv), 0) AS tap_in_home_broken,
-- ROUND((SUM(CASE WHEN source_type = 'well'
-- THEN people_served ELSE 0 END) * 100.0 / pt.total_ppl_serv), 0) AS well
-- FROM
-- combined_analysis_table ct
-- JOIN
-- province_totals pt ON ct.province_name = pt.province_name
-- GROUP BY
-- ct.province_name
-- ORDER BY
-- ct.province_name;

-- WITH town_totals AS (
--     SELECT 
--         province_name, 
--         town_name, 
--         SUM(people_served) AS total_ppl_serv
--     FROM 
--         combined_analysis_table
--     GROUP BY 
--         province_name, town_name
-- )
-- SELECT
--     ct.province_name,
--     ct.town_name,
--     -- Calculate the percentage of people served by each source type per town
--     ROUND((SUM(CASE WHEN source_type = 'river' THEN people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv), 0) AS river,
--     ROUND((SUM(CASE WHEN source_type = 'shared_tap' THEN people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv), 0) AS shared_tap,
--     ROUND((SUM(CASE WHEN source_type = 'tap_in_home' THEN people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv), 0) AS tap_in_home,
--     ROUND((SUM(CASE WHEN source_type = 'tap_in_home_broken' THEN people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv), 0) AS tap_in_home_broken,
--     ROUND((SUM(CASE WHEN source_type = 'well' THEN people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv), 0) AS well
-- FROM
--     combined_analysis_table AS ct
--     -- Since the town names are not unique, we join on both province and town name
--     JOIN town_totals AS tt 
--         ON ct.province_name = tt.province_name 
--         AND ct.town_name = tt.town_name
-- GROUP BY 
--     -- We group by province first, then by town
--     ct.province_name, 
--     ct.town_name
-- ORDER BY 
--     ct.town_name;

-- CREATE TEMPORARY TABLE town_aggregated_water_access
-- WITH town_totals AS (
--     SELECT 
--         province_name, 
--         town_name, 
--         SUM(people_served) AS total_ppl_serv
--     FROM 
--         combined_analysis_table
--     GROUP BY 
--         province_name, town_name
-- )
-- SELECT
--     ct.province_name,
--     ct.town_name,
--     -- Calculate the percentage of people served by each source type per town
--     ROUND((SUM(CASE WHEN source_type = 'river' THEN people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv), 0) AS river,
--     ROUND((SUM(CASE WHEN source_type = 'shared_tap' THEN people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv), 0) AS shared_tap,
--     ROUND((SUM(CASE WHEN source_type = 'tap_in_home' THEN people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv), 0) AS tap_in_home,
--     ROUND((SUM(CASE WHEN source_type = 'tap_in_home_broken' THEN people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv), 0) AS tap_in_home_broken,
--     ROUND((SUM(CASE WHEN source_type = 'well' THEN people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv), 0) AS well
-- FROM
--     combined_analysis_table AS ct
--     -- Since the town names are not unique, we join on both province and town name
--     JOIN town_totals AS tt 
--         ON ct.province_name = tt.province_name 
--         AND ct.town_name = tt.town_name
-- GROUP BY 
--     -- We group by province first, then by town
--     ct.province_name, 
--     ct.town_name
-- ORDER BY 
--     ct.town_name;


-- SELECT * FROM town_aggregated_water_access; 

-- SELECT
-- province_name,
-- town_name,
-- ROUND(tap_in_home_broken / (tap_in_home_broken + tap_in_home) *

-- 100,0) AS Pct_broken_taps

-- FROM
-- town_aggregated_water_access 

-- CREATE TABLE Project_progress (
-- Project_id SERIAL PRIMARY KEY,
-- source_id VARCHAR(20) NOT NULL REFERENCES water_source(source_id) ON DELETE CASCADE ON UPDATE CASCADE,
-- Address VARCHAR(50),
-- Town VARCHAR(30),
-- Province VARCHAR(30),
-- Source_type VARCHAR(50),
-- Improvement VARCHAR(50),
-- Source_status VARCHAR(50) DEFAULT 'Backlog' CHECK (Source_status IN ('Backlog', 'In progress', 'Complete')),
-- Date_of_completion DATE,
-- Comments TEXT
-- );

-- CREATE TABLE temporary_progress
-- SELECT
--    l.address AS Address,
--    l.town_name AS Town,
--    w.source_id AS Province,
--    w.type_of_water_source AS Source_type,
--    wp.results,
-- CASE WHEN wp.results = 'Contaminated: Biological'
--    THEN 'Install RO filter and UV filter'
--    
--    WHEN wp.results = 'Contaminated: Chemical'
--    THEN 'Install RO filter'
--    
--    WHEN w.type_of_water_source = 'river'
--    THEN 'Drill wells'
--    
--    WHEN w.type_of_water_source = 'shared_tap' AND v.time_in_queue > 30
--    THEN  CONCAT('install', '', FLOOR(w.type_of_water_source/30), '', 'taps nearby')
--    
--    WHEN w.type_of_water_source = 'tap_in_home_broken'
--    THEN 'Diagnose local infrastructure' ELSE NULL
-- END AS Improvement
-- FROM
--    water_source AS w
-- LEFT JOIN
--    well_pollution AS wp
--    ON w.source_id = wp.source_id
-- INNER JOIN
--    visits AS v
--    ON w.source_id = v.source_id
-- INNER JOIN
--    location AS l
--    ON l.location_id = v.location_id
--    
-- WHERE
--    v.visit_count = 1
-- AND (wp.results != 'Clean')
-- OR
--    w.type_of_water_source IN ('tap_in_home_broken', 'river')
-- OR
--    (w.type_of_water_source = 'shared_tap' AND v.time_in_queue >= 30);

-- USE md_water_services;

-- DROP TABLE IF EXISTS temporary_progress;

-- CREATE TABLE temporary_progress AS
-- SELECT
--     l.address AS Address,
--     l.town_name AS Town,
--     l.province_name AS Province,
--     w.source_id AS Source_ID,
--     w.type_of_water_source AS Source_Type,
--     wp.results AS Pollution_Result,
--     CASE
--         WHEN w.type_of_water_source = 'river' THEN 'Drill wells'
--         WHEN w.type_of_water_source = 'well' AND wp.results = 'Contaminated: Chemical' THEN 'Install RO filter'
--         WHEN w.type_of_water_source = 'well' AND wp.results = 'Contaminated: Biological' THEN 'Install RO and UV filters'
--         WHEN w.type_of_water_source = 'shared_tap' AND v.time_in_queue >= 30 THEN 
--             CONCAT('Install ', FLOOR(v.time_in_queue / 30), ' taps nearby')
--         WHEN w.type_of_water_source = 'tap_in_home_broken' THEN 'Diagnose local infrastructure'
--         ELSE NULL
--     END AS Improvement_Action
-- FROM
--     water_source AS w
-- LEFT JOIN
--     well_pollution AS wp ON w.source_id = wp.source_id
-- INNER JOIN
--     visits AS v ON w.source_id = v.source_id
-- INNER JOIN
--     location AS l ON l.location_id = v.location_id
-- WHERE
--     v.visit_count = 1
--     AND (
--         (w.type_of_water_source = 'well' AND wp.results != 'Clean')
--         OR (w.type_of_water_source = 'shared_tap' AND v.time_in_queue >= 30)
--         OR w.type_of_water_source IN ('river', 'tap_in_home_broken')
--     );

-- SELECT *
-- FROM water_source AS w
-- LEFT JOIN well_pollution AS wp ON w.source_id = wp.source_id
-- INNER JOIN visits AS v ON w.source_id = v.source_id
-- INNER JOIN location AS l ON l.location_id = v.location_id
-- WHERE
--     v.visit_count = 1  -- Only first-time visits
--     AND (
--         (w.type_of_water_source = 'well' AND wp.results != 'Clean')
--         OR w.type_of_water_source IN ('tap_in_home_broken','river')
--         OR (w.type_of_water_source = 'shared_tap' AND v.time_in_queue >= 30)
--     );



-- USE md_water_services;

-- SELECT
--     l.address AS Address,
--     l.town_name AS Town,
--     l.province_name AS Province,
--     w.source_id AS Source_ID,
--     w.type_of_water_source AS Source_Type,
--     wp.results AS Pollution_Result,
--     CASE
--         WHEN w.type_of_water_source = 'river' THEN 'Drill wells'
--         WHEN w.type_of_water_source = 'well' AND wp.results = 'Contaminated: Chemical' THEN 'Install RO filter'
--         WHEN w.type_of_water_source = 'well' AND wp.results = 'Contaminated: Biological' THEN 'Install RO and UV filters'
--         WHEN w.type_of_water_source = 'shared_tap' AND v.time_in_queue >= 30 THEN CONCAT('Install ', FLOOR(v.time_in_queue / 30), ' taps nearby')
--         WHEN w.type_of_water_source = 'tap_in_home_broken' THEN 'Diagnose local infrastructure'
--         ELSE NULL
--     END AS Improvement_Action
-- FROM water_source AS w
-- LEFT JOIN well_pollution AS wp ON w.source_id = wp.source_id
-- INNER JOIN visits AS v ON w.source_id = v.source_id
-- INNER JOIN location AS l ON l.location_id = v.location_id
-- WHERE
--     v.visit_count = 1
--     AND (
--         (w.type_of_water_source = 'well' AND wp.results != 'Clean')
--         OR w.type_of_water_source IN ('tap_in_home_broken','river')
--         OR (w.type_of_water_source = 'shared_tap' AND v.time_in_queue >= 30)
--     );

-- INSERT INTO Project_progress (
--     Address, Town, Province, Source_ID, Source_Type, results, Improvement_Action
-- )
-- SELECT
--     l.address AS Address,
--     l.town_name AS Town,
--     l.province_name AS Province,
--     w.source_id AS Source_ID,
--     w.type_of_water_source AS Source_Type,
--     wp.results,   -- no alias needed here
--     CASE
--         WHEN w.type_of_water_source = 'river' THEN 'Drill wells'
--         WHEN w.type_of_water_source = 'well' AND wp.results = 'Contaminated: Chemical' THEN 'Install RO filter'
--         WHEN w.type_of_water_source = 'well' AND wp.results = 'Contaminated: Biological' THEN 'Install RO and UV filters'
--         WHEN w.type_of_water_source = 'shared_tap' AND v.time_in_queue >= 30 THEN CONCAT('Install ', FLOOR(v.time_in_queue / 30), ' taps nearby')
--         WHEN w.type_of_water_source = 'tap_in_home_broken' THEN 'Diagnose local infrastructure'
--         ELSE NULL
--     END AS Improvement_Action
-- FROM water_source AS w
-- LEFT JOIN well_pollution AS wp ON w.source_id = wp.source_id
-- INNER JOIN visits AS v ON w.source_id = v.source_id
-- INNER JOIN location AS l ON l.location_id = v.location_id
-- WHERE
--     v.visit_count = 1
--     AND (
--         (w.type_of_water_source = 'well' AND wp.results != 'Clean')
--         OR w.type_of_water_source IN ('tap_in_home_broken','river')
--         OR (w.type_of_water_source = 'shared_tap' AND v.time_in_queue >= 30)
--     );


USE md_water_services;

DROP TABLE IF EXISTS Project_progress;

CREATE TABLE Project_progress AS
SELECT
    l.address AS Address,
    l.town_name AS Town,
    l.province_name AS Province,
    w.source_id AS Source_ID,
    w.type_of_water_source AS Source_Type,
    wp.results AS Pollution_Result,
    CASE
        WHEN w.type_of_water_source = 'river' THEN 'Drill wells'
        WHEN w.type_of_water_source = 'well' AND wp.results = 'Contaminated: Chemical' THEN 'Install RO filter'
        WHEN w.type_of_water_source = 'well' AND wp.results = 'Contaminated: Biological' THEN 'Install RO and UV filters'
        WHEN w.type_of_water_source = 'shared_tap' AND v.time_in_queue >= 30 THEN CONCAT('Install ', FLOOR(v.time_in_queue / 30), ' taps nearby')
        WHEN w.type_of_water_source = 'tap_in_home_broken' THEN 'Diagnose local infrastructure'
        ELSE NULL
    END AS Improvement_Action
FROM water_source AS w
LEFT JOIN well_pollution AS wp ON w.source_id = wp.source_id
INNER JOIN visits AS v ON w.source_id = v.source_id
INNER JOIN location AS l ON l.location_id = v.location_id
WHERE v.visit_count = 1
  AND (
      (w.type_of_water_source = 'well' AND wp.results != 'Clean')
      OR w.type_of_water_source IN ('tap_in_home_broken','river')
      OR (w.type_of_water_source = 'shared_tap' AND v.time_in_queue >= 30)
  );

