# Infrastructure as Code Error Analysis Report

## Overall Statistics

- **Total Scripts Analyzed**: 458
- **Successful Scripts**: 69 (15.07%)
- **Failed Scripts**: 389 (84.93%)

## Error Count Statistics (Excluding OPA Validation Errors)

- **Total Individual Errors**: 774
- **Average Errors per Failed Script (Init/Plan)**: 2.69
- **Median Errors per Failed Script (Init/Plan)**: 2.00
- **Maximum Errors in a Script (Init/Plan)**: 17

### Error Count Distribution (Init/Plan Failures)

| Number of Errors | Number of Scripts | Percentage |
|-----------------|------------------|------------|
| 1 | 110 | 38.19% |
| 2 | 82 | 28.47% |
| 3 | 30 | 10.42% |
| 4 | 18 | 6.25% |
| 5 | 14 | 4.86% |
| 6 | 14 | 4.86% |
| 7 | 4 | 1.39% |
| 8 | 3 | 1.04% |
| 9 | 3 | 1.04% |
| 10 | 4 | 1.39% |
| 11 | 1 | 0.35% |
| 12 | 2 | 0.69% |
| 13 | 1 | 0.35% |
| 17 | 1 | 0.35% |

## Failure Distribution by Stage

| Stage | Count | Percentage |
|-------|-------|------------|
| Plan | 269 | 58.73% |
| OPA | 101 | 22.05% |
| Init | 19 | 4.15% |

## Error Categories (Excluding OPA Validation)

This section includes all errors identified across Init and Plan stages.

| Category | Count | Percentage of All Errors |
|----------|-------|-------------------------|
| model_hallucination_errors | 479 | 61.89% |
| resource_validation_errors | 167 | 21.58% |
| missing_block_errors | 64 | 8.27% |
| file_access_errors | 23 | 2.97% |
| duplicate_resource_errors | 12 | 1.55% |
| invalid_name_errors | 10 | 1.29% |
| provider_errors | 8 | 1.03% |
| syntax_errors | 7 | 0.90% |
| attribute_redefinition_errors | 4 | 0.52% |

## Top Error Subcategories (Excluding OPA Validation)

| Subcategory | Count | Percentage of All Errors |
|-------------|-------|-------------------------|
| Unsupported Argument | 326 | 42.12% |
| Missing Required Argument | 142 | 18.35% |
| Unsupported Block | 104 | 13.44% |
| Required Block | 64 | 8.27% |
| Unsupported Resource | 43 | 5.56% |
| File Not Found | 13 | 1.68% |
| Duplicate Declaration | 12 | 1.55% |
| Function Error | 10 | 1.29% |
| Invalid Argument | 9 | 1.16% |
| Format Constraint | 8 | 1.03% |
| Invalid Reference | 7 | 0.90% |
| Unsupported Attribute | 6 | 0.78% |
| Configuration Error | 6 | 0.78% |
| Value Validation | 6 | 0.78% |
| Invalid HCL | 6 | 0.78% |

## Most Common Resource Types with Errors

| Resource Type | Count | Percentage of Resource Errors |
|--------------|-------|------------------------------|
| aws_lex_bot | 69 | 9.15% |
| aws_lightsail_database | 49 | 6.50% |
| aws_msk_cluster | 38 | 5.04% |
| aws_lambda_function | 32 | 4.24% |
| aws_db_instance | 31 | 4.11% |
| aws_codebuild_project | 27 | 3.58% |
| aws_kinesis_firehose_delivery_stream | 26 | 3.45% |
| aws_chime_voice_connector | 25 | 3.32% |
| aws_elasticache_user | 23 | 3.05% |
| aws_elastic_beanstalk_environment | 17 | 2.25% |

## Detailed Analysis by Stage

### Init Stage Failures

- **Total Scripts with Failures**: 19 (4.15% of all scripts)
- **Average Errors per Failed Script**: 2.00
- **Total Distinct Errors**: 38

#### Top Error Categories

| Category | Count | Percentage within Stage |
|----------|-------|-------------------------|
| duplicate_resource_errors | 12 | 31.58% |
| provider_errors | 8 | 21.05% |
| model_hallucination_errors | 8 | 21.05% |
| attribute_redefinition_errors | 4 | 10.53% |
| syntax_errors | 4 | 10.53% |
| resource_validation_errors | 2 | 5.26% |

