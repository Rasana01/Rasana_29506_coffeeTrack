# Normalization

Source: `data/raw/merged_data_cleaned.csv` (1,339 records). Values are shown as stored. Owner and producer are anonymised codes. Cleaning is left for Phase IV.

## 1. Entities

| Entity | Why | Rows |
|---|---|---|
| SPECIES | repeated value | 2 |
| COUNTRY | repeated value | 36 |
| REGION | belongs to a country (6 names exist in 2 countries, so key = country + region) | 362 |
| FARM, OWNER, PRODUCER, MILL, COMPANY | repeated names | 571, 315, 693, 460, 281 |
| VARIETY, PROCESSING_METHOD | repeated values | 29, 5 |
| CERTIFICATION_BODY | body with address and contact | 32 |
| LOT | one coffee lot | 1339 |
| CUPPING_ASSESSMENT | one grading of a lot | 1339 |
| SCORE_ATTRIBUTE | list of the 10 attributes | 10 |
| ASSESSMENT_SCORE | junction: assessment x attribute | 13,390 |
| GRADE, CUPPER, QUALITY_ALERT | extension from Phase I, no raw data | - |

In this file each lot is graded once, but the design allows many assessments per lot because the Phase I process loops back to re-score.

## 2. UNF

One record holds the lot, the certification and ten score columns (a repeating group).

| id | Country | Farm | Aroma | Flavor | Aftertaste | Acidity | Body | Balance | Uniformity | Clean.Cup | Sweetness | Cupper.Points | Total.Cup.Points |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Ethiopia | metad plc | 8.67 | 8.83 | 8.67 | 8.75 | 8.5 | 8.42 | 10 | 10 | 10 | 8.75 | 90.58 |
| 2 | Ethiopia | metad plc | 8.75 | 8.67 | 8.5 | 8.58 | 8.42 | 8.42 | 10 | 10 | 10 | 8.58 | 89.92 |
| 3 | Guatemala | san marcos barrancas "san cristobal cuch | 8.42 | 8.5 | 8.42 | 8.42 | 8.33 | 8.42 | 10 | 10 | 10 | 9.25 | 89.75 |
| 4 | Ethiopia | yidnekachew dabessa coffee plantation | 8.17 | 8.58 | 8.42 | 8.42 | 8.5 | 8.25 | 10 | 10 | 10 | 8.67 | 89 |

## 3. 1NF

**Repeating group removed.** The ten score columns become ten rows; key is (id, attribute).

| id | attribute | score | country | farm | grading_date |
|---|---|---|---|---|---|
| 1 | Aroma | 8.67 | Ethiopia | metad plc | April 4th, 2015 |
| 1 | Flavor | 8.83 | Ethiopia | metad plc | April 4th, 2015 |
| 1 | Aftertaste | 8.67 | Ethiopia | metad plc | April 4th, 2015 |
| 2 | Aroma | 8.75 | Ethiopia | metad plc | April 4th, 2015 |
| 2 | Flavor | 8.67 | Ethiopia | metad plc | April 4th, 2015 |

**Ranges split into single values.** A cell with a range holds two values.

| row_id | Harvest.Year | Altitude |
|---|---|---|
| 17 | May-August | 1200-1800m |
| 51 | 2009/2010 | 1500-2000 m |
| 106 | 2009/2010 | 3500-5200 feet |

becomes

| row_id | harvest_year | altitude_low_m | altitude_high_m |
|---|---|---|---|
| 17 | (blank) | 1200 | 1800 |
| 51 | 2009 | 1500 | 2000 |
| 106 | 2009 | 1066.8 | 1584.96 |

## 4. 2NF

**Partial dependency removed.** Country, farm, grading date and total depend only on `id`, not on `attribute`, so they leave the score table. Only `score` stays with (id, attribute).

