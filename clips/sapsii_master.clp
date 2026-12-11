
;; ========================================
;; SAPS II MASTER FILE
;; ========================================

(clear)

;; Load patient template
(load "pt_template.clp")

;; Load individual scoring rules
(load "sapsii_age.clp")
(load "sapsii_heartrate.clp")
(load "sapsii_sbp.clp")
(load "sapsii_temp.clp")
(load "sapsii_gcs.clp")
(load "sapsii_pafi.clp")
(load "sapsii_bun.clp")
(load "sapsii_urine.clp")
(load "sapsii_sodium.clp")
(load "sapsii_potassium.clp")
(load "sapsii_bicarbonate.clp")
(load "sapsii_bilirubin.clp")
(load "sapsii_wbc.clp")
(load "sapsii_chronic.clp")
(load "sapsii_admission.clp")

;; Load total scoring and mortality rules
(load "sapsii_total.clp")
(load "sapsii_mortality.clp")

;; Load export function
(load "sapsii_export.clp")

;; ========================================
;; Zero-point scoring
;; ========================================

;; Load patient data with missing as unknown
(printout t crlf "Zero-point scoring" crlf)
(load "patients_zero.clp")

(reset)
(run)
(export-results "../data/results_zero.csv")

;; ========================================
;; Mean imputation
;; ========================================

(printout t crlf "Mean imputation" crlf)

;; Remove previous patient-data definition
(undeffacts cohort)

;; Load mean-imputed patients
(load "patients_mean.clp")

;; Reset clears previous patient facts and scores
(reset)
(run)
(export-results "../data/results_mean.csv")

;; ========================================
;; Mean imputation, PaO2/FiO2 not imputed
;; ========================================

(printout t crlf "Mean imputation, PaO2/FiO2 not imputed" crlf)
(undeffacts cohort)
(load "patients_mean_labs.clp")
(reset)
(run)
(export-results "../data/results_mean_labs.csv")

;; ========================================
;; Worst-case imputation
;; ========================================

(printout t crlf "Worst-case imputation" crlf)
(undeffacts cohort)
(load "patients_worst.clp")
(reset)
(run)
(export-results "../data/results_worst.csv")

;; ========================================
;; Worst-case imputation, PaO2/FiO2 not imputed
;; ========================================

(printout t crlf "Worst-case imputation, PaO2/FiO2 not imputed" crlf)
(undeffacts cohort)
(load "patients_worst_labs.clp")
(reset)
(run)
(export-results "../data/results_worst_labs.csv")

(printout t crlf "All experiments completed." crlf)
