# Connectly

Connectly is a social media web application where users can create profiles, publish posts, interact with other users, follow accounts, and browse a chronological feed.

## Features

The initial release (MVP) includes:

- **Authentication:** registration, login, logout, password hashing, JWT authentication, and protected API routes.
- **User profiles:** view and edit profiles, add a bio, upload or remove a profile picture, and view other users' profiles and posts.
- **Posts:** create posts with captions and images, and edit or delete posts owned by the authenticated user.
- **Engagement:** like/unlike posts and add comments.
- **Follow system:** follow and unfollow users.
- **Home feed:** display posts from followed users in reverse chronological order.
- **Search:** search for users, posts, and hashtags.
- **Notifications:** notify users about likes on their posts, new followers, and comments on their posts.
- **Saved posts:** save posts, view saved posts, and remove posts from the saved list. Saved posts are private to the user who saved them.

### Out of scope for the initial release

- Infinite scrolling and pagination.
- Dark mode.
- Advanced hashtag features beyond basic hashtag search.
- Image optimization beyond the initial upload and storage flow.
- Real-time notifications.

Saved Posts is included in the MVP, although it appeared in the original Post-MVP list.

## Technology stack

| Layer | Technology | Responsibility |
|---|---|---|
| Frontend | React, JavaScript, HTML, CSS | User interface and client-side interactions |
| Frontend tooling | Vite | Development server and build tooling |
| Backend | Node.js, Express | REST API and application logic |
| Database | MySQL, `mysql2` | Relational data storage and SQL queries |
| Authentication | `jsonwebtoken`, `bcrypt` | JWT creation/verification and password hashing |
| Cookies | Express cookie methods, `cookie-parser` | Set, read, and clear the authentication cookie |
| Request handling | `cors`, `dotenv`, `multer` | Cross-origin configuration, environment variables, and multipart uploads |
| Image storage | Cloudinary | Profile image storage and delivery |

## Architecture

```text
React client
    |  HTTP requests (credentials included)
    v
Node.js / Express REST API
    |                      \
    | SQL queries           \ image upload and deletion
    v                        v
MySQL                   Cloudinary
```

The backend is organized into routes, middleware, controllers, services, configuration, and utility modules. Routes map URLs to handlers; middleware handles concerns such as authentication and uploads; controllers handle HTTP requests and responses; services contain database and application operations.

## Authentication

Connectly uses JWT authentication through an **HttpOnly cookie**:

1. The backend validates login credentials and compares the submitted password with the stored bcrypt hash.
2. On successful login, the backend signs a JWT and sets it in the `connectly_token` HttpOnly cookie.
3. The JWT is not returned in the JSON response and is not stored in browser `localStorage`.
4. The browser sends the cookie with eligible credentialed API requests.
5. Authentication middleware verifies the JWT and sets `req.user.userId` for protected handlers.
6. Logout clears the authentication cookie.

For cross-origin development, the API must allow the exact frontend origin with credentialed CORS, and frontend requests must use `credentials: "include"` (or Axios `withCredentials: true`). Credentialed CORS must not use a wildcard origin.

Before production, use HTTPS, secure cookies, protected environment secrets, and appropriate CSRF protection for state-changing requests. CORS and `SameSite` settings alone are not a complete CSRF defence.

## Data model

The planned relational schema uses these tables:

| Table | Purpose |
|---|---|
| `users` | Account credentials and profile details |
| `posts` | Posts created by users |
| `likes` | User-to-post like relationships |
| `comments` | Comments on posts |
| `followers` | Follow relationships between users |
| `hashtags` | Unique hashtag terms |
| `post_hashtags` | Post-to-hashtag relationships |
| `notifications` | Like, follow, and comment notifications |
| `saved_posts` | User-to-post saved relationships |

Important constraints include unique email and username values, unique user/post pairs for likes and saved posts, unique follower/following pairs, and prevention of self-following. Foreign keys maintain relationships between records. Schema changes should be recorded as SQL migrations and applied to the target database.

## API overview

The API is versioned under `/api/v1`.