| id | Species | Country | Region | Farm | Variety | Graded | Cert body | Total |
|---|---|---|---|---|---|---|---|---|
| 1 | Arabica | Ethiopia | guji-hambela | metad plc | (blank) | April 4th, 2015 | METAD Agricultural Development plc | 90.58 |
| 2 | Arabica | Ethiopia | guji-hambela | metad plc | Other | April 4th, 2015 | METAD Agricultural Development plc | 89.92 |
| 3 | Arabica | Guatemala | (blank) | san marcos barrancas "san cristobal cuch | Bourbon | May 31st, 2010 | Specialty Coffee Association | 89.75 |
| 4 | Arabica | Ethiopia | oromia | yidnekachew dabessa coffee plantation | (blank) | March 26th, 2015 | METAD Agricultural Development plc | 89 |

| id | attribute | score |
|---|---|---|
| 1 | Aroma | 8.67 |
| 1 | Flavor | 8.83 |
| 1 | Aftertaste | 8.67 |
| 2 | Aroma | 8.75 |
| 2 | Flavor | 8.67 |

## 5. 3NF

| Split | Dependency removed |
|---|---|
| COUNTRY from REGION | Transitive: lot depends on region, and region depends on country. |
| CERTIFICATION_BODY | Transitive: address and contact depend on the body, not on the assessment. |
| FARM, OWNER, PRODUCER, MILL, COMPANY | Repeated values: each name is stored once. These names do not determine other columns here, because one farm or mill name appears with different regions. |
| SPECIES, VARIETY, PROCESSING_METHOD | Repeated values: stored once and referenced by key. |
| GRADE (extension) | Transitive: grade depends on total points, which depends on the assessment. |
| LOT and CUPPING_ASSESSMENT | Lot facts (origin, variety, bags) are kept apart from grading facts (date, scores), since a lot can be graded again. |

`total_cup_points` is the sum of the ten scores. It stays because the source has it; Phase IV checks it against the scores. Lots with a blank region (59) will use an "Unspecified" region of their country, and the 1 lot with no country an "Unspecified" country.

**LOT** (records 1 to 4)

| lot_id | species_id | region_id | farm_id | owner_id | producer_id | mill_id | company_id | variety_id | process_id | lot_number | ico_number | harvest_year | number_of_bags | bag_weight | altitude_low_m | altitude_high_m |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | 71 | 381 | 1 | 2 | 293 | 176 | (blank) | 5 | (blank) | 2014/2015 | 2014 | 300 | 60 kg | 1950 | 2200 |
| 2 | 1 | 71 | 381 | 1 | 2 | 293 | 176 | 16 | 5 | (blank) | 2014/2015 | 2014 | 300 | 60 kg | 1950 | 2200 |
| 3 | 1 | (blank) | 449 | 2 | (blank) | (blank) | (blank) | 3 | (blank) | (blank) | (blank) | (blank) | 5 | 1 | 1600 | 1800 |
| 4 | 1 | 75 | 538 | 3 | 3 | 425 | 274 | (blank) | 1 | (blank) | (blank) | 2014 | 320 | 60 kg | 1800 | 2200 |

**CUPPING_ASSESSMENT**

| assessment_id | lot_id | cert_body_id | grading_date | expiration_date | total_cup_points | moisture_pct | category_one_defects | category_two_defects | quakers | color |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | 18 | April 4th, 2015 | April 3rd, 2016 | 90.58 | 0.12 | 0 | 0 | 0 | Green |
| 2 | 2 | 18 | April 4th, 2015 | April 3rd, 2016 | 89.92 | 0.12 | 0 | 1 | 0 | Green |
| 3 | 3 | 22 | May 31st, 2010 | May 31st, 2011 | 89.75 | 0 | 0 | 0 | 0 | (blank) |
| 4 | 4 | 18 | March 26th, 2015 | March 25th, 2016 | 89 | 0.11 | 0 | 2 | 0 | Green |

**ASSESSMENT_SCORE** (5 of the 10 rows of assessment 1)

| assessment_id | attribute_id | score_value |
|---|---|---|
| 1 | 1 | 8.67 |
| 1 | 2 | 8.83 |
| 1 | 3 | 8.67 |
| 1 | 4 | 8.75 |
| 1 | 5 | 8.5 |

