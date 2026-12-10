
;; ========================================
;; Age
;; ========================================

;; Age score
(deftemplate age-score
    (slot stay_id)
    (slot points (default 0))
)

;; ========================================
;; Age Scoring Function
;; ========================================

(deffunction age-points (?age)

    ;; Unknown age: 0 points
    (if (not (numberp ?age)) then
        (return 0)
    )

    ;; Age < 40: 0 points
    (if (< ?age 40) then
        (return 0)
    )

    ;; Age 40-59: 7 points
    (if (< ?age 60) then
        (return 7)
    )

    ;; Age 60-69: 12 points
    (if (< ?age 70) then
        (return 12)
    )

    ;; Age 70-74: 15 points
    (if (< ?age 75) then
        (return 15)
    )

    ;; Age 75-79: 16 points
    (if (< ?age 80) then
        (return 16)
    )

    ;; Age >= 80: 18 points
    (return 18)
)

;; ========================================
;; Age Scoring Rule
;; ========================================

(defrule calculate-age-score
    (patient
        (stay_id ?id)
        (age ?age)
    )
    (not (age-score (stay_id ?id)))
    =>
    (assert
        (age-score
            (stay_id ?id)
            (points (age-points ?age))
        )
    )
)

;; ========================================
;; Print Age Score
;; ========================================

(defrule print-age-score
    (age-score
        (stay_id ?id)
        (points ?points)
    )
    =>
    (printout t
        "Patient ID: " ?id
        " | SAPS II Age Score: " ?points
        crlf
    )
)

