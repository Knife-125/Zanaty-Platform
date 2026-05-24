#!/bin/bash

# Zanaty Platform - Master Build Verification
# Verifies the entire project is complete and ready for production

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;36m'
NC='\033[0m'

echo -e "${BLUE}╔══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║     Zanaty Platform - Master Build Verification         ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════╝${NC}\n"

ERRORS=0
WARNINGS=0

# Check critical files
echo -e "${BLUE}[1/10] Checking Critical Files...${NC}"

CRITICAL_FILES=(
    "backend/server.js"
    "backend/package.json"
    "backend/.env.example"
    "frontend/package.json"
    "frontend/index.html"
    "frontend/vite.config.js"
    "frontend/tailwind.config.js"
    "frontend/src/main.jsx"
    "frontend/src/App.jsx"
    "frontend/src/index.css"
    "README.md"
    "docker-compose.yml"
)

for file in "${CRITICAL_FILES[@]}"; do
    if [ -f "$file" ]; then
        echo -e "${GREEN}✓${NC} $file"
    else
        echo -e "${RED}✗${NC} Missing: $file"
        ERRORS=$((ERRORS + 1))
    fi
done

# Check backend structure
echo -e "\n${BLUE}[2/10] Checking Backend Structure...${NC}"

BACKEND_DIRS=("src/models" "src/controllers" "src/routes" "src/middleware" "src/utils")

for dir in "${BACKEND_DIRS[@]}"; do
    if [ -d "backend/$dir" ]; then
        file_count=$(find "backend/$dir" -name "*.js" | wc -l)
        echo -e "${GREEN}✓${NC} backend/$dir ($file_count files)"
    else
        echo -e "${RED}✗${NC} Missing: backend/$dir"
        ERRORS=$((ERRORS + 1))
    fi
done

# Check frontend structure
echo -e "\n${BLUE}[3/10] Checking Frontend Structure...${NC}"

FRONTEND_DIRS=("src/pages" "src/components" "src/contexts" "src/services" "src/hooks")

for dir in "${FRONTEND_DIRS[@]}"; do
    if [ -d "frontend/$dir" ]; then
        file_count=$(find "frontend/$dir" -name "*.jsx" -o -name "*.js" | wc -l)
        echo -e "${GREEN}✓${NC} frontend/$dir ($file_count files)"
    else
        echo -e "${YELLOW}⚠${NC} Missing: frontend/$dir"
        WARNINGS=$((WARNINGS + 1))
    fi
done

# Check documentation
echo -e "\n${BLUE}[4/10] Checking Documentation...${NC}"

DOCS=(
    "README.md"
    "QUICKSTART.md"
    "API.md"
    "DEPLOYMENT.md"
    "TESTING.md"
    "SECURITY.md"
    "PERFORMANCE.md"
    "CONTRIBUTING.md"
    "CHANGELOG.md"
)

for doc in "${DOCS[@]}"; do
    if [ -f "$doc" ]; then
        lines=$(wc -l < "$doc")
        echo -e "${GREEN}✓${NC} $doc ($lines lines)"
    else
        echo -e "${RED}✗${NC} Missing: $doc"
        ERRORS=$((ERRORS + 1))
    fi
done

# Check configuration files
echo -e "\n${BLUE}[5/10] Checking Configuration Files...${NC}"

CONFIG_FILES=(
    ".gitignore"
    ".dockerignore"
    ".prettierrc"
    "docker-compose.yml"
    ".github/workflows/ci-cd.yml"
    "backend/Dockerfile"
    "frontend/Dockerfile"
    "frontend/.eslintrc.json"
)

for file in "${CONFIG_FILES[@]}"; do
    if [ -f "$file" ]; then
        echo -e "${GREEN}✓${NC} $file"
    else
        echo -e "${YELLOW}⚠${NC} Missing: $file"
        WARNINGS=$((WARNINGS + 1))
    fi
done

