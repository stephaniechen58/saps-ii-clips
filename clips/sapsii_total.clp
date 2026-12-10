
;; ========================================
;; Total SAPS II Score
;; ========================================

(deftemplate total-score
    (slot stay_id)
    (slot points)
)

;; ========================================
;; Calculate Total Score
;; ========================================

(defrule calculate-total-score

    ;; Match all component scores by patient ID
    (age-score (stay_id ?id) (points ?age))
    (heart-rate-score (stay_id ?id) (points ?hr))
    (sbp-score (stay_id ?id) (points ?sbp))
    (temp-score (stay_id ?id) (points ?temp))
    (gcs-score (stay_id ?id) (points ?gcs))
    (pafi-score (stay_id ?id) (points ?pafi))
    (bun-score (stay_id ?id) (points ?bun))
    (urine-score (stay_id ?id) (points ?urine))
    (sodium-score (stay_id ?id) (points ?na))
    (potassium-score (stay_id ?id) (points ?k))
    (bicarbonate-score (stay_id ?id) (points ?hco3))
    (bilirubin-score (stay_id ?id) (points ?bili))
    (wbc-score (stay_id ?id) (points ?wbc))
    (chronic-score (stay_id ?id) (points ?chronic))
    (admission-score (stay_id ?id) (points ?admission))

    ;; Avoid duplicate total scores
    (not (total-score (stay_id ?id)))

    =>
    ;; Sum all 15 components
    (bind ?total
        (+
            ?age ?hr ?sbp ?temp ?gcs
            ?pafi ?bun ?urine ?na ?k
            ?hco3 ?bili ?wbc ?chronic ?admission
        )
    )

    ;; Store total score
    (assert
        (total-score
            (stay_id ?id)
            (points ?total)
        )
    )
)

;; ========================================
;; Print Total Score
;; ========================================

(defrule print-total-score
    (total-score
        (stay_id ?id)
        (points ?total)
    )
    =>
    (printout t
        "Patient ID: " ?id
        " | TOTAL SAPS II Score: " ?total
        crlf
    )
)
