
;; ========================================
;; Temperature
;; ========================================

;; Temperature score
(deftemplate temp-score
    (slot stay_id)
    (slot points (default 0))
)

;; ========================================
;; Temperature Scoring Function
;; ========================================

(deffunction temp-points (?temp)

    ;; Unknown temperature: 0 points
    (if (not (numberp ?temp)) then
        (return 0)
    )

    ;; Temperature >= 39 C: 3 points
    (if (>= ?temp 39) then
        (return 3)
    )

    ;; Temperature < 39 C: 0 points
    (return 0)
)

;; ========================================
;; Temperature Scoring Rule
;; ========================================

(defrule calculate-temp-score
    (patient
        (stay_id ?id)
        (temp_max ?temp)
    )
    (not (temp-score (stay_id ?id)))
    =>
    (assert
        (temp-score
            (stay_id ?id)
            (points (temp-points ?temp))
        )
    )
)

;; ========================================
;; Print Temperature Score
;; ========================================

(defrule print-temp-score
    (temp-score
        (stay_id ?id)
        (points ?points)
    )
    =>
    (printout t
        "Patient ID: " ?id
        " | SAPS II Temperature Score: " ?points
        crlf
    )
)
