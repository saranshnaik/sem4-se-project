# Alumni Connect Portal

A web-based **Alumni Connect Portal** developed as a Software Engineering project. The application provides a centralized platform for managing alumni-related information, events, and notifications.

## Features

- Alumni information management
- Alumni database integration
- Events section
- Notifications
- Post-login user interface
- Responsive web interface
- Structured frontend using Next.js
- Tailwind CSS-based styling

## Technologies Used

- **Next.js**
- **JavaScript**
- **HTML**
- **CSS**
- **Tailwind CSS**
- **MySQL**

## Project Structure

```text
Alumni-Connect-Portal/
├── Documentation/
├── public/
│   └── media/
├── src/
├── .env
├── .gitignore
├── README.md
├── afterlogin.html
├── alumni_database.sql
├── events.html
├── homepage.html
├── notification.html
├── jsconfig.json
├── package.json
├── postcss.config.js
├── tailwind.config.js
└── test.js
```

## Database

The project includes an SQL database file:

```text
alumni_database.sql
```

This file contains the database structure and data used by the application.

## How to Run

Clone the repository:

```bash
git clone <repository-url>
cd alumni-connect-portal
```

Install the required dependencies:

```bash
npm install
```

Configure the required environment variables in the .env file.

Start the development server:

```bash
npm run dev
```

Open the local development URL shown in the terminal.

## Documentation

The Documentation/ directory contains project-related documentation and design materials.

## Note

The repository contains some older HTML files and development/testing files from earlier stages of the project. The project was later transitioned toward Next.js.
Files that are not required for running the current application can generally be ignored.

PS: I know .env files are not supposed to be committed, this is just an example env file with the actual secret keys redacted. I realized later that the name could've been more explanatory like `.env.example` etc.

## Author

**Saransh**

## Purpose

This project was developed as an assignment submission for the course CS204 (Software Engineering) to create a centralized platform for alumni-related information, communication, events, and notifications, and to demonstrate essential Software Engineering practices (as can be seen in the `Documentation/` folder).
