
-- Google BigQuery to build eligible patient pool (250 deaths + 250 survivors)
-- Source dataset: PhysioNet MIMIC-IV v3.1
-- Eligibility critieria: 
        -- first ICU stay per patient
        -- adult (>= 18), ICU stay >= 24 hours
        -- not a coronary care unit stay
        -- not a cardiac surgery/CVICU stay
        -- no burn diagnosis (ICD-9 940-949, ICD-10 T20-T32)
-- Rows are ordered by a hash of stay_id and a seed string

CREATE OR REPLACE TABLE `bmin5200-mimic.saps2_project.sampled_stays` AS

WITH first_stay AS (
    SELECT
        ie.subject_id
        , ie.hadm_id
        , ie.stay_id
        , ie.first_careunit
        , ie.los
        , ROW_NUMBER() OVER (
            PARTITION BY ie.subject_id
            ORDER BY ie.intime
        ) AS stay_num
    FROM `physionet-data.mimiciv_3_1_icu.icustays` ie
)

, burn_adm AS (
    SELECT DISTINCT hadm_id
    FROM `physionet-data.mimiciv_3_1_hosp.diagnoses_icd`
    WHERE (icd_version = 9 AND SUBSTR(icd_code, 1, 3) BETWEEN '940' AND '949')
       OR (icd_version = 10 AND SUBSTR(icd_code, 1, 3) BETWEEN 'T20' AND 'T32')
)

, pool AS (
    SELECT
        fs.stay_id
        , fs.hadm_id
        , adm.hospital_expire_flag
    FROM first_stay fs
    INNER JOIN `physionet-data.mimiciv_3_1_hosp.admissions` adm
        ON fs.hadm_id = adm.hadm_id
    INNER JOIN `physionet-data.mimiciv_3_1_derived.age` va
        ON fs.hadm_id = va.hadm_id
    WHERE fs.stay_num = 1
        AND va.age >= 18
        AND fs.los >= 1.0
        AND fs.first_careunit NOT IN (
            'Coronary Care Unit (CCU)'
            , 'Cardiac Vascular Intensive Care Unit (CVICU)'
        )
        AND fs.hadm_id NOT IN (SELECT hadm_id FROM burn_adm)
)

, ranked AS (
    SELECT
        stay_id
        , hospital_expire_flag
        , ROW_NUMBER() OVER (
            PARTITION BY hospital_expire_flag
            ORDER BY FARM_FINGERPRINT(CONCAT(CAST(stay_id AS STRING), 'seed42'))
        ) AS rn
    FROM pool
)

SELECT
    stay_id
    , hospital_expire_flag
FROM ranked
WHERE rn <= 250;