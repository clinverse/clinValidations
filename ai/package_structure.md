# Clinical Data Validation Package Structure

## Directory Layout

```
clinvalidate/
├── DESCRIPTION
├── NAMESPACE
├── LICENSE
├── README.md
├── NEWS.md
├── .Rbuildignore
├── R/
│   ├── classes.R              # S7 class definitions
│   ├── constructors.R         # Constructor functions
│   ├── methods.R              # S7 methods (validate, print, summary)
│   ├── rules-single.R         # Single dataset validation rules
│   ├── rules-cross.R          # Cross-dataset validation rules
│   ├── rules-custom.R         # Custom rule builders
│   ├── utils.R                # Helper functions
│   ├── export.R               # Export functions (HTML, Excel)
│   └── zzz.R                  # Package startup
├── tests/
│   ├── testthat.R
│   └── testthat/
│       ├── test-classes.R
│       ├── test-validation.R
│       ├── test-cross-validation.R
│       └── fixtures/
│           └── sample_data.rds
├── vignettes/
│   ├── getting-started.Rmd
│   ├── single-dataset-validation.Rmd
│   ├── cross-dataset-validation.Rmd
│   └── custom-rules.Rmd
├── inst/
│   ├── validation_rules/      # Pre-defined rule sets
│   │   ├── sdtm_rules.yaml
│   │   └── adam_rules.yaml
│   └── templates/
│       └── report_template.html
└── man/                        # Auto-generated documentation
```

## Key Files

### DESCRIPTION
```
Package: clinvalidate
Type: Package
Title: Clinical Data Validation Using S7 Classes
Version: 0.1.0
Authors@R: person("Your", "Name", email = "your.email@example.com",
                  role = c("aut", "cre"))
Description: A scalable and maintainable framework for validating clinical
    trial data. Supports single dataset validation and cross-dataset
    consistency checks using S7 object-oriented programming.
License: MIT + file LICENSE
Encoding: UTF-8
LazyData: true
RoxygenNote: 7.3.1
Depends: 
    R (>= 4.1.0)
Imports:
    S7 (>= 0.1.0),
    dplyr (>= 1.1.0),
    purrr (>= 1.0.0),
    rlang (>= 1.1.0),
    tibble (>= 3.2.0),
    yaml (>= 2.3.0)
Suggests:
    testthat (>= 3.0.0),
    knitr,
    rmarkdown,
    DT,
    htmltools,
    openxlsx
VignetteBuilder: knitr
```

### R/classes.R - Core S7 Classes
```r
# All S7 class definitions
# - ClinicalDataset
# - ValidationRule
# - ValidationResult
# - ValidationReport
# - CrossDatasetValidation
# - RuleSet (collection of rules)
```

### R/constructors.R - User-Friendly Constructors
```r
# Constructor functions with validation
# - new_clinical_dataset()
# - new_validation_rule()
# - create_rule_set()
# - load_rule_set() # Load from YAML
```

### R/methods.R - S7 Methods
```r
# S7 generic methods:
# - validate(object, ...)
# - print(object, ...)
# - summary(object, ...)
# - plot(object, ...) # For reports
# - filter_results(report, severity, passed)
```

### R/rules-single.R - Pre-Built Single Dataset Rules
```r
# Common validation rules:
# - check_required_columns()
# - check_missing_values()
# - check_duplicates()
# - check_date_consistency()
# - check_numeric_range()
# - check_categorical_values()
# - check_format_pattern() # regex validation
```

### R/rules-cross.R - Cross-Dataset Rules
```r
# Cross-dataset validation:
# - check_referential_integrity()
# - check_date_consistency_across()
# - check_cardinality()
# - check_data_completeness()
```

### R/rules-custom.R - Custom Rule Builders
```r
# Helper functions to create custom rules:
# - build_column_rule()
# - build_row_rule()
# - build_cross_rule()
# - combine_rules()
```

### R/utils.R - Utilities
```r
# Helper functions:
# - get_failed_rows()
# - format_validation_message()
# - calculate_validation_stats()
# - merge_reports()
```

### R/export.R - Export Functions
```r
# Export validation results:
# - export_to_html()
# - export_to_excel()
# - export_to_json()
# - create_interactive_report()
```