**CERTIFICATION_BODY**

| cert_body_id | body_name | certification_address | certification_contact |
|---|---|---|---|
| 18 | METAD Agricultural Development plc | 309fcf77… | 19fef5a7… |
| 22 | Specialty Coffee Association | 36d0d00a… | 0878a7d4… |

**REGION**

| region_id | country_id | region_name |
|---|---|---|
| 71 | 9 | guji-hambela |
| 75 | 9 | oromia |

**Lookup values used by records 1 to 4**

| table | id | value |
|---|---|---|
| SPECIES | 1 | Arabica |
| COUNTRY | 9 | Ethiopia |
| FARM | 381 | metad plc |
| FARM | 449 | san marcos barrancas "san cristobal cuch |
| FARM | 538 | yidnekachew dabessa coffee plantation |
| OWNER | 1 | OWN-0001 |
| OWNER | 2 | OWN-0002 |
| OWNER | 3 | OWN-0004 |
| PRODUCER | 2 | PRD-0001 |
| PRODUCER | 3 | PRD-0002 |
| MILL | 293 | metad plc |
| MILL | 425 | wolensu |
| COMPANY | 176 | metad agricultural developmet plc |
| COMPANY | 274 | yidnekachew debessa coffee plantation |
| VARIETY | 3 | Bourbon |
| VARIETY | 16 | Other |
| PROCESSING_METHOD | 1 | Natural / Dry |
| PROCESSING_METHOD | 5 | Washed / Wet |

## 6. Field mapping

| Raw field | Goes to | Conversion / cleaning |
|---|---|---|
| `(row number)` | LOT.lot_id, CUPPING_ASSESSMENT.assessment_id | Text to number |
| `Species` | SPECIES.species_name via LOT.species_id | 2 values |
| `Owner` | OWNER.owner_code via LOT.owner_id | Anonymised; 7 blank to NULL |
| `Country.of.Origin` | COUNTRY.country_name (through REGION) | 1 blank; 1 damaged value (Cote d?Ivoire); 3 labels for the United States |
| `Farm.Name` | FARM.farm_name via LOT.farm_id | 359 blank to NULL; trim, lower case |
| `Lot.Number` | LOT.lot_number | 1,063 blank to NULL; keep as text |
| `Mill` | MILL.mill_name via LOT.mill_id | 315 blank to NULL |
| `ICO.Number` | LOT.ico_number | 151 blank, 2 "None", 9 "-" to NULL; keep as text |
| `Company` | COMPANY.company_name via LOT.company_id | 209 blank to NULL |
| `Altitude` | dropped | Free text (438 of 1,113 not a plain number); the numeric columns replace it |
| `Region` | REGION.region_name via LOT.region_id | 59 blank to an "Unspecified" region of the country; key is country + region |
| `Producer` | PRODUCER.producer_code via LOT.producer_id | Anonymised; 231 blank and 3 "-" to NULL; 24 producers had spelling variants |
| `Number.of.Bags` | LOT.number_of_bags | 1 row is 0 |
| `Bag.Weight` | LOT.bag_weight_kg | Text to number in kg; 116 in lbs; 27 with no unit |
| `In.Country.Partner` | dropped | Duplicate of Certification.Body |
| `Harvest.Year` | LOT.harvest_year | Text to number; 164 not a 4-digit year (take first year); 2 junk to NULL; 47 blank |
| `Grading.Date` | CUPPING_ASSESSMENT.grading_date | Text such as "April 4th, 2015" to DATE; remove suffix and stray line break |
| `Owner.1` | dropped | Same as Owner (6 rows differ beyond letter case) |
| `Variety` | VARIETY.variety_name via LOT.variety_id | 226 blank to NULL |
| `Processing.Method` | PROCESSING_METHOD.method_name via LOT.process_id | 170 blank to NULL |
| `The 10 score columns` | ASSESSMENT_SCORE.score_value (attribute in SCORE_ATTRIBUTE) | Turn 10 columns into 10 rows; 2 records have a 0 |
| `Total.Cup.Points` | CUPPING_ASSESSMENT.total_cup_points | Check against sum of scores (46 rows off by more than 0.02); 1 row is 0 |
| `Moisture` | CUPPING_ASSESSMENT.moisture_pct | 264 zeros: decide if 0 means not measured |
| `Category.One.Defects` | CUPPING_ASSESSMENT.category_one_defects | Already numeric |
| `Quakers` | CUPPING_ASSESSMENT.quakers | Text to number; 1 "NA" to NULL |
| `Color` | CUPPING_ASSESSMENT.color | 218 blank and 52 "None" to NULL; Blue-Green vs Bluish-Green |
| `Category.Two.Defects` | CUPPING_ASSESSMENT.category_two_defects | Already numeric |
| `Expiration` | CUPPING_ASSESSMENT.expiration_date | Text to DATE, same format as Grading.Date |
| `Certification.Body` | CERTIFICATION_BODY.body_name via CUPPING_ASSESSMENT.cert_body_id | Trim; 1 truncated spelling |
| `Certification.Address` | CERTIFICATION_BODY.certification_address | 5 bodies have more than one address |
| `Certification.Contact` | CERTIFICATION_BODY.certification_contact | 3 bodies have more than one contact |
| `unit_of_measurement` | dropped | Helper column (m or ft); altitude is already in metres |
| `altitude_low_meters / altitude_high_meters` | LOT.altitude_low_m / altitude_high_m | Text to number; 230 "NA" to NULL |
| `altitude_mean_meters` | dropped | Average of low and high; 4 rows above 5,000 m (max 190,164), so fix low and high |

