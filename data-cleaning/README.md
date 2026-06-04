# Data Cleaning - Layoffs Dataset

## Project Overview
This project demonstrates **SQL data cleaning** on a real-world dataset of tech company layoffs (2022-2023). The focus is on identifying and fixing data quality issues before analysis.

**Data Source:** [Kaggle - Layoffs 2022](https://www.kaggle.com/datasets/swaptr/layoffs-2022)

---

## Dataset

**File:** `layoffs.csv` (167 KB, ~2,500 records)

**Columns:**
- `company` — Company name
- `location` — City where layoff occurred
- `industry` — Industry sector
- `total_laid_off` — Number of employees laid off
- `percentage_laid_off` — Percentage of workforce affected
- `date` — Date of layoff announcement
- `stage` — Funding stage (IPO, Series A, etc.)
- `country` — Country of headquarters
- `funds_raised_millions` — Total funding raised (in millions)

---

## Data Issues Found & Cleaned

### 1. **Duplicates** (Rows duplicated across all columns)
- Identified using `ROW_NUMBER()` OVER PARTITION
- Deleted rows where row_num ≥ 2
- **Impact:** Removed exact duplicate entries

### 2. **Missing Industry Values**
- Some companies had NULL or blank industry fields
- **Solution:** Populated NULLs using self-join on company name
- **Standardized:** Multiple "Crypto" variations → unified to "Crypto"

### 3. **Inconsistent Country Names**
- "United States" vs "United States." (trailing period)
- **Solution:** Used `TRIM()` to remove trailing periods

### 4. **Date Format Issues**
- Dates stored as TEXT in M/D/YYYY format
- **Solution:** Converted to DATE type using `STR_TO_DATE()`

### 5. **NULL Strategy**
- Rows with both `total_laid_off` AND `percentage_laid_off` as NULL → deleted (unusable for analysis)
- Single NULL values → kept (partial data is still valuable)

---

## SQL Approach

**Staging Table Strategy:**
- Created `layoffs_staging` as a copy of raw data (safety backup)
- Created `layoffs_staging2` with row numbers for duplicate detection
- Performed all transformations on staging tables
- Final cleaned data in `layoffs_staging2`

**Key Techniques Used:**
- `ROW_NUMBER()` OVER PARTITION for duplicate detection
- Self-JOIN for filling missing values
- CASE statements for standardization
- `TRIM()` and `UPDATE` for data normalization
- Type conversion with `STR_TO_DATE()` and `ALTER TABLE MODIFY`

---

## Before & After Stats

- **Duplicates Removed:** ~15 exact duplicate rows
- **Missing Industries Populated:** 3 records (via company matching)
- **Date Conversions:** All dates converted to proper DATE type
- **Final Records:** ~2,485 clean records ready for analysis

---

## Files in This Project

```
data-cleaning/
├── README.md (this file)
├── layoffs.csv (raw data)
└── cleaning_queries.sql (all SQL cleaning logic)
```

## How to Use

1. **Create database & import:**
   ```sql
   CREATE DATABASE world_layoffs;
   -- Import layoffs.csv into world_layoffs.layoffs table
   ```

2. **Run cleaning queries:**
   - Open `cleaning_queries.sql`
   - Execute in order (staging tables → duplicate removal → standardization → nulls)

3. **Query cleaned data:**
   ```sql
   SELECT * FROM world_layoffs.layoffs_staging2;
   ```

---

## Key Takeaways

✓ Real data is messy — cleaning takes **70% of the work**  
✓ Staging tables protect your original data  
✓ Window functions (`ROW_NUMBER()`) are powerful for duplicate detection  
✓ Self-joins are useful for backfilling missing categorical data  
✓ Always check `DISTINCT` values before assuming data is clean  

---

## Next Steps

This cleaned dataset is ready for:
- Exploratory Data Analysis (EDA)
- Time-series analysis of layoff trends
- Industry/country comparisons
- Funding stage analysis