## Example YAML Rule Configuration

### inst/validation_rules/sdtm_rules.yaml
```yaml
dm_rules:
  - rule_id: DM_001
    rule_name: Required Variables
    description: Check required SDTM DM variables are present
    severity: error
    check_type: required_columns
    parameters:
      columns: [STUDYID, DOMAIN, USUBJID, SUBJID, RFSTDTC, RFENDTC, SITEID, AGE, SEX, RACE, ETHNIC]
  
  - rule_id: DM_002
    rule_name: Unique Subject IDs
    description: USUBJID must be unique
    severity: error
    check_type: unique_values
    parameters:
      columns: [USUBJID]
  
  - rule_id: DM_003
    rule_name: Age Range
    description: AGE must be between 0 and 120
    severity: warning
    check_type: numeric_range
    parameters:
      column: AGE
      min: 0
      max: 120

ae_rules:
  - rule_id: AE_001
    rule_name: Required Variables
    severity: error
    check_type: required_columns
    parameters:
      columns: [STUDYID, DOMAIN, USUBJID, AESEQ, AETERM, AESTDTC]

cross_rules:
  - rule_id: CROSS_001
    rule_name: AE Subjects in DM
    description: All subjects in AE must exist in DM
    severity: error
    check_type: referential_integrity
    parameters:
      parent_dataset: DM
      child_dataset: AE
      key_column: USUBJID
```

## Design Principles

### 1. **Separation of Concerns**
- Classes define data structures (`classes.R`)
- Methods define operations (`methods.R`)
- Rules are modular and reusable (`rules-*.R`)
- Utilities handle common tasks (`utils.R`)

### 2. **Extensibility**
- New validation rules can be added without modifying core code
- Custom rules can be created using builder functions
- Rules can be loaded from external YAML files
- S7 allows easy extension through inheritance

### 3. **Scalability**
- Validation can be parallelized using `future` package
- Large datasets handled efficiently with `data.table` backend option
- Results can be filtered and summarized efficiently
- Incremental validation for large rule sets

### 4. **Maintainability**
- Clear naming conventions
- Comprehensive documentation with roxygen2
- Unit tests for all components
- Vignettes for common use cases

### 5. **User-Friendly**
- Intuitive S7 syntax
- Pre-built common rules
- YAML configuration for non-R users
- Interactive HTML reports
- Clear error messages

## Testing Strategy

```r
# tests/testthat/test-validation.R
test_that("Required columns validation works", {
  df <- data.frame(A = 1:3, B = 4:6)
  dataset <- new_clinical_dataset(df, "TEST", "S001")
  
  rule <- new_validation_rule(
    rule_id = "TEST_001",
    rule_name = "Check required",
    description = "Test",
    severity = "error",
    check_function = check_required_columns,
    parameters = list(columns = c("A", "B"))
  )
  
  report <- validate(dataset, list(rule))
  expect_true(all(report@summary$passed))
})
```

## Usage Examples

### Basic Single Dataset Validation
```r
library(clinvalidate)

# Load data
dm <- new_clinical_dataset(dm_data, "DM", "STUDY001")

# Load pre-defined rules
rules <- load_rule_set("sdtm", domain = "DM")

# Validate
report <- validate(dm, rules)
print(report)

# Export
export_to_html(report, "dm_validation_report.html")
```

### Cross-Dataset Validation
```r
# Create cross-validation object
cross_val <- CrossDatasetValidation(
  datasets = list(DM = dm, AE = ae, LB = lb),
  relationship_rules = load_rule_set("sdtm", type = "cross"),
  join_keys = list(
    DM_AE = "USUBJID",
    DM_LB = "USUBJID"
  )
)

# Validate
cross_report <- validate(cross_val)
print(cross_report)
```

### Custom Rule Creation
```r
# Create custom rule
my_rule <- new_validation_rule(
  rule_id = "CUSTOM_001",
  rule_name = "BMI Range Check",
  description = "Check BMI is reasonable",
  severity = "warning",
  check_function = function(data, params) {
    bmi <- data$WEIGHT / (data$HEIGHT / 100)^2
    bmi >= params$min & bmi <= params$max
  },
  parameters = list(min = 10, max = 50)
)

report <- validate(vs, list(my_rule))
```