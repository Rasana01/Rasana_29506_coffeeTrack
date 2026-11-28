# Data Dictionary

No Oracle types yet (Phase IV). Required = must have a value. Unique = no repeats. EXTENSION tables come from the Phase I process, not from the raw data. See `erd.png`.

## COUNTRY
Country where the coffee was grown.

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| `country_id` | PK | Unique identifier of the country | Yes | Yes |
| `country_name` |  | Name of the country (includes an "Unspecified" row for lots with no country) | Yes | Yes |

## REGION
Growing region inside a country. A region name can exist in two countries, so uniqueness is country + region.

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| `region_id` | PK | Unique identifier of the region | Yes | Yes |
| `country_id` | FK -> COUNTRY | Country the region belongs to | Yes | No |
| `region_name` |  | Region name (includes "Unspecified" per country) | Yes | Unique with country_id |

## SPECIES
Coffee species (Arabica or Robusta).

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| `species_id` | PK | Unique identifier of the species | Yes | Yes |
| `species_name` |  | Species name | Yes | Yes |

## FARM
Farm name as recorded on the lot.

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| `farm_id` | PK | Unique identifier of the farm | Yes | Yes |
| `farm_name` |  | Farm name after Phase IV trimming | Yes | Yes |

## OWNER
Anonymised owner of the lot.

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| `owner_id` | PK | Unique identifier of the owner | Yes | Yes |
| `owner_code` |  | Pseudonym code (OWN-nnnn); real name never stored | Yes | Yes |

## PRODUCER
Anonymised producer of the lot.

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| `producer_id` | PK | Unique identifier of the producer | Yes | Yes |
| `producer_code` |  | Pseudonym code (PRD-nnnn) | Yes | Yes |

## MILL
Mill that processed the lot.

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| `mill_id` | PK | Unique identifier of the mill | Yes | Yes |
| `mill_name` |  | Mill name | Yes | Yes |

## COMPANY
Company that handles or exports the lot.

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| `company_id` | PK | Unique identifier of the company | Yes | Yes |
| `company_name` |  | Company name | Yes | Yes |

## VARIETY
Coffee variety (Caturra, Bourbon, Typica ...).

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| `variety_id` | PK | Unique identifier of the variety | Yes | Yes |
| `variety_name` |  | Variety name | Yes | Yes |

## PROCESSING_METHOD
How the cherries were processed (washed, natural ...).

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| `process_id` | PK | Unique identifier of the method | Yes | Yes |
| `method_name` |  | Method name | Yes | Yes |

## CERTIFICATION_BODY
Organisation that certified the grading, with its (hashed) address and contact.

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| `cert_body_id` | PK | Unique identifier of the certification body record | Yes | Yes |
| `body_name` |  | Name of the certification body | Yes | Unique with address and contact |
| `certification_address` |  | Hashed address reference from the source | No | No |
| `certification_contact` |  | Hashed contact reference from the source | No | No |

## LOT
One coffee lot ready for evaluation (the object your Cupper retrieves in Phase I).

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| `lot_id` | PK | Unique identifier of the lot | Yes | Yes |
| `region_id` | FK -> REGION | Region (and so country) where the lot was grown | Yes | No |
| `species_id` | FK -> SPECIES | Species of the lot | Yes | No |
| `farm_id` | FK -> FARM | Farm of the lot | No | No |
| `owner_id` | FK -> OWNER | Owner of the lot | No | No |
| `producer_id` | FK -> PRODUCER | Producer of the lot | No | No |
| `mill_id` | FK -> MILL | Mill that processed the lot | No | No |
| `company_id` | FK -> COMPANY | Company handling the lot | No | No |
| `variety_id` | FK -> VARIETY | Coffee variety | No | No |
| `process_id` | FK -> PROCESSING_METHOD | Processing method | No | No |
| `lot_number` |  | Lot number given by the owner | No | No |
| `ico_number` |  | International Coffee Organization number | No | No |
| `harvest_year` |  | Year of harvest (first year if a range) | No | No |
| `number_of_bags` |  | Number of bags in the lot | Yes | No |
| `bag_weight_kg` |  | Weight of one bag in kilograms | Yes | No |
| `altitude_low_m` |  | Lowest growing altitude in metres | No | No |
| `altitude_high_m` |  | Highest growing altitude in metres | No | No |

## CUPPING_ASSESSMENT
One cupping and grading record of a lot (your Phase I "Cupping Assessment Scores" and "Grading Result").

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| `assessment_id` | PK | Unique identifier of the assessment | Yes | Yes |
| `lot_id` | FK -> LOT | Lot that was assessed | Yes | No |
| `cert_body_id` | FK -> CERTIFICATION_BODY | Body that certified the grading | Yes | No |
| `grade_id` | FK -> GRADE (extension) | Grade assigned from the total score; empty until graded | No | No |
| `cupper_id` | FK -> CUPPER (extension) | Cupper who scored the lot; not in the raw data | No | No |
| `grading_date` |  | Date the lot was graded | Yes | No |
| `expiration_date` |  | Date the certification expires | Yes | No |
| `total_cup_points` |  | Total score (sum of the ten attribute scores, out of 100) | Yes | No |
| `moisture_pct` |  | Moisture of the green beans in percent (0 in the source means not measured) | No | No |
| `category_one_defects` |  | Count of category one (primary) defects | Yes | No |
| `category_two_defects` |  | Count of category two (secondary) defects | Yes | No |
| `quakers` |  | Count of underdeveloped (quaker) beans | No | No |
| `color` |  | Colour of the green beans (e.g. Green, Bluish-Green) | No | No |

