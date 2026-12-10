
;; ========================================
;; Blood Urea Nitrogen (BUN)
;; ========================================

;; BUN score
(deftemplate bun-score
    (slot stay_id)
    (slot points (default 0))
)

;; ========================================
;; BUN Scoring Function
;; ========================================

(deffunction bun-points (?bun)

    ;; Unknown BUN: 0 points
    (if (not (numberp ?bun)) then
        (return 0)
    )

    ;; BUN < 28: 0 points
    (if (< ?bun 28) then
        (return 0)
    )

    ;; BUN 28-83: 6 points
    (if (< ?bun 84) then
        (return 6)
    )

    ;; BUN >= 84: 10 points
    (return 10)
)

;; ========================================
;; BUN Scoring Rule
;; ========================================

(defrule calculate-bun-score
    (patient
        (stay_id ?id)
        (bun_max ?bun)
    )
    (not (bun-score (stay_id ?id)))
    =>
    (assert
        (bun-score
            (stay_id ?id)
            (points (bun-points ?bun))
        )
    )
)

;; ========================================
;; Print BUN Score
;; ========================================

(defrule print-bun-score
    (bun-score
        (stay_id ?id)
        (points ?points)
    )
    =>
    (printout t
        "Patient ID: " ?id
        " | SAPS II BUN Score: " ?points
        crlf
    )
)
