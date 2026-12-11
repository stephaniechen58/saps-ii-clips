-- SAPS II feature extraction for sampled MIMIC-IV ICU stays
-- Source dataset: PhysioNet MIMIC-IV v3.1
-- Run cohort_selection.sql first to create the sampled_stays table
-- Replace bmin5200-mimic.saps2_project with your own BigQuery project and dataset.

WITH sample AS (
    SELECT stay_id
    FROM `bmin5200-mimic.saps2_project.sampled_stays`
)

, co AS (
    SELECT
        ie.subject_id
        , ie.hadm_id
        , ie.stay_id
        , ie.intime AS starttime
        , DATETIME_ADD(ie.intime, INTERVAL '24' HOUR) AS endtime
    FROM `physionet-data.mimiciv_3_1_icu.icustays` ie
    INNER JOIN sample s
        ON ie.stay_id = s.stay_id
)

-- CPAP/BiPAP flag (used so PaO2/FiO2 counts for CPAP patients too)
, cpap AS (
    SELECT
        co.subject_id
        , co.stay_id
        , GREATEST(
            MIN(DATETIME_SUB(charttime, INTERVAL '1' HOUR)), co.starttime
        ) AS starttime
        , LEAST(
            MAX(DATETIME_ADD(charttime, INTERVAL '4' HOUR)), co.endtime
        ) AS endtime
        , MAX(
            CASE
                WHEN REGEXP_CONTAINS(LOWER(ce.value), '(cpap mask|bipap)') THEN 1
                ELSE 0
            END
        ) AS cpap
    FROM co
    INNER JOIN `physionet-data.mimiciv_3_1_icu.chartevents` ce
        ON co.stay_id = ce.stay_id
            AND ce.charttime > co.starttime
            AND ce.charttime <= co.endtime
    WHERE ce.itemid = 226732
        AND REGEXP_CONTAINS(LOWER(ce.value), '(cpap mask|bipap)')
    GROUP BY co.subject_id, co.stay_id, co.starttime, co.endtime
)

-- surgical-service flag; combined with admission_type to define
-- scheduled vs unscheduled surgical vs medical
, surgflag AS (
    SELECT adm.hadm_id
        , CASE
            WHEN LOWER(curr_service) LIKE '%surg%' THEN 1 ELSE 0
        END AS surgical
        , ROW_NUMBER() OVER (
            PARTITION BY adm.hadm_id
            ORDER BY transfertime
        ) AS serviceorder
    FROM `physionet-data.mimiciv_3_1_hosp.admissions` adm
    LEFT JOIN `physionet-data.mimiciv_3_1_hosp.services` se
        ON adm.hadm_id = se.hadm_id
    WHERE adm.hadm_id IN (SELECT hadm_id FROM co)
)

-- comorbidity flags from ICD codes (hospital-admission level)
, comorb AS (
    SELECT hadm_id
        , MAX(CASE
            WHEN icd_version = 9
                AND SUBSTR(icd_code, 1, 3) BETWEEN '042' AND '044' THEN 1
            WHEN icd_version = 10
                AND SUBSTR(icd_code, 1, 3) BETWEEN 'B20' AND 'B22' THEN 1
            WHEN icd_version = 10 AND SUBSTR(icd_code, 1, 3) = 'B24' THEN 1
            ELSE 0 END) AS aids
        , MAX(
            CASE WHEN icd_version = 9 THEN
                CASE
                    WHEN SUBSTR(icd_code, 1, 5) BETWEEN '20000' AND '20238' THEN 1
                    WHEN SUBSTR(icd_code, 1, 5) BETWEEN '20240' AND '20248' THEN 1
                    WHEN SUBSTR(icd_code, 1, 5) BETWEEN '20250' AND '20302' THEN 1
                    WHEN SUBSTR(icd_code, 1, 5) BETWEEN '20310' AND '20312' THEN 1
                    WHEN SUBSTR(icd_code, 1, 5) BETWEEN '20302' AND '20382' THEN 1
                    WHEN SUBSTR(icd_code, 1, 5) BETWEEN '20400' AND '20522' THEN 1
                    WHEN SUBSTR(icd_code, 1, 5) BETWEEN '20580' AND '20702' THEN 1
                    WHEN SUBSTR(icd_code, 1, 5) BETWEEN '20720' AND '20892' THEN 1
                    WHEN SUBSTR(icd_code, 1, 4) IN ('2386', '2733') THEN 1
                    ELSE 0 END
            WHEN icd_version = 10
                AND SUBSTR(icd_code, 1, 3) BETWEEN 'C81' AND 'C96' THEN 1
            ELSE 0 END) AS hem
        , MAX(CASE
            WHEN icd_version = 9 THEN
                CASE
                    WHEN SUBSTR(icd_code, 1, 4) BETWEEN '1960' AND '1991' THEN 1
                    WHEN SUBSTR(icd_code, 1, 5) BETWEEN '20970' AND '20975' THEN 1
                    WHEN SUBSTR(icd_code, 1, 5) IN ('20979', '78951') THEN 1
                    ELSE 0 END
            WHEN icd_version = 10
                AND SUBSTR(icd_code, 1, 3) BETWEEN 'C77' AND 'C79' THEN 1
            WHEN icd_version = 10 AND SUBSTR(icd_code, 1, 4) = 'C800' THEN 1
            ELSE 0 END) AS mets
    FROM `physionet-data.mimiciv_3_1_hosp.diagnoses_icd`
    WHERE hadm_id IN (SELECT hadm_id FROM co)
    GROUP BY hadm_id
)