## SCORE_ATTRIBUTE
The ten sensory attributes scored in cupping.

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| `attribute_id` | PK | Unique identifier of the attribute | Yes | Yes |
| `attribute_name` |  | Aroma, Flavor, Aftertaste, Acidity, Body, Balance, Uniformity, Clean.Cup, Sweetness, Cupper.Points | Yes | Yes |

## ASSESSMENT_SCORE
Junction table: the score an assessment gave to one attribute (13,390 rows = 1,339 x 10).

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| `assessment_id` | PK, FK -> CUPPING_ASSESSMENT | Assessment being scored | Yes | Unique with attribute_id |
| `attribute_id` | PK, FK -> SCORE_ATTRIBUTE | Attribute being scored | Yes | Unique with assessment_id |
| `score_value` |  | Score given (0 to 10) | Yes | No |

## GRADE
EXTENSION (Phase I, not in raw data): grade bands used to decide if a lot meets the quality threshold.

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| `grade_id` | PK | Unique identifier of the grade | Yes | Yes |
| `grade_name` |  | Grade label | Yes | Yes |
| `min_total_points` |  | Lowest total score for this grade; set to your Phase I threshold | Yes | Yes |

## CUPPER
EXTENSION (Phase I actor, not in raw data): person who performs the cupping. Anonymised.

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| `cupper_id` | PK | Unique identifier of the cupper | Yes | Yes |
| `cupper_code` |  | Pseudonym code of the cupper | Yes | Yes |

## QUALITY_ALERT
EXTENSION (Phase I): alert raised for a lot below the threshold, reviewed by the Quality Manager.

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| `alert_id` | PK | Unique identifier of the alert | Yes | Yes |
| `assessment_id` | FK -> CUPPING_ASSESSMENT | Assessment that triggered the alert | Yes | No |
| `alert_date` |  | Date the alert was raised | Yes | No |
| `status` |  | Open, Reviewed or Closed | Yes | No |
| `review_note` |  | Quality Manager's follow-up decision | No | No |

## Relationships (crow's-foot cardinality and optionality)

| Parent | Child | Foreign key | Cardinality | Optionality / meaning |
|---|---|---|---|---|
| COUNTRY | REGION | `region.country_id` | 1 to many | Country has 1 or more regions; a region belongs to exactly 1 country (mandatory) |
| REGION | LOT | `lot.region_id` | 1 to many | A region has 0 or more lots; a lot has exactly 1 region (mandatory) |
| SPECIES | LOT | `lot.species_id` | 1 to many | A lot has exactly 1 species; a species has 0 or more lots |
| FARM | LOT | `lot.farm_id` | 0..1 to many | A lot has 0 or 1 farm (optional); a farm has 0 or more lots |
| OWNER | LOT | `lot.owner_id` | 0..1 to many | Optional owner |
| PRODUCER | LOT | `lot.producer_id` | 0..1 to many | Optional producer |
| MILL | LOT | `lot.mill_id` | 0..1 to many | Optional mill |
| COMPANY | LOT | `lot.company_id` | 0..1 to many | Optional company |
| VARIETY | LOT | `lot.variety_id` | 0..1 to many | Optional variety |
| PROCESSING_METHOD | LOT | `lot.process_id` | 0..1 to many | Optional processing method |
| LOT | CUPPING_ASSESSMENT | `assessment.lot_id` | 1 to many | A lot has 0 or more assessments (1 in this file); an assessment is of exactly 1 lot |
| CERTIFICATION_BODY | CUPPING_ASSESSMENT | `assessment.cert_body_id` | 1 to many | An assessment is certified by exactly 1 body; a body certifies 0 or more assessments |
| GRADE | CUPPING_ASSESSMENT | `assessment.grade_id` | 0..1 to many | Extension: an assessment has 0 or 1 grade (empty until graded) |
| CUPPER | CUPPING_ASSESSMENT | `assessment.cupper_id` | 0..1 to many | Extension: optional cupper |
| CUPPING_ASSESSMENT | ASSESSMENT_SCORE | `score.assessment_id` | 1 to many (1..*) | An assessment has 1 or more scores (10); a score belongs to exactly 1 assessment |
| SCORE_ATTRIBUTE | ASSESSMENT_SCORE | `score.attribute_id` | 1 to many | An attribute is scored 0 or more times; a score is for exactly 1 attribute |
| CUPPING_ASSESSMENT | QUALITY_ALERT | `alert.assessment_id` | 1 to many | Extension: an assessment raises 0 or more alerts; an alert belongs to exactly 1 assessment |
