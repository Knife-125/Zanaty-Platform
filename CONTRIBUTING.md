# Contributing to Zanaty Platform 🤝

Thank you for your interest in contributing to Zanaty Platform! This guide will help you understand how to contribute effectively.

---

## Code of Conduct

### Our Pledge
We are committed to providing a welcoming and inclusive environment for all contributors. We expect all participants to:

- **Be respectful** — Treat everyone with courtesy and professionalism
- **Be inclusive** — Welcome people of all backgrounds and experiences
- **Give credit** — Acknowledge others' work and ideas
- **Report issues** — If you witness harassment, report it to maintainers

### Unacceptable Behavior
- Harassment or discrimination based on protected characteristics
- Offensive language, personal attacks, or trolling
- Sharing others' private information without consent
- Any behavior that violates laws or regulations

---

## Getting Started

### 1. Fork the Repository
```bash
git clone https://github.com/your-username/zanaty-platform.git
cd zanaty-platform
```

### 2. Create a Feature Branch
```bash
git checkout -b feature/amazing-feature
# or for bug fixes:
git checkout -b fix/bug-description
```

### 3. Setup Development Environment
```bash
# Backend
cd backend
npm install
cp .env.example .env
npm run dev

# Frontend (new terminal)
cd frontend
npm install
npm run dev
```

### 4. Make Your Changes

Follow these guidelines:

**Code Style:**
- Use ES6+ syntax
- 2-space indentation
- Use meaningful variable names
- Add comments for complex logic
- Keep functions focused and small

**Component Structure (React):**
```jsx
// Import hooks first
import { useState, useEffect } from 'react';
// Then external imports
import { Button } from './UI';
// Then internal imports
import { useAuth } from '../contexts/AuthContext';

// Main component
export default function MyComponent() {
  const [state, setState] = useState(null);
  
  useEffect(() => {
    // Effects
  }, []);

  const handleAction = () => {
    // Handlers
  };

  return (
    <div className="component">
      {/* JSX */}
    </div>
  );
}
```

**Naming Conventions:**
- Components: `PascalCase` (MyComponent.jsx)
- Files: lowercase with dashes (my-component.jsx)
- Functions/variables: camelCase
- Constants: UPPER_SNAKE_CASE
- Folders: lowercase with dashes

**Database Changes:**
- Update schema in appropriate Model
- Add migrations comment in seed.js if applicable
- Document breaking changes

---

## Testing

### Before Submitting

```bash
# Format code
npm run format  # if available

# Run linter
npm run lint    # if available

# Test critical paths manually
# 1. User registration/login
# 2. Business creation
# 3. Listing creation
# 4. Order placement
# 5. Admin functions
```

### Test Accounts
Use the seeded test accounts to verify functionality:
- **Admin**: admin@zanaty.com / Admin@1234
- **Teacher**: sara@teacher.com / Teacher@123
- **Restaurant**: rest@zanaty.com / Owner@1234
- **Shop**: shop@zanaty.com / Owner@1234
- **Customer**: customer@zanaty.com / Customer@123

---

## Commit Messages

Write clear, descriptive commit messages:

```
feat: Add business verification badge
fix: Correct password validation regex
docs: Update deployment instructions
refactor: Extract common filter logic
style: Format code with prettier
chore: Update dependencies
```

**Format:** `type: description`

**Types:**
- `feat` — New feature
- `fix` — Bug fix
- `refactor` — Code refactoring
- `style` — Code style changes
- `docs` — Documentation updates
- `chore` — Build, dependencies, tooling
- `test` — Test additions/updates
- `perf` — Performance improvements

---

## Pull Request Process

### 1. Commit & Push
```bash
git add .
git commit -m "feat: Your feature description"
git push origin feature/amazing-feature
```

### 2. Create Pull Request
- **Title**: Clear, descriptive title
- **Description**: Explain what changed and why
- **Link issues**: Reference related issues (#123)
- **Screenshots**: For UI changes, include before/after

**PR Template:**
```markdown
## Description
Brief description of changes

## Related Issues
Closes #123

## Type of Change
- [ ] New feature
- [ ] Bug fix
- [ ] Breaking change
- [ ] Documentation update

## How to Test
1. Step 1
2. Step 2
3. Verify result

## Checklist
- [ ] Code follows project style
- [ ] No new console errors/warnings
- [ ] Comments added for complex logic
- [ ] Tests updated/added
- [ ] Documentation updated
- [ ] No breaking changes
```

### 3. Review & Feedback
- Respond to review comments promptly
- Request re-review after making changes
- Be open to suggestions and feedback

---

## Types of Contributions

### 🐛 Bug Reports
Found a bug? Create an issue with:
- **Title**: Clear description of the bug
- **Steps to reproduce**: Detailed steps
- **Expected behavior**: What should happen
- **Actual behavior**: What actually happened
- **Screenshots/logs**: If applicable
- **Environment**: OS, browser, versions

### ✨ Feature Requests
Have an idea? Create an issue with:
- **Description**: Clear explanation of the feature
- **Use case**: Why is this needed?
- **Proposed solution**: How should it work?
- **Alternative approaches**: Other possible solutions

### 📖 Documentation
Help improve docs by:
- Fixing typos and grammar
- Clarifying confusing sections
- Adding examples
- Updating outdated information

### 🎨 UI/UX Improvements
Suggest improvements to:
- Visual design
- User experience
- Accessibility (WCAG compliance)
- Performance

---

## Development Tips

### Useful Commands
```bash
# Backend
npm run dev        # Development server
npm run seed       # Seed demo data
npm start          # Production server

# Frontend
npm run dev        # Development server
npm run build      # Build for production
npm run preview    # Preview production build
npm run lint       # Run ESLint
npm run format     # Format with Prettier

# Full stack
docker-compose up  # Run entire stack
docker-compose down # Stop all services
```

### File Structure
```
zanaty-platform/
├── backend/
│   ├── src/
│   │   ├── models/      # Database schemas
│   │   ├── controllers/ # Business logic
│   │   ├── routes/      # API endpoints
│   │   ├── middleware/  # Express middleware
│   │   └── utils/       # Helper functions
│   ├── server.js        # Express app
│   └── package.json
│
└── frontend/
    └── src/
        ├── pages/       # Page components
        ├── components/  # Reusable components
        ├── contexts/    # State management
        ├── services/    # API clients
        ├── hooks/       # Custom React hooks
        └── index.css    # Global styles
```

### Common Issues

**Port already in use:**
```bash
# Kill process on port
kill -9 $(lsof -ti:5000)  # Backend
kill -9 $(lsof -ti:5173)  # Frontend
```

**MongoDB connection error:**
```bash
# Ensure MongoDB is running
mongod
# Or use MongoDB Atlas connection string in .env
```

**Build errors:**
```bash
# Clear cache and reinstall
rm -rf node_modules package-lock.json
npm install
npm run build
```

---

## Getting Help

- **Questions?** Create a Discussion on GitHub
- **Found an issue?** Search existing issues first
- **Need support?** Email: support@zanaty.com
- **Want to chat?** Join our Discord community (link in README)

---

## Recognition

Contributors will be recognized in:
- `CONTRIBUTORS.md` file
- GitHub contributors section
- Monthly contributor spotlights
- Documentation credits

---

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

## Thank You! 🙏

Your contributions help make Zanaty Platform better for everyone. We appreciate your time and effort!