All 44 raw fields are covered; 5 are dropped (`Altitude`, `In.Country.Partner`, `Owner.1`, `unit_of_measurement`, `altitude_mean_meters`).

## 7. Class demo: record 1

Open the raw file at row `"1"`:

| Raw field | Value in record 1 | Where it goes |
|---|---|---|
| id | 1 | LOT.lot_id, CUPPING_ASSESSMENT.assessment_id |
| Species | Arabica | SPECIES (id 1) via LOT.species_id |
| Country.of.Origin / Region | Ethiopia / guji-hambela | COUNTRY + REGION (region_id 71) via LOT.region_id |
| Farm.Name | metad plc | FARM (id 381) |
| Owner | OWN-0001 | OWNER (id 1) |
| Producer | PRD-0001 | PRODUCER (id 2) |
| Mill / Company | metad plc / metad agricultural developmet plc | MILL (id 293) / COMPANY (id 176) |
| Variety | (blank) | blank, so LOT.variety_id is NULL |
| Processing.Method | Washed / Wet | PROCESSING_METHOD (id 5) |
| Harvest.Year, Number.of.Bags, Bag.Weight | 2014, 300, 60 kg | LOT.harvest_year, number_of_bags, bag_weight_kg |
| altitude_low / high_meters | 1950 / 2200 | LOT.altitude_low_m / altitude_high_m |
| 10 scores | 8.67, 8.83, 8.67, 8.75, 8.5, 8.42, 10, 10, 10, 8.75 | 10 rows in ASSESSMENT_SCORE (assessment 1) via SCORE_ATTRIBUTE |
| Total.Cup.Points | 90.58 | CUPPING_ASSESSMENT.total_cup_points (grade comes from GRADE) |
| Grading.Date / Expiration | April 4th, 2015 / April 3rd, 2016 | CUPPING_ASSESSMENT.grading_date / expiration_date |
| Moisture, defects, Quakers, Color | 0.12, 0, 0, 0, Green | CUPPING_ASSESSMENT columns of the same names |
| Certification.Body / Address / Contact | METAD Agricultural Development plc / 309fcf77… / 19fef5a7… | CERTIFICATION_BODY (id 18) |
| Owner.1, In.Country.Partner, Altitude, unit_of_measurement, altitude_mean_meters | (blank) | dropped |

