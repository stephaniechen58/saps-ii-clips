
;; ========================================
;; SAPS II Predicted Mortality
;; ========================================

;; Mortality prediction
(deftemplate mortality-prediction
    (slot stay_id)
    (slot probability)
)

;; ========================================
;; Mortality Probability Function
;; ========================================

(deffunction mortality-probability (?score)

    ;; SAPS II logistic equation
    (bind ?logit
        (+
            -7.7631
            (* 0.0737 ?score)
            (* 0.9971 (log (+ ?score 1)))
        )
    )

    ;; Convert logit to probability
    (bind ?probability
        (/ 1.0 (+ 1.0 (exp (* -1 ?logit))))
    )

    (return ?probability)
)

;; ========================================
;; Calculate Predicted Mortality
;; ========================================

(defrule calculate-mortality

    (total-score
        (stay_id ?id)
        (points ?score)
    )

    ;; Avoid duplicate predictions
    (not (mortality-prediction (stay_id ?id)))

    =>
    (assert
        (mortality-prediction
            (stay_id ?id)
            (probability (mortality-probability ?score))
        )
    )
)

;; ========================================
;; Print Mortality Prediction
;; ========================================

(defrule print-mortality-prediction

    (total-score
        (stay_id ?id)
        (points ?score)
    )

    (mortality-prediction
        (stay_id ?id)
        (probability ?probability)
    )

    =>
    (printout t
        "Patient ID: " ?id
        " | SAPS II Score: " ?score
        " | Predicted Mortality: "
        (* ?probability 100) "%"
        crlf
    )
)