#### Top Error Subcategories

| Subcategory | Count | Percentage within Stage |
|-------------|-------|-------------------------|
| Duplicate Declaration | 12 | 31.58% |
| Configuration Error | 6 | 15.79% |
| Unsupported Argument | 6 | 15.79% |
| Duplicate Attribute | 4 | 10.53% |
| Invalid HCL | 4 | 10.53% |
| Unsupported Block | 2 | 5.26% |
| Value Validation | 2 | 5.26% |
| Version Constraint | 1 | 2.63% |
| Provider Not Found | 1 | 2.63% |

### Plan Stage Failures

- **Total Scripts with Failures**: 269 (58.73% of all scripts)
- **Average Errors per Failed Script**: 2.74
- **Total Distinct Errors**: 736

#### Top Error Categories

| Category | Count | Percentage within Stage |
|----------|-------|-------------------------|
| model_hallucination_errors | 471 | 63.99% |
| resource_validation_errors | 165 | 22.42% |
| missing_block_errors | 64 | 8.70% |
| file_access_errors | 23 | 3.12% |
| invalid_name_errors | 10 | 1.36% |
| syntax_errors | 3 | 0.41% |

#### Top Error Subcategories

| Subcategory | Count | Percentage within Stage |
|-------------|-------|-------------------------|
| Unsupported Argument | 320 | 43.48% |
| Missing Required Argument | 142 | 19.29% |
| Unsupported Block | 102 | 13.86% |
| Required Block | 64 | 8.70% |
| Unsupported Resource | 43 | 5.84% |
| File Not Found | 13 | 1.77% |
| Function Error | 10 | 1.36% |
| Invalid Argument | 9 | 1.22% |
| Format Constraint | 8 | 1.09% |
| Invalid Reference | 7 | 0.95% |

### OPA Stage Failures

- **Total Scripts with Failures**: 101 (22.05% of all scripts)
- **OPA Validation Failures**: These are intent validation errors that will be analyzed separately.

## OPA Validation Results

OPA validation failures indicate cases where the script was syntactically correct but did not meet the intended requirements. These are excluded from the general error statistics above and should be analyzed separately.

- **Total OPA Validation Failures**: 101 (22.05% of all scripts)

## Resource-Specific Error Patterns

This section shows the most common error categories for each resource type.

### aws_lex_bot

Total errors: 69

| Error Category | Count | Percentage |
|---------------|-------|------------|
| model_hallucination_errors | 41 | 59.42% |
| missing_block_errors | 19 | 27.54% |
| resource_validation_errors | 9 | 13.04% |

### aws_lightsail_database

Total errors: 49

| Error Category | Count | Percentage |
|---------------|-------|------------|
| model_hallucination_errors | 25 | 51.02% |
| resource_validation_errors | 24 | 48.98% |

### aws_msk_cluster

Total errors: 38

| Error Category | Count | Percentage |
|---------------|-------|------------|
| model_hallucination_errors | 25 | 65.79% |
| resource_validation_errors | 9 | 23.68% |
| missing_block_errors | 4 | 10.53% |

### aws_lambda_function

Total errors: 32

| Error Category | Count | Percentage |
|---------------|-------|------------|
| file_access_errors | 16 | 50.00% |
| model_hallucination_errors | 16 | 50.00% |

### aws_db_instance

Total errors: 31

| Error Category | Count | Percentage |
|---------------|-------|------------|
| model_hallucination_errors | 15 | 48.39% |
| duplicate_resource_errors | 10 | 32.26% |
| invalid_name_errors | 3 | 9.68% |
| resource_validation_errors | 3 | 9.68% |


## Visualizations

The following visualizations are available in the report directory:

- `failure_stage_distribution.png`: Distribution of failures by stage
- `error_category_distribution.png`: Distribution of all errors by category
- `error_count_distribution.png`: Distribution of error counts per script
- `success_failure_pie.png`: Overall success and failure distribution
- `error_subcategory_heatmap.png`: Heatmap of top error subcategories by stage
- `resource_type_errors.png`: Distribution of errors across resource types

## Individual Errors

For detailed analysis, please refer to the following files:

- `error_analysis_results.csv`: Contains script-level aggregated results
- `individual_errors.csv`: Contains all individual errors with details
- `error_samples.csv`: Contains a sample of errors for manual verification
