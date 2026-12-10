
;; ========================================
;; PaO2 / FiO2 Ratio
;; ========================================

;; PaO2/FiO2 score
(deftemplate pafi-score
    (slot stay_id)
    (slot points (default 0))
)

;; ========================================
;; PaO2/FiO2 Scoring Function
;; ========================================

(deffunction pafi-points (?pafi)

    ;; Unknown or no qualifying measurement: 0 points
    (if (not (numberp ?pafi)) then
        (return 0)
    )

    ;; PaO2/FiO2 < 100: 11 points
    (if (< ?pafi 100) then
        (return 11)
    )

    ;; PaO2/FiO2 100-199: 9 points
    (if (< ?pafi 200) then
        (return 9)
    )

    ;; PaO2/FiO2 >= 200: 6 points
    (return 6)
)

;; ========================================
;; PaO2/FiO2 Scoring Rule
;; ========================================

(defrule calculate-pafi-score
    (patient
        (stay_id ?id)
        (pao2fio2_vent_min ?pafi)
    )
    (not (pafi-score (stay_id ?id)))
    =>
    (assert
        (pafi-score
            (stay_id ?id)
            (points (pafi-points ?pafi))
        )
    )
)

;; ========================================
;; Print PaO2/FiO2 Score
;; ========================================

(defrule print-pafi-score
    (pafi-score
        (stay_id ?id)
        (points ?points)
    )
    =>
    (printout t
        "Patient ID: " ?id
        " | SAPS II PaO2/FiO2 Score: " ?points
        crlf
    )
)