| Method | Endpoint | Access | Purpose |
|---|---|---|---|
| `POST` | `/auth/register` | Public | Register an account |
| `POST` | `/auth/login` | Public | Authenticate and set the JWT cookie |
| `POST` | `/auth/logout` | Public | Clear the authentication cookie |
| `GET` | `/users/me` | Authenticated | Get the current user's profile |
| `GET` | `/users/:username` | Public | Get a public profile |
| `PATCH` | `/users/me` | Authenticated | Update the current user's profile |
| `POST` | `/users/me/profile-picture` | Authenticated | Upload or replace a profile picture (`multipart/form-data`, field `profileImage`) |
| `DELETE` | `/users/me/profile-picture` | Authenticated | Remove the profile picture |

The remaining MVP endpoints for posts, likes, comments, follows, feed, search, notifications, and saved posts are added as those features are implemented. The route table above describes the authentication and profile API contract; check the source code for the current implementation state.

## Repository structure

The repository contains the frontend and backend in one project:

```text
connectly/
├── README.md
├── .gitignore
├── client/
│   ├── public/
│   ├── src/
│   └── package.json
└── server/
    ├── database/
    │   └── migrations/
    ├── src/
    │   ├── config/
    │   ├── controllers/
    │   ├── middleware/
    │   ├── routes/
    │   ├── services/
    │   ├── utils/
    │   ├── app.js
    │   └── server.js
    ├── .env.example
    └── package.json
```

The structure is representative; feature-specific files are added as development progresses. The root `.gitignore` should exclude `node_modules`, local `.env` files, build output, and logs while allowing `.env.example` to be committed.

## Getting started

### Prerequisites

- Node.js and npm
- MySQL Server
- A Cloudinary account for profile image storage

### 1. Clone the repository

```bash
git clone <REPOSITORY_URL>
cd connectly
```

### 2. Install dependencies

In one terminal:

```bash
cd server
npm install
```

In another terminal, from the repository root:

```bash
cd client
npm install
```

### 3. Configure the backend

From `server/`, copy the environment template:

```bash
cp .env.example .env
```

Set the values in `server/.env` for your local MySQL instance, JWT signing secret, frontend origin, and Cloudinary account. Do not commit this file.

### 4. Configure MySQL

Create the database if it does not already exist:

```sql
CREATE DATABASE connectly_db;
```

Apply the SQL schema or migration files in the repository, then verify that the required tables exist:

```sql
USE connectly_db;
SHOW TABLES;
```

### 5. Configure the frontend

For the Vite client, create `client/.env.local`:

```env
VITE_API_BASE_URL=http://localhost:5000/api/v1
```

Restart the frontend development server after changing environment variables.

### 6. Run the applications

Backend terminal:

```bash
cd server
npm run dev
```

Frontend terminal:

```bash
cd client
npm run dev
```

Use the frontend URL printed by Vite and make sure it matches `CLIENT_URL` in the backend environment.

## Environment variables

### Backend (`server/.env`)

| Variable | Description |
|---|---|
| `PORT` | Express server port (for example, `5000`) |
| `NODE_ENV` | Runtime environment (`development` or `production`) |
| `CLIENT_URL` | Exact frontend origin allowed by CORS |
| `DB_HOST` | MySQL host |
| `DB_PORT` | MySQL port |
| `DB_USER` | MySQL username |
| `DB_PASSWORD` | MySQL password |
| `DB_NAME` | Database name, typically `connectly_db` |
| `JWT_SECRET` | Secret used to sign and verify JWTs |
| `JWT_EXPIRES_IN` | JWT lifetime; keep it aligned with the cookie lifetime |
| `CLOUDINARY_CLOUD_NAME` | Cloudinary cloud name |
| `CLOUDINARY_API_KEY` | Cloudinary API key |
| `CLOUDINARY_API_SECRET` | Cloudinary API secret; backend only |

### Frontend (`client/.env.local`)

| Variable | Description |
|---|---|
| `VITE_API_BASE_URL` | Base URL of the versioned backend API |

Never put database credentials, `JWT_SECRET`, or the Cloudinary API secret in frontend environment variables. Only placeholder values belong in `.env.example`.

## Development status

Development is organized into feature phases:

| Phase | Area | Status |
|---|---|---|
| 1 | Project setup | Completed |
| 2 | Database design | Initial schema designed |
| 3 | Backend foundation | Completed |
| 4 | Authentication | Implemented using JWT HttpOnly cookies |
| 5 | User profiles | Current development phase |
| 6 onward | Posts, engagement, follows, feed, search, notifications, and saved posts | Planned |

Update this section as features are completed and tested. The source code and migrations are the definitive record of what is currently implemented.
