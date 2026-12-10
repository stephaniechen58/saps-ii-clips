
;; ========================================
;; Sodium
;; ========================================

(deftemplate sodium-score
    (slot stay_id)
    (slot points (default 0))
)

;; ========================================
;; Sodium Scoring Function
;; ========================================

(deffunction sodium-points (?na)

    ;; Unknown sodium: 0 points
    (if (not (numberp ?na)) then
        (return 0)
    )

    ;; Sodium < 125: 5 points
    (if (< ?na 125) then
        (return 5)
    )

    ;; Sodium 125-144: 0 points
    (if (< ?na 145) then
        (return 0)
    )

    ;; Sodium >= 145: 1 point
    (return 1)
)

;; ========================================
;; Sodium Scoring Rule
;; ========================================

(defrule calculate-sodium-score
    (patient
        (stay_id ?id)
        (na_min ?min)
        (na_max ?max)
    )
    (not (sodium-score (stay_id ?id)))
    =>
    (bind ?min_points (sodium-points ?min))
    (bind ?max_points (sodium-points ?max))

    ;; Select the higher score
    (bind ?points (max ?min_points ?max_points))

    (assert
        (sodium-score
            (stay_id ?id)
            (points ?points)
        )
    )
)

;; ========================================
;; Print Sodium Score
;; ========================================

(defrule print-sodium-score
    (sodium-score
        (stay_id ?id)
        (points ?points)
    )
    =>
    (printout t
        "Patient ID: " ?id
        " | SAPS II Sodium Score: " ?points
        crlf
    )
)