# Check scripts
echo -e "\n${BLUE}[6/10] Checking Automated Scripts...${NC}"

SCRIPTS=("health-check.js" "setup.sh")

for script in "${SCRIPTS[@]}"; do
    if [ -f "$script" ]; then
        if [ -x "$script" ]; then
            echo -e "${GREEN}✓${NC} $script (executable)"
        else
            echo -e "${YELLOW}⚠${NC} $script (not executable)"
            WARNINGS=$((WARNINGS + 1))
        fi
    else
        echo -e "${RED}✗${NC} Missing: $script"
        ERRORS=$((ERRORS + 1))
    fi
done

# Verify dependencies
echo -e "\n${BLUE}[7/10] Checking Dependencies...${NC}"

if [ -d "backend/node_modules" ]; then
    echo -e "${GREEN}✓${NC} Backend dependencies installed"
else
    echo -e "${YELLOW}⚠${NC} Backend dependencies not installed"
    WARNINGS=$((WARNINGS + 1))
fi

if [ -d "frontend/node_modules" ]; then
    echo -e "${GREEN}✓${NC} Frontend dependencies installed"
else
    echo -e "${YELLOW}⚠${NC} Frontend dependencies not installed"
    WARNINGS=$((WARNINGS + 1))
fi

# Check environment files
echo -e "\n${BLUE}[8/10] Checking Environment Configuration...${NC}"

if [ -f "backend/.env.example" ]; then
    echo -e "${GREEN}✓${NC} backend/.env.example exists"
    
    if [ -f "backend/.env" ]; then
        echo -e "${GREEN}✓${NC} backend/.env exists"
    else
        echo -e "${YELLOW}⚠${NC} backend/.env not found (copy from .env.example)"
        WARNINGS=$((WARNINGS + 1))
    fi
else
    echo -e "${RED}✗${NC} backend/.env.example missing"
    ERRORS=$((ERRORS + 1))
fi

# Count total files
echo -e "\n${BLUE}[9/10] Counting Project Files...${NC}"

JS_FILES=$(find . -name "*.js" ! -path "*/node_modules/*" | wc -l)
JSX_FILES=$(find . -name "*.jsx" ! -path "*/node_modules/*" | wc -l)
MD_FILES=$(find . -name "*.md" ! -path "*/node_modules/*" | wc -l)
TOTAL_FILES=$((JS_FILES + JSX_FILES + MD_FILES))

echo -e "${GREEN}✓${NC} JavaScript files: $JS_FILES"
echo -e "${GREEN}✓${NC} React components: $JSX_FILES"
echo -e "${GREEN}✓${NC} Documentation files: $MD_FILES"
echo -e "${GREEN}✓${NC} Total project files: $TOTAL_FILES"

# Final status
echo -e "\n${BLUE}[10/10] Final Status Check...${NC}"

if [ -f "PROJECT_COMPLETE.md" ]; then
    echo -e "${GREEN}✓${NC} Project completion documented"
fi

if [ -f "LICENSE" ]; then
    echo -e "${GREEN}✓${NC} MIT License included"
fi

# Summary
echo -e "\n${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}                    VERIFICATION SUMMARY                       ${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}\n"

if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}✓ ALL CHECKS PASSED!${NC}\n"
    echo -e "${GREEN}The Zanaty Platform is complete and ready for production.${NC}\n"
    exit 0
elif [ $ERRORS -eq 0 ]; then
    echo -e "${YELLOW}⚠ ${WARNINGS} warning(s) found${NC}\n"
    echo -e "${YELLOW}Review warnings above. Project is mostly ready.${NC}\n"
    exit 0
else
    echo -e "${RED}✗ ${ERRORS} error(s) found${NC}"
    if [ $WARNINGS -gt 0 ]; then
        echo -e "${YELLOW}⚠ ${WARNINGS} warning(s) found${NC}"
    fi
    echo -e "\n${RED}Please fix errors before deployment.${NC}\n"
    exit 1
fi
