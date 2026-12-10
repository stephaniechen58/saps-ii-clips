
;; ========================================
;; Chronic Disease
;; ========================================

(deftemplate chronic-score
    (slot stay_id)
    (slot points (default 0))
)

;; ========================================
;; Chronic Disease Scoring Rule
;; ========================================

(defrule calculate-chronic-score
    (patient
        (stay_id ?id)
        (aids ?aids)
        (hem ?hem)
        (mets ?mets)
    )
    (not (chronic-score (stay_id ?id)))
    =>
    ;; Start with 0 points
    (bind ?points 0)

    ;; Metastatic cancer: 9 points
    (if (eq ?mets 1) then
        (bind ?points (max ?points 9))
    )

    ;; Hematologic malignancy: 10 points
    (if (eq ?hem 1) then
        (bind ?points (max ?points 10))
    )

    ;; AIDS: 17 points
    (if (eq ?aids 1) then
        (bind ?points (max ?points 17))
    )

    (assert
        (chronic-score
            (stay_id ?id)
            (points ?points)
        )
    )
)

;; ========================================
;; Print Chronic Disease Score
;; ========================================

(defrule print-chronic-score
    (chronic-score
        (stay_id ?id)
        (points ?points)
    )
    =>
    (printout t
        "Patient ID: " ?id
        " | SAPS II Chronic Disease Score: " ?points
        crlf
    )
)
