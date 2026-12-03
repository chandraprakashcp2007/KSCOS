# KSCOS WEB TARGET DEPLOYMENT GUIDE

**Bundle Location:** `build/web/`  
**Target Platform:** Flutter Web (Desktop, Tablet, Mobile Web)  

---

## 1. Web Compilation Instructions

### Build Web Distribution Bundle
```bash
flutter build web
```
**Output:** `build/web/` containing `index.html`, `main.dart.js`, assets, and manifest files.

---

## 2. Direct Web Portal Route Access
The GoRouter path configuration supports direct URL bookmarking and web navigation:
- **Student Login:** `https://your-domain.com/#/login/student`
- **Owner Login:** `https://your-domain.com/#/login/owner`
- **Employee Login:** `https://your-domain.com/#/login/employee`
- **Delivery Login:** `https://your-domain.com/#/login/delivery`
- **Admin Login:** `https://your-domain.com/#/login/admin`
- **Student Home:** `https://your-domain.com/#/student`
- **Xerox Wizard:** `https://your-domain.com/#/xerox-wizard`
- **Admin Dashboard:** `https://your-domain.com/#/admin`

---

## 3. Web Hosting Instructions (Firebase Hosting / Vercel / Netlify)
To deploy the `build/web/` directory to static hosting:
```bash
# Firebase Hosting Example
firebase deploy --only hosting
```
