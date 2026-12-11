from pathlib import Path
import pandas as pd

# Project root directory
BASE_DIR = Path(__file__).resolve().parent.parent
csv_path = BASE_DIR/"saps2-data.csv"

# Output CLIPS patient facts
output_path = BASE_DIR /"clips"/"patients.clp"

# Create output directory if necessary
output_path.parent.mkdir(parents=True, exist_ok=True)
# Load dataset
df = pd.read_csv(csv_path)

print("Selected patients:", len(df))
print(df["hospital_expire_flag"].value_counts())


# Create Patient facts for CLIPS

# Preserve original sampled dataset
df_original = df.copy()

df_zero = df_original.copy()
df_mean = df_original.copy()
df_mean_labs = df_original.copy()
df_worst = df_original.copy()
df_worst_labs = df_original.copy()

#SAPS II input variables
slots = [
    "age", "hr_min", "hr_max", "sbp_min", "sbp_max",
    "temp_max", "pao2fio2_vent_min", "uo_24h",
    "bun_max", "wbc_min", "wbc_max",
    "k_min", "k_max", "na_min", "na_max",
    "hco3_min", "hco3_max", "bili_max",
    "gcs_min", "aids", "hem", "mets", "admtype"
]

#SAPS II columns with numerical measurements
numeric_cols = [
    "age", "hr_min", "hr_max",
    "sbp_min", "sbp_max", "temp_max",
    "pao2fio2_vent_min", "uo_24h",
    "bun_max", "wbc_min", "wbc_max",
    "k_min", "k_max", "na_min", "na_max",
    "hco3_min", "hco3_max",
    "bili_max", "gcs_min"
]

# Exclude PaO2/FiO2 from the second version
cols_without_pafi = [
    col for col in numeric_cols
    if col != "pao2fio2_vent_min"
]

#Function to label missing values as "unknown" for CLIPS facts
#Creates clips fact for each patient with their respective values
def fact(patient):
    values = []
    for col in slots:
        value = patient[col]
        #label missing with unknwon
        if pd.isna(value):
            value = "unknown"
        values.append(f"({col} {value})")
    return f"(patient (stay_id {int(patient['stay_id'])}) {' '.join(values)})"

#Calculate each column's mean from observed values
means = df_original[numeric_cols].mean()

# Mean imputation: all variables
df_mean[numeric_cols] = df_mean[numeric_cols].fillna(means)

# Mean imputation: exclude PaO2/FiO2
df_mean_labs[cols_without_pafi] = (
    df_mean_labs[cols_without_pafi].fillna(means)
)

#Assign worst case values for missing values
# Worst-case values based on SAPS II scoring thresholds
worst_values = {
    # >=80, 18 points
    "age": 85,
    # <40, 11 points
    "hr_min": 35,
    # >=160, 7 points
    "hr_max": 165,
    # <70, 13 points
    "sbp_min": 65,
    # >=200, 2 points
    "sbp_max": 205,
    # >=39, 3 points
    "temp_max": 44,
    # <100, 11 points
    "pao2fio2_vent_min": 95,
    # <500, 11 points
    "uo_24h": 495,
    # >=84, 10 points
    "bun_max": 89,
    # <1, 12 points
    "wbc_min": 0.5,
    # >=20, 3 points
    "wbc_max": 25,
    # <3, 3 points
    "k_min": 2.5,
    # >=5, 3 points
    "k_max": 10,
    # <125, 5 points
    "na_min": 120,
    # >=145, 1 point
    "na_max": 150,
    # <15, 6 points
    "hco3_min": 10,
    # >=20, 0 points
    "hco3_max": 25,
    # >=6, 9 points
    "bili_max": 11,
    # <6, 26 points
    "gcs_min": 3
}

# Worst-case imputation: all variables
df_worst[numeric_cols] = df_worst[numeric_cols].fillna(worst_values)
# Worst-case imputation: exclude PaO2/FiO2
df_worst_labs[cols_without_pafi] = df_worst_labs[cols_without_pafi].fillna(worst_values)

def write_clips(data, filename):
    with open(BASE_DIR/filename, "w") as file:
        #deffacts block in CLIPS
        file.write("(deffacts cohort\n")
        #Write each patient's information
        for index, patient in data.iterrows():
            file.write(fact(patient) + "\n")
        #close the deffacts block
        file.write(")\n")

#clips file for patients with missing values labeled as "unknown"
write_clips(df_zero, "patients_zero.clp")
#clips file for patients with missing values imputed with mean values
write_clips(df_mean, "patients_mean.clp")
#clips file for patients with missing values imputed with mean values, excluding PaO2/FiO2
write_clips(df_mean_labs, "patients_mean_labs.clp")
#clips file for patients with missing values imputed with worst case values
write_clips(df_worst, "patients_worst.clp")
#clips file for patients with missing values imputed with worst case values, excluding PaO2/FiO2
write_clips(df_worst_labs, "patients_worst_labs.clp")