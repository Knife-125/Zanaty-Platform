#!/usr/bin/env node

/**
 * Zanaty Platform - Health Check & Verification Script
 * 
 * Verifies that the application is properly configured and running.
 * Run this before deployment to catch configuration issues.
 */

const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

const colors = {
  reset: '\x1b[0m',
  green: '\x1b[32m',
  red: '\x1b[31m',
  yellow: '\x1b[33m',
  blue: '\x1b[36m',
};

const log = {
  success: (msg) => console.log(`${colors.green}✓${colors.reset} ${msg}`),
  error: (msg) => console.log(`${colors.red}✗${colors.reset} ${msg}`),
  warning: (msg) => console.log(`${colors.yellow}⚠${colors.reset} ${msg}`),
  info: (msg) => console.log(`${colors.blue}ℹ${colors.reset} ${msg}`),
  header: (msg) => console.log(`\n${colors.blue}${'='.repeat(60)}${colors.reset}\n${msg}\n${colors.blue}${'='.repeat(60)}${colors.reset}`),
};

let errors = 0;
let warnings = 0;

// Check if file exists
const fileExists = (filePath) => {
  try {
    return fs.existsSync(filePath);
  } catch {
    return false;
  }
};

// Check if command exists
const commandExists = (cmd) => {
  try {
    execSync(`which ${cmd}`, { stdio: 'ignore' });
    return true;
  } catch {
    return false;
  }
};

// Check Node version
const checkNodeVersion = () => {
  log.header('Checking Node.js Version');
  const nodeVersion = process.version;
  const majorVersion = parseInt(nodeVersion.split('.')[0].slice(1));
  
  if (majorVersion >= 18) {
    log.success(`Node.js version: ${nodeVersion} (✓ >= 18)`);
  } else {
    log.error(`Node.js version: ${nodeVersion} (✗ Required: >= 18)`);
    errors++;
  }
};

// Check required files
const checkRequiredFiles = () => {
  log.header('Checking Required Files');
  
  const requiredFiles = [
    'backend/package.json',
    'backend/server.js',
    'backend/.env.example',
    'frontend/package.json',
    'frontend/index.html',
    'frontend/vite.config.js',
    'README.md',
    'QUICKSTART.md',
  ];
  
  requiredFiles.forEach(file => {
    if (fileExists(file)) {
      log.success(file);
    } else {
      log.error(`Missing: ${file}`);
      errors++;
    }
  });
};

// Check environment configuration
const checkEnvironment = () => {
  log.header('Checking Environment Configuration');
  
  // Backend .env
  if (fileExists('backend/.env')) {
    log.success('backend/.env exists');
    
    const envContent = fs.readFileSync('backend/.env', 'utf-8');
    const requiredVars = ['MONGODB_URI', 'JWT_SECRET', 'FRONTEND_URL'];
    
    requiredVars.forEach(varName => {
      if (envContent.includes(`${varName}=`)) {
        const value = envContent.match(new RegExp(`${varName}=(.+)`))?.[1];
        if (value && value.trim() && !value.includes('your_') && !value.includes('changeme')) {
          log.success(`${varName} is configured`);
        } else {
          log.warning(`${varName} exists but may need updating`);
          warnings++;
        }
      } else {
        log.error(`${varName} not found in .env`);
        errors++;
      }
    });
    
    // Check JWT_SECRET length
    const jwtSecret = envContent.match(/JWT_SECRET=(.+)/)?.[1];
    if (jwtSecret && jwtSecret.length >= 32) {
      log.success('JWT_SECRET is sufficiently long (>= 32 chars)');
    } else {
      log.warning('JWT_SECRET should be at least 32 characters');
      warnings++;
    }
  } else {
    log.error('backend/.env not found. Copy from .env.example');
    errors++;
  }
};

// Check dependencies
const checkDependencies = () => {
  log.header('Checking Dependencies');
  
  // Backend node_modules
  if (fileExists('backend/node_modules')) {
    log.success('Backend dependencies installed');
  } else {
    log.error('Backend dependencies not installed. Run: cd backend && npm install');
    errors++;
  }
  
  // Frontend node_modules
  if (fileExists('frontend/node_modules')) {
    log.success('Frontend dependencies installed');
  } else {
    log.error('Frontend dependencies not installed. Run: cd frontend && npm install');
    errors++;
  }
};

// Check MongoDB connection
const checkMongoDB = () => {
  log.header('Checking MongoDB');
  
  if (commandExists('mongosh') || commandExists('mongo')) {
    log.success('MongoDB client found');
    
    // Try to connect
    try {
      if (fileExists('backend/.env')) {
        const envContent = fs.readFileSync('backend/.env', 'utf-8');
        const mongoUri = envContent.match(/MONGODB_URI=(.+)/)?.[1];
        
        if (mongoUri && mongoUri.includes('mongodb://')) {
          log.info('Testing MongoDB connection...');
          execSync(`mongosh "${mongoUri}" --eval "db.version()" --quiet`, { stdio: 'ignore' });
          log.success('MongoDB connection successful');
        } else if (mongoUri && mongoUri.includes('mongodb+srv://')) {
          log.info('MongoDB Atlas URI detected (connection test skipped)');
        }
      }
    } catch (error) {
      log.warning('Could not connect to MongoDB. Ensure MongoDB is running.');
      warnings++;
    }
  } else {
    log.warning('MongoDB client not found. Install mongosh to verify connections.');
    warnings++;
  }
};

