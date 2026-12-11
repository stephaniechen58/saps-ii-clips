# Evaluating Missing-Data Handling Strategies in a Rule-Based Implementation of the SAPS II ICU Mortality Score
This project implements the Simplified Acute Physiology Score II (SAPS II) as a rule-based expert system using CLIPS to predict in-hospital mortality among intensive care unit (ICU) patients. Using clinical data from MIMIC-IV v3.1, the project evaluates how different missing-data handling strategies affect the discriminative performance of SAPS II.

The Simplified Acute Physiology Score II (SAPS II) is a clinical severity scoring system used to predict in-hospital mortality among intensive care unit (ICU) patients. However, missing physiological measurements are common in clinical data, and how these values are handled may affect the discriminatory performance of SAPS II. In this project, we implemented SAPS II as a rule-based expert system in CLIPS and evaluated five missing-data handling strategies for predicting in-hospital mortality using the first ICU stay from 500 patients in MIMIC-IV. 

### Data Availability

This project uses the MIMIC-IV v3.1 database, available through PhysioNet. Patient-level data, generated CLIPS patient facts, and patient-level prediction CSV files are not included in this repository.

### Reproducing the Analysis
Requirements: Python 3, pandas, NumPy, scikit-learn, Matplotlib, and CLIPS, along with authorized access to MIMIC-IV v3.1.

1. Run the SQL scripts in `sql/` to create the study cohort and extract the required clinical variables.

2. Save the extracted dataset as `data/saps2-data.csv`.

3. Run python/make_patient_facts.py to generate the five patient fact files in `clips/`.

4. Open the CLIPS IDE and set the working directory to `clips/`.

5. Load and execute the master file:

   ```clips
   (batch "sapsii_master.clp")
   ```

6. The expert system calculates SAPS II scores and mortality probabilities for all five missing-data strategies and  exports prediction CSV files to `data/`.

7. Run `python/evaluate_sapsii_2.ipynb` to reproduce the performance evaluation and visualizations.

The scripts use paths relative to the repository structure. The Jupyter notebook assumes its working directory is `python/`.

### Research Paper

The full research paper describing the methodology, implementation, results, and conclusions is available in the `paper/` directory.
