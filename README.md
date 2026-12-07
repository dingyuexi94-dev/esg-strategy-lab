# ESG Strategy Lab

An interactive R Shiny application for exploring firm-level ESG scores and financial indicators. Bring a compatible CSV to examine trends, compare strategic positions, cluster firm profiles and explore a transparent what-if scenario.

## Dashboard

- **Executive Overview** ? filter observations by sector and year, inspect summary metrics and E/S/G trends, and browse the selected records.
- **ESG Strategic Matrix** ? compare firm-level average ESG scores and valuation ratios using manual or sample-median thresholds. Choose a linear axis or a logarithmic axis for positive ratios.
- **Firm Clustering** ? group standardized firm-level E/S/G and valuation profiles with K-means, visualized in two principal components.
- **Scenario Analysis** ? adjust ESG scores by a chosen number of points and compare the hypothetical mean with the baseline.

The app begins in an empty state and does not generate or bundle empirical data. All four views use the current filters.

## Technology

Built with **R**, **Shiny**, **ggplot2**, **Plotly**, **DT** and **htmltools**. See [DEPENDENCIES.md](DEPENDENCIES.md) for the dependency and environment details.

## Run locally

Open R in this folder and run:

```r
source("install_packages.R") # optional: install missing packages explicitly
shiny::runApp(".")
```

Upload an authorized CSV and select the matching ESG score scale. The required columns and validation rules are documented in [DATA_SPEC.md](DATA_SPEC.md). No personal paths or external research files are required. Shiny handles uploads using temporary files; use a trusted local environment for sensitive data.

## Method and limitations

The matrix and clustering use firm-level means across selected years. Median cutoffs use complete firm profiles in the current matrix view. Log mode excludes non-positive valuation ratios from that plot only. Clustering standardizes the E, S, G and valuation inputs and uses PCA solely for the visual projection. The scenario adjusts scores arithmetically and clips them to the chosen scale; it does not predict financial outcomes.

Results depend on the definitions, quality and coverage of the uploaded data. ESG scores differ in meaning across providers. The valuation ratio must have a documented definition and compatible units; the legacy CSV field name `tobin_q` does not validate it as Tobin's Q. These tools are descriptive and exploratory, not causal evidence, validated investment forecasts or investment advice. The application does not reproduce the original project's regression results.

No datasets, empirical charts, research paper or model output are included. Review data permissions, attribution and ownership before publishing this candidate. No software license is asserted pending that review.
