# novel-antidiabetics-VTE

Comparative risk of venous thromboembolism with GLP-1 receptor agonists, SGLT-2 inhibitors, and DPP-4 inhibitors in patients with type 2 diabetes: active comparator new-user cohort study

## About

This repository contains selected SAS code for a study comparing the risk of venous thromboembolism with GLP-1 receptor agonists, SGLT-2 inhibitors, and DPP-4 inhibitors in patients with type 2 diabetes.

## Repository contents

- `01_initial_cohort_creation.sas`: SAS code for the initial steps of cohort creation using CPRD GOLD and Aurum data.
- `02_weighted_risk_estimation_macro.sas`: SAS macro for estimating weighted cumulative risks using the Kaplan-Meier method, calculating risk ratios and risk differences, and estimating their 95% confidence intervals using bootstrap resampling.

The code lists used to identify study drug prescriptions and VTE events, including ICD-10 codes, are provided in the supplementary materials accompanying the manuscript.

## Data availability

The SAS code is provided to facilitate methodological transparency and reproducibility.

No other data are available. This study is based on data from the CPRD obtained under licence from the UK Medicines and Healthcare products Regulatory Agency. The data are provided by patients and collected by the UK National Health Service as part of their care and support. The interpretation and conclusions contained in this study are those of the authors alone. Because electronic health records are classified as “sensitive data” by the UK Data Protection Act, information governance restrictions (to protect patient confidentiality) prevent data sharing via public deposition. Data are available with approval through the individual constituent entities controlling access to the data. Specifically, the primary care data can be requested via application to the CPRD (https://www.cprd.com).
