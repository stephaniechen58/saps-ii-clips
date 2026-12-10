
;; ========================================
;; Heart Rate
;; ========================================

;; Heart rate score
(deftemplate heart-rate-score
    (slot stay_id)
    (slot points (default 0))
)

;; ========================================
;; Heart Rate Scoring Function
;; ========================================

(deffunction hr-points (?hr)

    ;; Unknown heart rate: 0 points
    (if (not (numberp ?hr)) then
        (return 0)
    )

    ;; Heart rate < 40: 11 points
    (if (< ?hr 40) then
        (return 11)
    )

    ;; Heart rate 40-69: 2 points
    (if (< ?hr 70) then
        (return 2)
    )

    ;; Heart rate 70-119: 0 points
    (if (< ?hr 120) then
        (return 0)
    )

    ;; Heart rate 120-159: 4 points
    (if (< ?hr 160) then
        (return 4)
    )

    ;; Heart rate >= 160: 7 points
    (return 7)
)

;; ========================================
;; Heart Rate Scoring Rule
;; ========================================

(defrule calculate-heart-rate-score
    (patient
        (stay_id ?id)
        (hr_min ?min)
        (hr_max ?max)
    )
    (not (heart-rate-score (stay_id ?id)))
    =>
    ;; Calculate scores for minimum and maximum HR
    (bind ?min_points (hr-points ?min))
    (bind ?max_points (hr-points ?max))

    ;; Select the higher score
    (bind ?points (max ?min_points ?max_points))

    ;; Create heart rate score fact
    (assert
        (heart-rate-score
            (stay_id ?id)
            (points ?points)
        )
    )
)

;; ========================================
;; Print Heart Rate Score
;; ========================================

(defrule print-heart-rate-score
    (heart-rate-score
        (stay_id ?id)
        (points ?points)
    )
    =>
    (printout t
        "Patient ID: " ?id
        " | SAPS II Heart Rate Score: " ?points
        crlf
    )
)
