
;; ========================================
;; Glasgow Coma Scale (GCS)
;; ========================================

;; GCS score
(deftemplate gcs-score
    (slot stay_id)
    (slot points (default 0))
)

;; ========================================
;; GCS Scoring Function
;; ========================================

(deffunction gcs-points (?gcs)

    ;; Unknown GCS: 0 points
    (if (not (numberp ?gcs)) then
        (return 0)
    )

    ;; GCS < 6: 26 points
    (if (< ?gcs 6) then
        (return 26)
    )

    ;; GCS 6-8: 13 points
    (if (< ?gcs 9) then
        (return 13)
    )

    ;; GCS 9-10: 7 points
    (if (< ?gcs 11) then
        (return 7)
    )

    ;; GCS 11-13: 5 points
    (if (< ?gcs 14) then
        (return 5)
    )

    ;; GCS 14-15: 0 points
    (return 0)
)

;; ========================================
;; GCS Scoring Rule
;; ========================================

(defrule calculate-gcs-score
    (patient
        (stay_id ?id)
        (gcs_min ?gcs)
    )
    (not (gcs-score (stay_id ?id)))
    =>
    (assert
        (gcs-score
            (stay_id ?id)
            (points (gcs-points ?gcs))
        )
    )
)

;; ========================================
;; Print GCS Score
;; ========================================

(defrule print-gcs-score
    (gcs-score
        (stay_id ?id)
        (points ?points)
    )
    =>
    (printout t
        "Patient ID: " ?id
        " | SAPS II GCS Score: " ?points
        crlf
    )
)
