
;; ========================================
;; Admission Type
;; ========================================

(deftemplate admission-score
    (slot stay_id)
    (slot points (default 0))
)

;; ========================================
;; Admission Type Scoring Function
;; ========================================

(deffunction admission-points (?admtype)

    ;; Scheduled surgical: 0 points
    (if (eq ?admtype ScheduledSurgical) then
        (return 0)
    )

    ;; Medical: 6 points
    (if (eq ?admtype Medical) then
        (return 6)
    )

    ;; Unscheduled surgical: 8 points
    (if (eq ?admtype UnscheduledSurgical) then
        (return 8)
    )

    ;; Unknown admission type: 0 points
    (return 0)
)

;; ========================================
;; Admission Type Scoring Rule
;; ========================================

(defrule calculate-admission-score
    (patient
        (stay_id ?id)
        (admtype ?admtype)
    )
    (not (admission-score (stay_id ?id)))
    =>
    (assert
        (admission-score
            (stay_id ?id)
            (points (admission-points ?admtype))
        )
    )
)

;; ========================================
;; Print Admission Type Score
;; ========================================

(defrule print-admission-score
    (admission-score
        (stay_id ?id)
        (points ?points)
    )
    =>
    (printout t
        "Patient ID: " ?id
        " | SAPS II Admission Score: " ?points
        crlf
    )
)