// Check ports
const checkPorts = () => {
  log.header('Checking Port Availability');
  
  const checkPort = (port, service) => {
    try {
      execSync(`lsof -i :${port}`, { stdio: 'ignore' });
      log.warning(`Port ${port} (${service}) is already in use`);
      warnings++;
    } catch {
      log.success(`Port ${port} (${service}) is available`);
    }
  };
  
  checkPort(5000, 'Backend');
  checkPort(5173, 'Frontend');
  checkPort(27017, 'MongoDB');
};

// Check Git
const checkGit = () => {
  log.header('Checking Git Configuration');
  
  if (commandExists('git')) {
    log.success('Git is installed');
    
    if (fileExists('.git')) {
      log.success('Git repository initialized');
    } else {
      log.info('Git repository not initialized. Run: git init');
    }
    
    if (fileExists('.gitignore')) {
      log.success('.gitignore exists');
    } else {
      log.warning('.gitignore not found');
      warnings++;
    }
  } else {
    log.warning('Git not installed');
    warnings++;
  }
};

// Check Docker (optional)
const checkDocker = () => {
  log.header('Checking Docker (Optional)');
  
  if (commandExists('docker')) {
    log.success('Docker is installed');
    
    if (commandExists('docker-compose') || commandExists('docker compose')) {
      log.success('Docker Compose is available');
      
      if (fileExists('docker-compose.yml')) {
        log.success('docker-compose.yml exists');
      }
    } else {
      log.info('Docker Compose not found (optional)');
    }
  } else {
    log.info('Docker not installed (optional)');
  }
};

// Security checks
const checkSecurity = () => {
  log.header('Security Checks');
  
  // Check for exposed secrets in .env files
  if (fileExists('backend/.env')) {
    const envContent = fs.readFileSync('backend/.env', 'utf-8');
    
    if (envContent.includes('your_') || envContent.includes('changeme') || envContent.includes('example')) {
      log.warning('Backend .env contains placeholder values. Update before deployment.');
      warnings++;
    } else {
      log.success('Backend .env appears to be configured');
    }
  }
  
  // Check if .env is in .gitignore
  if (fileExists('.gitignore')) {
    const gitignore = fs.readFileSync('.gitignore', 'utf-8');
    if (gitignore.includes('.env')) {
      log.success('.env files are in .gitignore');
    } else {
      log.error('.env should be in .gitignore to prevent secret leaks');
      errors++;
    }
  }
  
  // Check for vulnerable dependencies
  log.info('Run "npm audit" in backend and frontend directories to check for vulnerabilities');
};

// Check build
const checkBuild = () => {
  log.header('Checking Build Configuration');
  
  const backendPackage = JSON.parse(fs.readFileSync('backend/package.json', 'utf-8'));
  const frontendPackage = JSON.parse(fs.readFileSync('frontend/package.json', 'utf-8'));
  
  // Backend scripts
  if (backendPackage.scripts?.start) {
    log.success('Backend has start script');
  } else {
    log.error('Backend missing start script');
    errors++;
  }
  
  if (backendPackage.scripts?.dev) {
    log.success('Backend has dev script');
  }
  
  // Frontend scripts
  if (frontendPackage.scripts?.build) {
    log.success('Frontend has build script');
  } else {
    log.error('Frontend missing build script');
    errors++;
  }
  
  if (frontendPackage.scripts?.dev) {
    log.success('Frontend has dev script');
  }
};

// Print summary
const printSummary = () => {
  log.header('Health Check Summary');
  
  if (errors === 0 && warnings === 0) {
    console.log(`\n${colors.green}✓ All checks passed! Your application is ready.${colors.reset}\n`);
  } else {
    if (errors > 0) {
      console.log(`\n${colors.red}✗ ${errors} error(s) found. Please fix before deployment.${colors.reset}`);
    }
    if (warnings > 0) {
      console.log(`${colors.yellow}⚠ ${warnings} warning(s) found. Review recommended.${colors.reset}\n`);
    }
  }
  
  log.info('Next steps:');
  console.log('  1. Fix any errors shown above');
  console.log('  2. Review warnings');
  console.log('  3. Run: cd backend && npm run dev');
  console.log('  4. Run: cd frontend && npm run dev');
  console.log('  5. Visit: http://localhost:5173');
  console.log('  6. Read QUICKSTART.md for detailed instructions\n');
};

// Run all checks
const runHealthCheck = () => {
  console.log(`\n${colors.blue}╔═══════════════════════════════════════════════════════════╗${colors.reset}`);
  console.log(`${colors.blue}║         Zanaty Platform - Health Check v1.0.0            ║${colors.reset}`);
  console.log(`${colors.blue}╚═══════════════════════════════════════════════════════════╝${colors.reset}\n`);
  
  checkNodeVersion();
  checkRequiredFiles();
  checkEnvironment();
  checkDependencies();
  checkMongoDB();
  checkPorts();
  checkGit();
  checkDocker();
  checkSecurity();
  checkBuild();
  printSummary();
  
  process.exit(errors > 0 ? 1 : 0);
};

// Run if called directly
if (require.main === module) {
  runHealthCheck();
}

module.exports = { runHealthCheck };
