# FHIRPath Parser Development Commands

# Run all tests
test:
    gleam test

# Build the project
build:
    gleam build

# Run the CLI tool
run:
    gleam run

# Run with specific input
run-input INPUT:
    echo "{{INPUT}}" | gleam run

# Check formatting
format:
    gleam format --check

# Fix formatting
format-fix:
    gleam format

# Type check
check:
    gleam check

# Clean build artifacts
clean:
    rm -rf build/

# Install dependencies
deps:
    gleam deps download

# Run a specific test
test-file FILE:
    gleam test --module {{FILE}}

# Start development mode (watch for changes)
dev:
    watchexec -e gleam "just build && just test"

# Show tokens for a FHIRPath expression
tokens EXPRESSION:
    echo "Tokenizing: {{EXPRESSION}}"
    gleam run -- tokens "{{EXPRESSION}}"

# Show AST for a FHIRPath expression
ast EXPRESSION:
    echo "Parsing: {{EXPRESSION}}"
    gleam run -- ast "{{EXPRESSION}}"

# Evaluate a FHIRPath expression (when evaluator is ready)
evaluate EXPRESSION DATA="":
    @if [ "{{DATA}}" = "" ]; then \
        echo "Evaluating: {{EXPRESSION}}"; \
        gleam run -- evaluate "{{EXPRESSION}}"; \
    else \
        echo "Evaluating: {{EXPRESSION}} with data: {{DATA}}"; \
        gleam run -- evaluate "{{EXPRESSION}}" --data "{{DATA}}"; \
    fi

# Run JSON test cases
test-cases PATTERN="":
    @if [ "{{PATTERN}}" = "" ]; then \
        echo "Running all test cases"; \
        gleam run -- test; \
    else \
        echo "Running test cases matching: {{PATTERN}}"; \
        gleam run -- test "{{PATTERN}}"; \
    fi

# Generate test coverage report
test-coverage OUTPUT="coverage-report.md":
    echo "Generating test coverage report: {{OUTPUT}}"
    gleam run -- coverage --output "{{OUTPUT}}"

# Interactive CLI mode
interactive:
    gleam run -- interactive

# Run all quality checks
ci: format check test build

# Show project status
status:
    @echo "FHIRPath Parser Project Status:"
    @echo "==============================="
    @echo "Project files:"
    @find src -name "*.gleam" -exec echo "  {}" \;
    @echo ""
    @echo "Test files:"  
    @find test -name "*.gleam" -exec echo "  {}" \;
    @echo ""
    @echo "Dependencies:"
    @gleam deps list

# Initialize project (first time setup)
init: deps build test
    @echo "✅ FHIRPath parser project initialized successfully!"
    @echo ""
    @echo "Available commands:"
    @just --list