
;; ========================================
;; White Blood Cell Count (WBC)
;; ========================================

(deftemplate wbc-score
    (slot stay_id)
    (slot points (default 0))
)

;; ========================================
;; WBC Scoring Function
;; ========================================

(deffunction wbc-points (?wbc)

    ;; Unknown WBC: 0 points
    (if (not (numberp ?wbc)) then
        (return 0)
    )

    ;; WBC < 1.0: 12 points
    (if (< ?wbc 1.0) then
        (return 12)
    )

    ;; WBC 1.0-19.9: 0 points
    (if (< ?wbc 20.0) then
        (return 0)
    )

    ;; WBC >= 20.0: 3 points
    (return 3)
)

;; ========================================
;; WBC Scoring Rule
;; ========================================

(defrule calculate-wbc-score
    (patient
        (stay_id ?id)
        (wbc_min ?min)
        (wbc_max ?max)
    )
    (not (wbc-score (stay_id ?id)))
    =>
    (bind ?min_points (wbc-points ?min))
    (bind ?max_points (wbc-points ?max))

    ;; Select the higher score
    (bind ?points (max ?min_points ?max_points))

    (assert
        (wbc-score
            (stay_id ?id)
            (points ?points)
        )
    )
)

;; ========================================
;; Print WBC Score
;; ========================================

(defrule print-wbc-score
    (wbc-score
        (stay_id ?id)
        (points ?points)
    )
    =>
    (printout t
        "Patient ID: " ?id
        " | SAPS II WBC Score: " ?points
        crlf
    )
)
