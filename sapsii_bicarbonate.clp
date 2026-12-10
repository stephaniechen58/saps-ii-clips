
;; ========================================
;; Bicarbonate
;; ========================================

(deftemplate bicarbonate-score
    (slot stay_id)
    (slot points (default 0))
)

;; ========================================
;; Bicarbonate Scoring Function
;; ========================================

(deffunction bicarbonate-points (?hco3)

    ;; Unknown bicarbonate: 0 points
    (if (not (numberp ?hco3)) then
        (return 0)
    )

    ;; Bicarbonate < 15: 6 points
    (if (< ?hco3 15) then
        (return 6)
    )

    ;; Bicarbonate 15-19: 3 points
    (if (< ?hco3 20) then
        (return 3)
    )

    ;; Bicarbonate >= 20: 0 points
    (return 0)
)

;; ========================================
;; Bicarbonate Scoring Rule
;; ========================================

(defrule calculate-bicarbonate-score
    (patient
        (stay_id ?id)
        (hco3_min ?hco3)
    )
    (not (bicarbonate-score (stay_id ?id)))
    =>
    (assert
        (bicarbonate-score
            (stay_id ?id)
            (points (bicarbonate-points ?hco3))
        )
    )
)

;; ========================================
;; Print Bicarbonate Score
;; ========================================

(defrule print-bicarbonate-score
    (bicarbonate-score
        (stay_id ?id)
        (points ?points)
    )
    =>
    (printout t
        "Patient ID: " ?id
        " | SAPS II Bicarbonate Score: " ?points
        crlf
    )
)
