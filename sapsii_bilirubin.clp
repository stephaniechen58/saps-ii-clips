
;; ========================================
;; Bilirubin
;; ========================================

(deftemplate bilirubin-score
    (slot stay_id)
    (slot points (default 0))
)

;; ========================================
;; Bilirubin Scoring Function
;; ========================================

(deffunction bilirubin-points (?bili)

    ;; Unknown bilirubin: 0 points
    (if (not (numberp ?bili)) then
        (return 0)
    )

    ;; Bilirubin < 4.0: 0 points
    (if (< ?bili 4.0) then
        (return 0)
    )

    ;; Bilirubin 4.0-5.9: 4 points
    (if (< ?bili 6.0) then
        (return 4)
    )

    ;; Bilirubin >= 6.0: 9 points
    (return 9)
)

;; ========================================
;; Bilirubin Scoring Rule
;; ========================================

(defrule calculate-bilirubin-score
    (patient
        (stay_id ?id)
        (bili_max ?bili)
    )
    (not (bilirubin-score (stay_id ?id)))
    =>
    (assert
        (bilirubin-score
            (stay_id ?id)
            (points (bilirubin-points ?bili))
        )
    )
)

;; ========================================
;; Print Bilirubin Score
;; ========================================

(defrule print-bilirubin-score
    (bilirubin-score
        (stay_id ?id)
        (points ?points)
    )
    =>
    (printout t
        "Patient ID: " ?id
        " | SAPS II Bilirubin Score: " ?points
        crlf
    )
)
