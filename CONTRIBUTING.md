# Contributing to HCUPkit

Thank you for your interest in contributing to HCUPkit.

## Reporting Issues

- Use [GitHub Issues](https://github.com/cgbielick/HCUPkit/issues) to report bugs or request features
- Include a minimal reproducible example when reporting bugs
- Note your R version and operating system

## Pull Requests

1. Fork the repository and create a feature branch
2. Follow the existing code style (roxygen2 documentation, testthat tests)
3. Add tests for new functionality
4. Run `devtools::check()` and ensure zero errors and zero warnings
5. Update documentation if you change function signatures

## Development Setup

```r
# Install development dependencies
install.packages(c("devtools", "testthat", "roxygen2", "knitr", "rmarkdown"))

# Clone and install
git clone https://github.com/cgbielick/HCUPkit.git
devtools::install("HCUPkit")

# Run tests
devtools::test()
```

## NIS Data Requirements

HCUPkit requires NIS data files purchased from HCUP under a Data Use Agreement. Tests use bundled synthetic data and do not require real NIS files.

## Code of Conduct

This project follows the [Contributor Covenant](CODE_OF_CONDUCT.md). By participating, you agree to uphold this code.