-- PaO2/FiO2: only counts when the patient is ventilated or on CPAP
, pafi1 AS (
    SELECT
        co.stay_id
        , bg.charttime
        , pao2fio2ratio AS pao2fio2
        , CASE WHEN vd.stay_id IS NOT NULL THEN 1 ELSE 0 END AS vent
        , CASE WHEN cp.subject_id IS NOT NULL THEN 1 ELSE 0 END AS cpap
    FROM co
    LEFT JOIN `physionet-data.mimiciv_3_1_derived.bg` bg
        ON co.subject_id = bg.subject_id
            AND bg.specimen = 'ART.'
            AND bg.charttime > co.starttime
            AND bg.charttime <= co.endtime
    LEFT JOIN `physionet-data.mimiciv_3_1_derived.ventilation` vd
        ON co.stay_id = vd.stay_id
            AND bg.charttime > vd.starttime
            AND bg.charttime <= vd.endtime
            AND vd.ventilation_status = 'InvasiveVent'
    LEFT JOIN cpap cp
        ON bg.subject_id = cp.subject_id
            AND bg.charttime > cp.starttime
            AND bg.charttime <= cp.endtime
)

, pafi2 AS (
    SELECT stay_id
        , MIN(pao2fio2) AS pao2fio2_vent_min
    FROM pafi1
    WHERE vent = 1 OR cpap = 1
    GROUP BY stay_id
)

, gcs AS (
    SELECT co.stay_id
        , MIN(gcs.gcs) AS mingcs
    FROM co
    LEFT JOIN `physionet-data.mimiciv_3_1_derived.gcs` gcs
        ON co.stay_id = gcs.stay_id
            AND co.starttime < gcs.charttime
            AND gcs.charttime <= co.endtime
    GROUP BY co.stay_id
)

, vital AS (
    SELECT
        co.stay_id
        , MIN(vital.heart_rate) AS heartrate_min
        , MAX(vital.heart_rate) AS heartrate_max
        , MIN(vital.sbp) AS sysbp_min
        , MAX(vital.sbp) AS sysbp_max
        , MIN(vital.temperature) AS tempc_min
        , MAX(vital.temperature) AS tempc_max
    FROM co
    LEFT JOIN `physionet-data.mimiciv_3_1_derived.vitalsign` vital
        ON co.subject_id = vital.subject_id
            AND co.starttime < vital.charttime
            AND co.endtime >= vital.charttime
    GROUP BY co.stay_id
)

, uo AS (
    SELECT
        co.stay_id
        , SUM(uo.urineoutput) AS urineoutput
    FROM co
    LEFT JOIN `physionet-data.mimiciv_3_1_derived.urine_output` uo
        ON co.stay_id = uo.stay_id
            AND co.starttime < uo.charttime
            AND co.endtime >= uo.charttime
    GROUP BY co.stay_id
)

