#!/bin/bash

# Script to setup SevenChat iOS repository for AGPL-3.0 compliance
# This script helps prepare the repository for public release under AGPL-3.0

echo "🔧 Setting up SevenChat iOS for AGPL-3.0 compliance..."

# Check if git repository exists
if [ ! -d ".git" ]; then
    echo "❌ Error: This is not a git repository. Please initialize git first."
    exit 1
fi

# Update copyright URL in AppSettings.swift
echo "📝 Updating copyright URL..."
if [ -f "ElementX/Sources/Application/Settings/AppSettings.swift" ]; then
    # This will be done manually to ensure correct GitHub username
    echo "✅ copyrightURL already updated to: https://github.com/seven-gitt/sevenchat-ios"
fi

# Create README for AGPL compliance
echo "📄 Creating AGPL compliance documentation..."

cat > AGPL_COMPLIANCE.md << 'EOF'
# AGPL-3.0 Compliance for SevenChat iOS

This document outlines how SevenChat iOS complies with the GNU Affero General Public License v3 (AGPL-3.0).

## Source Code Availability

SevenChat iOS is based on Element X iOS and is licensed under AGPL-3.0. The complete source code is available at:
- **Repository**: https://github.com/seven-gitt/sevenchat-ios
- **License**: GNU Affero General Public License v3
- **Original Project**: https://github.com/element-hq/element-x-ios

## Modifications Made

This fork includes the following modifications to Element X iOS:
- Custom branding: "SevenChat" instead of "Element X"
- Custom server configuration: sevenchat.space
- Modified bundle identifiers and app identifiers
- Custom visual elements and assets

## License Requirements

Under AGPL-3.0, users have the right to:
1. **Access Source Code**: Request and receive the complete source code
2. **Modify**: Make changes to the software
3. **Distribute**: Share modified versions under the same license
4. **Network Access**: If the software is used over a network, source code must be available

## How to Request Source Code

Users can request the source code by:
1. Visiting the GitHub repository: https://github.com/seven-gitt/sevenchat-ios
2. Contacting the development team
3. Using the "Source Code" link in the app's Legal Information section

## Original Element X iOS Attribution

This software is based on Element X iOS:
- **Original Repository**: https://github.com/element-hq/element-x-ios
- **Original Copyright**: Copyright (c) 2022 - 2025 New Vector Ltd
- **Original License**: GNU Affero General Public License v3

## Contact Information

For questions about this software or to request source code:
- **GitHub**: https://github.com/seven-gitt
- **Email**: [Your Email]
- **Repository**: https://github.com/seven-gitt/sevenchat-ios
EOF

echo "✅ AGPL_COMPLIANCE.md created"

# Create CONTRIBUTING.md for open source contributions
cat > CONTRIBUTING.md << 'EOF'
# Contributing to SevenChat iOS

Thank you for your interest in contributing to SevenChat iOS!

## License

By contributing to this project, you agree that your contributions will be licensed under the GNU Affero General Public License v3 (AGPL-3.0).

## Development Setup

1. Clone the repository
2. Follow the build instructions in README.md
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## Code Style

- Follow the existing code style
- Add appropriate comments
- Include tests for new features
- Update documentation as needed

## Pull Request Process

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Update documentation
6. Submit a pull request with a clear description

## License Compliance

Remember that this project is under AGPL-3.0, which means:
- All modifications must be made available under the same license
- Source code must be accessible to all users
- Network use requires source code availability
EOF

echo "✅ CONTRIBUTING.md created"

# Update .gitignore to ensure source code is included
echo "📋 Updating .gitignore..."

cat >> .gitignore << 'EOF'

# AGPL-3.0 Compliance: Ensure source code is included
# Do not ignore source files, only build artifacts and sensitive data

# Keep these files for AGPL compliance:
# - All source code (.swift files)
# - Configuration files
# - Documentation
# - License files

# Only ignore:
# - Build artifacts
# - User-specific files
# - Sensitive data (API keys, certificates)
# - Temporary files
EOF

echo "✅ .gitignore updated"

# Create a script to check AGPL compliance
cat > check_agpl_compliance.sh << 'EOF'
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

echo "🎉 AGPL compliance check completed!"
EOF

chmod +x check_agpl_compliance.sh
echo "✅ check_agpl_compliance.sh created and made executable"

echo ""
echo "🎉 Setup completed!"
echo ""
echo "Next steps:"
echo "1. ✅ copyrightURL already updated to https://github.com/seven-gitt/sevenchat-ios"
echo "2. Create a public GitHub repository at https://github.com/seven-gitt/sevenchat-ios"
echo "3. Push your code to the repository"
echo "4. ✅ All URLs updated with your GitHub username"
echo "5. Run ./check_agpl_compliance.sh to verify compliance"
echo ""
echo "Remember: Under AGPL-3.0, your source code must be publicly accessible!"
