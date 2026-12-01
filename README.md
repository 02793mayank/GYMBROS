# gymBro (Local Host)

A self-hosted gym and workout tracker running directly on your laptop using Node.js.

## 🚀 Quick Start

To launch the application at any time:
- **Option 1 (One-Click):** Double-click [`start-gymBro.bat`](start-gymBro.bat)
- **Option 2 (Manual):**
  - Start Backend: `cd api && node --env-file=..\.env server.js`
  - Start Frontend: `cd frontend && npm run dev -- --port 5173`

Then open **[http://localhost:5173](http://localhost:5173)** in your browser.

## 📁 Repository Structure

- [`api/`](api/) — Backend API server (passkeys, session management, workout data storage).
- [`frontend/`](frontend/) — React + Vite web application with responsive UI, charts, and rest timers.
- [`catalogue/media/`](catalogue/media/) — 1,300+ animated exercise demonstrations and still pictures.
- [`data/`](data/) — Your local database (`db.json`), users, and saved workouts. *(Backup this folder to preserve data)*.
- [`.env`](.env) — Local configuration (`PORT=3000`, `ORIGIN=http://localhost:5173`).
- [`start-gymBro.bat`](start-gymBro.bat) — 1-click Windows launcher.

## ⚙️ Features & Settings

- **Access URL:** [http://localhost:5173](http://localhost:5173)
- **Authentication:** Supports Passkeys (Windows Hello, Touch ID, PIN) on `localhost` and username/password sign-in.
- **Admin Privileges:** The first registered account automatically has administrative access in Settings.
- **Data Persistence:** All workouts, routines, and user information are stored safely in `./data/`.
