
;; ========================================
;; Export SAPS II Results to CSV
;; ========================================

(deffunction export-results (?filename)

    ;; Open CSV file
    (if (not (open ?filename results "w")) then
        (printout t "Error: Could not open CSV file." crlf)
        (return)
    )

    ;; Write column headers
    (printout results
        "stay_id,sapsii_score,predicted_mortality"
        crlf
    )

    ;; Loop through all mortality predictions
    (do-for-all-facts
        ((?p mortality-prediction))
        TRUE

        ;; Find matching total score
        (do-for-all-facts
            ((?s total-score))
            (eq ?s:stay_id ?p:stay_id)

            ;; Write result
            (printout results
                ?p:stay_id ","
                ?s:points ","
                ?p:probability
                crlf
            )
        )
    )

    ;; Close CSV file
    (close results)

    (printout t
        "Results exported to " ?filename
        crlf
    )
)
