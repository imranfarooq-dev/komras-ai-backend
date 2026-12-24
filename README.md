# Komras AI – Backend

[![CI](https://github.com/imranfarooq-dev/komras-ai-backend/actions/workflows/ci.yml/badge.svg)](https://github.com/imranfarooq-dev/komras-ai-backend/actions/workflows/ci.yml)

This is the backend server for **Komras AI**, an online Learning Management System (LMS) built using Node.js, Express, TypeScript, and PostgreSQL.

## 🚀 Features

- User registration and login (students, teachers, admins)
- Online quiz creation and submission
- Auto and manual result evaluation
- Exporting reports and submissions in CSV
- Real-time communication support (optional)
- RESTful APIs for frontend integration

## 🔧 Tech Stack

- Node.js + Express.js
- TypeScript
- PostgreSQL
- JWT for authentication
- CSV export utilities

## ⚙️ Getting Started

1. **Clone the repo**  
   `git clone https://github.com/Imranf620/komras-ai-backend.git`

2. **Install dependencies**  
   `npm install`

3. **Configure environment**  
   Create a `.env` file and add:
   ```env
   PORT=3000
   DATABASE_URL=your_postgres_url
   JWT_SECRET=your_jwt_secret
