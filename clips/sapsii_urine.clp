
;; ========================================
;; Urine Output
;; ========================================

;; Urine output score
(deftemplate urine-score
    (slot stay_id)
    (slot points (default 0))
)

;; ========================================
;; Urine Output Scoring Function
;; ========================================

(deffunction urine-points (?uo)

    ;; Unknown urine output: 0 points
    (if (not (numberp ?uo)) then
        (return 0)
    )

    ;; Urine output < 500 mL: 11 points
    (if (< ?uo 500) then
        (return 11)
    )

    ;; Urine output 500-999 mL: 4 points
    (if (< ?uo 1000) then
        (return 4)
    )

    ;; Urine output >= 1000 mL: 0 points
    (return 0)
)

;; ========================================
;; Urine Output Scoring Rule
;; ========================================

(defrule calculate-urine-score
    (patient
        (stay_id ?id)
        (uo_24h ?uo)
    )
    (not (urine-score (stay_id ?id)))
    =>
    (assert
        (urine-score
            (stay_id ?id)
            (points (urine-points ?uo))
        )
    )
)

;; ========================================
;; Print Urine Output Score
;; ========================================

(defrule print-urine-score
    (urine-score
        (stay_id ?id)
        (points ?points)
    )
    =>
    (printout t
        "Patient ID: " ?id
        " | SAPS II Urine Output Score: " ?points
        crlf
    )
)