, labs AS (
    SELECT
        co.stay_id
        , MIN(labs.bun) AS bun_min
        , MAX(labs.bun) AS bun_max
        , MIN(labs.potassium) AS potassium_min
        , MAX(labs.potassium) AS potassium_max
        , MIN(labs.sodium) AS sodium_min
        , MAX(labs.sodium) AS sodium_max
        , MIN(labs.bicarbonate) AS bicarbonate_min
        , MAX(labs.bicarbonate) AS bicarbonate_max
    FROM co
    LEFT JOIN `physionet-data.mimiciv_3_1_derived.chemistry` labs
        ON co.subject_id = labs.subject_id
            AND co.starttime < labs.charttime
            AND co.endtime >= labs.charttime
    GROUP BY co.stay_id
)

, cbc AS (
    SELECT
        co.stay_id
        , MIN(cbc.wbc) AS wbc_min
        , MAX(cbc.wbc) AS wbc_max
    FROM co
    LEFT JOIN `physionet-data.mimiciv_3_1_derived.complete_blood_count` cbc
        ON co.subject_id = cbc.subject_id
            AND co.starttime < cbc.charttime
            AND co.endtime >= cbc.charttime
    GROUP BY co.stay_id
)

, enz AS (
    SELECT
        co.stay_id
        , MIN(enz.bilirubin_total) AS bilirubin_min
        , MAX(enz.bilirubin_total) AS bilirubin_max
    FROM co
    LEFT JOIN `physionet-data.mimiciv_3_1_derived.enzyme` enz
        ON co.subject_id = enz.subject_id
            AND co.starttime < enz.charttime
            AND co.endtime >= enz.charttime
    GROUP BY co.stay_id
)

-- Final output is one row per sampled stay
-- NULL indicates an unavailable or non-qualifying measurement.
SELECT
    co.subject_id
    , co.hadm_id
    , co.stay_id
    , adm.hospital_expire_flag

    , va.age
    , vital.heartrate_min AS hr_min
    , vital.heartrate_max AS hr_max
    , vital.sysbp_min AS sbp_min
    , vital.sysbp_max AS sbp_max
    , vital.tempc_max AS temp_max
    , pf.pao2fio2_vent_min          
    , uo.urineoutput AS uo_24h
    , labs.bun_max
    , cbc.wbc_min
    , cbc.wbc_max
    , labs.potassium_min AS k_min
    , labs.potassium_max AS k_max
    , labs.sodium_min AS na_min
    , labs.sodium_max AS na_max
    , labs.bicarbonate_min AS hco3_min
    , labs.bicarbonate_max AS hco3_max
    , enz.bilirubin_max AS bili_max
    , gcs.mingcs AS gcs_min
    , comorb.aids
    , comorb.hem
    , comorb.mets
    , CASE
        WHEN adm.admission_type = 'ELECTIVE' AND sf.surgical = 1
            THEN 'ScheduledSurgical'
        WHEN adm.admission_type != 'ELECTIVE' AND sf.surgical = 1
            THEN 'UnscheduledSurgical'
        ELSE 'Medical'
    END AS admtype
FROM co
INNER JOIN `physionet-data.mimiciv_3_1_hosp.admissions` adm
    ON co.hadm_id = adm.hadm_id
LEFT JOIN `physionet-data.mimiciv_3_1_derived.age` va
    ON co.hadm_id = va.hadm_id
LEFT JOIN pafi2 pf ON co.stay_id = pf.stay_id
LEFT JOIN surgflag sf ON co.hadm_id = sf.hadm_id AND sf.serviceorder = 1
LEFT JOIN comorb ON co.hadm_id = comorb.hadm_id
LEFT JOIN gcs ON co.stay_id = gcs.stay_id
LEFT JOIN vital ON co.stay_id = vital.stay_id
LEFT JOIN uo ON co.stay_id = uo.stay_id
LEFT JOIN labs ON co.stay_id = labs.stay_id
LEFT JOIN cbc ON co.stay_id = cbc.stay_id
LEFT JOIN enz ON co.stay_id = enz.stay_id
ORDER BY co.stay_id;