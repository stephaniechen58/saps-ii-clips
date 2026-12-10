
;; ========================================
;; Systolic Blood Pressure
;; ========================================

;; Systolic BP score
(deftemplate sbp-score
    (slot stay_id)
    (slot points (default 0))
)

;; ========================================
;; Systolic BP Scoring Function
;; ========================================

(deffunction sbp-points (?sbp)

    ;; Unknown SBP: 0 points
    (if (not (numberp ?sbp)) then
        (return 0)
    )

    ;; SBP < 70: 13 points
    (if (< ?sbp 70) then
        (return 13)
    )

    ;; SBP 70-99: 5 points
    (if (< ?sbp 100) then
        (return 5)
    )

    ;; SBP 100-199: 0 points
    (if (< ?sbp 200) then
        (return 0)
    )

    ;; SBP >= 200: 2 points
    (return 2)
)

;; ========================================
;; Systolic BP Scoring Rule
;; ========================================

(defrule calculate-sbp-score
    (patient
        (stay_id ?id)
        (sbp_min ?min)
        (sbp_max ?max)
    )
    (not (sbp-score (stay_id ?id)))
    =>
    (bind ?min_points (sbp-points ?min))
    (bind ?max_points (sbp-points ?max))

    ;; Select the higher score
    (bind ?points (max ?min_points ?max_points))

    (assert
        (sbp-score
            (stay_id ?id)
            (points ?points)
        )
    )
)

;; ========================================
;; Print Systolic BP Score
;; ========================================

(defrule print-sbp-score
    (sbp-score
        (stay_id ?id)
        (points ?points)
    )
    =>
    (printout t
        "Patient ID: " ?id
        " | SAPS II SBP Score: " ?points
        crlf
    )
)
