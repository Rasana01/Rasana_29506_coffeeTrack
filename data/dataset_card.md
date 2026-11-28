# Dataset Card: Coffee Quality Database (CQI)

## 1. Overview

| Item | Description |
|---|---|
| Name | Coffee Quality Database from CQI |
| Creator | Diego Volpatto, from data collected by the Coffee Quality Institute (CQI) |
| Source | https://www.kaggle.com/datasets/volpatto/coffee-quality-database-from-cqi |
| Licence | Database Contents License (DbCL) v1.0, https://opendatacommons.org/licenses/dbcl/1-0/ |
| Original collection | January 2018 |
| Date downloaded | 28 November 2026 |
| Format | CSV, UTF-8, text fields quoted |
| Main file | `merged_data_cleaned.csv`: 1,339 records, 44 columns, about 599 KB |
| One record is | One graded coffee sample (lot): origin, producer, processing, the ten cupping scores and their total, bean quality, and who certified the grade and when |

Other files kept in `data/raw/`: `arabica_data_cleaned.csv` (1,311 records) and `robusta_data_cleaned.csv` (28 records).

The merged file has 1,311 Arabica and 28 Robusta records from 36 countries, graded between 9 April 2010 and 19 January 2018. Total scores run from 59.83 to 90.58. It is the base for the Coffee Lot Quality and Grading Tracker (Phase I).

## 2. Privacy

`Owner`, `Owner.1` and `Producer` contain real personal names (115 owner rows and 160 producer rows have non-ASCII names). In the raw files these three columns are replaced by codes (`OWN-0001`, `PRD-0001`). Same name, same code. No other cell was changed. The name-to-code key is not stored. `Farm.Name`, `Mill` and `Company` are business names and were kept. `Certification.Address` and `Certification.Contact` were already hashed in the source.

## 3. Data quality (counts only, nothing fixed)

**Duplicates:** 0 identical rows; 4 near-duplicates (same owner, farm, lot number, mill, date and total). `Owner.1` repeats `Owner` and `In.Country.Partner` repeats `Certification.Body`.

**Missing values** (blank, "NA" or "None"): 19 columns, 4,044 cells.

| Column | Missing | Column | Missing |
|---|---|---|---|
| Lot.Number | 1,063 | Variety | 226 |
| Farm.Name | 359 | Company | 209 |
| Mill | 318 | Processing.Method | 170 |
| Color | 270 | ICO.Number | 159 |
| Producer | 232 | Region | 59 |
| altitude_low / high / mean_meters | 230 each | Harvest.Year | 47 |
| Altitude | 226 | Owner, Owner.1 | 7 each |
| Quakers | 1 | Country.of.Origin | 1 |

**Placeholders stored as text:** "NA" in the three altitude columns (230 each) and Quakers (1); "None" in Color (52) and ICO.Number (2); "-" in Producer (3), Farm.Name (2) and ICO.Number (9). Moisture is 0 in 264 records.

**Numbers and dates stored as text**
- `Grading.Date` and `Expiration`: all 1,339 are text like "April 4th, 2015".
- `Bag.Weight`: 56 different spellings; 1,198 in kg, 116 in lbs, 27 with no unit.
- `Altitude`: 438 of 1,113 values are not a plain number or range; 182 records are in feet.
- `Harvest.Year`: 164 of 1,292 values are not a 4-digit year (37 formats, 2 junk values "TEST" and "mmm").
- `Quakers` and the altitude columns are text only because of the "NA" values.

**Inconsistent labels**
- 24 producers appear under more than one spelling.
- The United States has 3 labels (87 records); 1 country name is damaged ("Cote d?Ivoire").
- Color: Green 870, Bluish-Green 114, Blue-Green 85.
- 6 region names exist in more than one country; 5 of 26 certification bodies have more than one address.
- 27 text cells have leading or trailing spaces.

**Range problems**
- Total points differ from the sum of the ten scores by more than 0.02 in 46 records (more than 0.05 in 2). One record has a total of 0 and two have a score of 0.
- `altitude_mean_meters` is above 5,000 m in 4 records (maximum 190,164).
- `Number.of.Bags` is 0 in 1 record.

**Robusta (28 records):** many empty fields (Lot.Number 22, Variety 25, Processing.Method 18). The separate Robusta file names five score columns differently from the Arabica file (Fragrance/Aroma, Salt/Acid, Bitter/Sweet, Mouthfeel, Uniform.Cup), so check how the merged file lines them up.

Counts can be repeated with `scripts/profile_quality.py`. The merged file here was built by stacking the Arabica and Robusta files, so a few counts differ by a handful of cells from the Kaggle copy (for example Mill 315 vs 318).

## 4. Columns

| Group | Fields |
|---|---|
| Lot | Species, Lot.Number, ICO.Number, Number.of.Bags, Bag.Weight, Harvest.Year, Variety, Processing.Method |
| Origin | Country.of.Origin, Region, Farm.Name, Altitude, altitude_low / high / mean_meters, unit_of_measurement |
| Parties | Owner, Owner.1, Producer, Mill, Company |
| Scores | Aroma, Flavor, Aftertaste, Acidity, Body, Balance, Uniformity, Clean.Cup, Sweetness, Cupper.Points (0 to 10 each), Total.Cup.Points (out of 100) |
| Bean quality | Moisture, Category.One.Defects, Category.Two.Defects, Quakers, Color |
| Certification | In.Country.Partner, Certification.Body, Certification.Address, Certification.Contact, Grading.Date, Expiration |
| Key | the unnamed first column is a row number |

## 5. Use in the project

The data gives the entities for the 3NF design (lot, origin, parties, assessment, scores, certification). It has no cupper, grade, draft status or Quality Manager alert; these come from Phase I and are added as extension tables. The file stops at January 2018 and holds final scores, not individual cupper scores.
