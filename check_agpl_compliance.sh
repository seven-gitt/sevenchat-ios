#!/bin/bash

# Script to check AGPL-3.0 compliance

echo "🔍 Checking AGPL-3.0 compliance..."

# Check if LICENSE file exists
if [ ! -f "LICENSE" ]; then
    echo "❌ LICENSE file not found"
    exit 1
else
    echo "✅ LICENSE file found"
fi

# Check if README mentions AGPL
if grep -q "AGPL" README.md; then
    echo "✅ README mentions AGPL license"
else
    echo "❌ README does not mention AGPL license"
fi

# Check if source code is accessible
if [ -d "ElementX/Sources" ]; then
    echo "✅ Source code directory exists"
else
    echo "❌ Source code directory not found"
fi

# Check if copyright information is present
if grep -q "Copyright" README.md; then
    echo "✅ Copyright information found in README"
else
    echo "❌ Copyright information not found in README"
fi

# Check if original project attribution is present
if grep -q "element-hq/element-x-ios" README.md; then
    echo "✅ Original project attribution found"
else
    echo "❌ Original project attribution not found"
fi

# Check if GitHub repository URL is correct
if grep -q "seven-gitt/sevenchat-ios" ElementX/Sources/Application/Settings/AppSettings.swift; then
    echo "✅ GitHub repository URL is correctly set"
else
    echo "❌ GitHub repository URL is not correctly set"
fi

# Check if AGPL_COMPLIANCE.md exists
if [ -f "AGPL_COMPLIANCE.md" ]; then
    echo "✅ AGPL_COMPLIANCE.md file exists"
else
    echo "❌ AGPL_COMPLIANCE.md file not found"
fi

# Check if CONTRIBUTING.md exists
if [ -f "CONTRIBUTING.md" ]; then
    echo "✅ CONTRIBUTING.md file exists"
else
    echo "❌ CONTRIBUTING.md file not found"
fi

echo ""
echo "🎉 AGPL compliance check completed!"
echo ""
echo "Summary:"
echo "- Repository: https://github.com/seven-gitt/sevenchat-ios"
echo "- License: GNU Affero General Public License v3"
echo "- Based on: Element X iOS"
echo ""
echo "Next steps:"
echo "1. Create the GitHub repository at https://github.com/seven-gitt/sevenchat-ios"
echo "2. Push your code to the repository"
echo "3. Make sure the repository is public"
echo "4. Update your email in the documentation if needed"
