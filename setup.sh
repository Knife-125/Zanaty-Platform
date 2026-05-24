#!/bin/bash

# Zanaty Platform - Automated Setup Script
# This script helps you set up the project quickly

set -e  # Exit on error

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;36m'
NC='\033[0m' # No Color

# Helper functions
print_header() {
    echo -e "\n${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}\n"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

# Welcome message
clear
echo -e "${BLUE}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║         Zanaty Platform - Setup Script v1.0.0            ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════╝${NC}\n"

print_info "This script will help you set up Zanaty Platform"
echo ""

# Check Node.js version
print_header "Checking Prerequisites"

if ! command -v node &> /dev/null; then
    print_error "Node.js is not installed. Please install Node.js 18+ first."
    exit 1
fi

NODE_VERSION=$(node -v | cut -d'v' -f2 | cut -d'.' -f1)
if [ "$NODE_VERSION" -lt 18 ]; then
    print_error "Node.js version must be 18 or higher. Current: $(node -v)"
    exit 1
fi
print_success "Node.js $(node -v)"

if ! command -v npm &> /dev/null; then
    print_error "npm is not installed"
    exit 1
fi
print_success "npm $(npm -v)"

# Check MongoDB
if command -v mongosh &> /dev/null || command -v mongo &> /dev/null; then
    print_success "MongoDB client found"
else
    print_warning "MongoDB client not found. You'll need MongoDB running or a MongoDB Atlas URI."
fi

# Install dependencies
print_header "Installing Dependencies"

print_info "Installing backend dependencies..."
cd backend
if npm install; then
    print_success "Backend dependencies installed"
else
    print_error "Failed to install backend dependencies"
    exit 1
fi
cd ..

print_info "Installing frontend dependencies..."
cd frontend
if npm install; then
    print_success "Frontend dependencies installed"
else
    print_error "Failed to install frontend dependencies"
    exit 1
fi
cd ..

# Setup environment files
print_header "Setting Up Environment Configuration"

if [ ! -f "backend/.env" ]; then
    print_info "Creating backend/.env from template..."
    cp backend/.env.example backend/.env
    print_success "Created backend/.env"
    print_warning "⚠ IMPORTANT: Edit backend/.env and update the following:"
    echo "  - MONGODB_URI (your MongoDB connection string)"
    echo "  - JWT_SECRET (generate a strong random string)"
    echo "  - FRONTEND_URL (http://localhost:5173 for development)"
else
    print_success "backend/.env already exists"
fi

# Prompt for configuration
echo ""
read -p "Do you want to configure environment variables now? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    print_info "Opening backend/.env in your default editor..."
    ${EDITOR:-nano} backend/.env
fi

# Offer to seed database
print_header "Database Setup"

echo "Do you want to seed the database with demo data?"
echo "This will create demo accounts and sample businesses."
echo ""
echo "Demo accounts that will be created:"
echo "  - Admin: admin@zanaty.com / Admin@1234"
echo "  - Teacher: sara@teacher.com / Teacher@123"
echo "  - Restaurant: rest@zanaty.com / Owner@1234"
echo "  - Shop: shop@zanaty.com / Owner@1234"
echo "  - Customer: customer@zanaty.com / Customer@123"
echo ""
read -p "Seed database now? (y/n) " -n 1 -r
echo

if [[ $REPLY =~ ^[Yy]$ ]]; then
    print_info "Seeding database..."
    cd backend
    if npm run seed; then
        print_success "Database seeded successfully"
    else
        print_warning "Database seeding failed. You may need to check your MongoDB connection."
    fi
    cd ..
fi

# Git initialization
print_header "Git Setup"

if [ ! -d ".git" ]; then
    read -p "Initialize Git repository? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        git init
        git add .
        git commit -m "Initial commit - Zanaty Platform v1.0.0"
        print_success "Git repository initialized"
    fi
else
    print_success "Git repository already initialized"
fi

# Final instructions
print_header "Setup Complete! 🎉"

echo -e "${GREEN}✓ Setup completed successfully!${NC}\n"
echo "Next steps:"
echo ""
echo "1. Start the backend server:"
echo -e "   ${BLUE}cd backend && npm run dev${NC}"
echo ""
echo "2. In a new terminal, start the frontend:"
echo -e "   ${BLUE}cd frontend && npm run dev${NC}"
echo ""
echo "3. Open your browser and visit:"
echo -e "   ${BLUE}http://localhost:5173${NC}"
echo ""
echo "4. Login with demo accounts (if you seeded the database):"
echo "   Admin: admin@zanaty.com / Admin@1234"
echo "   Customer: customer@zanaty.com / Customer@123"
echo ""
echo "For detailed documentation, see:"
echo "  - QUICKSTART.md — Quick start guide"
echo "  - README.md — Complete documentation"
echo "  - API.md — API reference"
echo ""
echo "Run health check at any time:"
echo -e "   ${BLUE}node health-check.js${NC}"
echo ""
echo -e "${GREEN}Happy coding! 🚀${NC}\n"
