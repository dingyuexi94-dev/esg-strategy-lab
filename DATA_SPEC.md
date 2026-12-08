# CSV data specification

Provide a UTF-8 CSV with a header and one row per firm and year. Field names are case-sensitive; duplicate headers and duplicate `firm_id` / `year` pairs are rejected. Extra fields are ignored.

| Field | Type | Meaning |
|---|---|---|
| `firm_id` | text | Non-empty firm identifier. |
| `year` | integer | Calendar year from 1900 through 2100. |
| `sector` | text | Non-empty sector label. |
| `esg_score` | number | Overall ESG score. |
| `e_score` | number | Environmental score. |
| `s_score` | number | Social score. |
| `g_score` | number | Governance score. |
| `tobin_q` | number | **Valuation Ratio**; retained as a legacy field name for compatibility. |
| `roa` | number | Return on assets; use a consistent unit, e.g. 0.05 for 5%. |
| `leverage` | number | Leverage ratio; use a consistent definition and unit. |

All four ESG score columns must use the same sidebar-selected 0–10 or 0–100 scale. The app validates the range; it does not rescale values. Numeric fields other than `year` may be empty or `NA`; missing values are excluded from relevant summaries. Non-numeric and infinite values are rejected. Firm-level calculations use means over available selected years, so different fields may use different numbers of observations.

## Valuation ratio: legacy field and measurement

The column name `tobin_q` is preserved to support existing CSVs. The original research cleaning script described its historical `Tobin_Q` field as market capitalization divided by book value; it is a valuation proxy, not automatically standard Tobin's Q. The original data's underlying book-value definition, input units and some saved values require further verification. This app does not calculate or validate the ratio: the user must provide a consistently defined measure and check that numerator and denominator represent compatible quantities in consistent units. A ratio is dimensionless only when those conditions hold.

Manual thresholds apply to firm-level means. Median thresholds are calculated from complete firm means in the current matrix view. Logarithmic mode uses positive ratios only and reports how many non-positive firm means it excludes from that view. The input is never altered.

Clustering requires complete firm averages for all four selected features, variation in each and more complete firms than clusters. Supply only data you are permitted to use.
