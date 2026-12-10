
;; ========================================
;; Potassium
;; ========================================

(deftemplate potassium-score
    (slot stay_id)
    (slot points (default 0))
)

;; ========================================
;; Potassium Scoring Function
;; ========================================

(deffunction potassium-points (?k)

    ;; Unknown potassium: 0 points
    (if (not (numberp ?k)) then
        (return 0)
    )

    ;; Potassium < 3.0: 3 points
    (if (< ?k 3.0) then
        (return 3)
    )

    ;; Potassium 3.0-4.9: 0 points
    (if (< ?k 5.0) then
        (return 0)
    )

    ;; Potassium >= 5.0: 3 points
    (return 3)
)

;; ========================================
;; Potassium Scoring Rule
;; ========================================

(defrule calculate-potassium-score
    (patient
        (stay_id ?id)
        (k_min ?min)
        (k_max ?max)
    )
    (not (potassium-score (stay_id ?id)))
    =>
    (bind ?min_points (potassium-points ?min))
    (bind ?max_points (potassium-points ?max))

    ;; Select the higher score
    (bind ?points (max ?min_points ?max_points))

    (assert
        (potassium-score
            (stay_id ?id)
            (points ?points)
        )
    )
)

;; ========================================
;; Print Potassium Score
;; ========================================

(defrule print-potassium-score
    (potassium-score
        (stay_id ?id)
        (points ?points)
    )
    =>
    (printout t
        "Patient ID: " ?id
        " | SAPS II Potassium Score: " ?points
        crlf
    )
)
