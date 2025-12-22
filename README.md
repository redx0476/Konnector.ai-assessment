# Konnector.ai

School management system with role-based access control and REST API.

## Ruby version

* Ruby 3.2+
* Rails 8.0+

## System dependencies

* PostgreSQL 14+
* Node.js 18+

## Configuration

Update `config/database.yml` with your PostgreSQL credentials:

```yaml
username: postgres
password: your_password
host: localhost
```

## Database creation

```bash
rails db:create
```

## Database initialization

```bash
rails db:migrate
rails db:seed
```

## How to run the application

```bash
bin/dev
```

Visit: http://localhost:3000

## Default credentials

**Admin:** admin@konnector.ai / password123  
**School Admin:** admin@techacademy.com / password123  
**Student:** student1@example.com / password123

## API Endpoints

Include email in header: `X-User-Email: user@example.com`

### Schools
```bash
GET    /api/v1/schools           # List all (Admin)
GET    /api/v1/schools/:id       # Show
POST   /api/v1/schools           # Create (Admin)
PATCH  /api/v1/schools/:id       # Update (School Admin)
DELETE /api/v1/schools/:id       # Delete (Admin)
```

### Courses
```bash
GET    /api/v1/courses           # List all
GET    /api/v1/courses/:id       # Show
POST   /api/v1/courses           # Create (School Admin)
PATCH  /api/v1/courses/:id       # Update (School Admin)
DELETE /api/v1/courses/:id       # Delete (School Admin)
```

### Batches
```bash
GET    /api/v1/batches           # List all
GET    /api/v1/batches/:id       # Show
GET    /api/v1/batches/:id/students  # List students (Approved students only)
POST   /api/v1/batches           # Create (School Admin)
PATCH  /api/v1/batches/:id       # Update (School Admin)
DELETE /api/v1/batches/:id       # Delete (School Admin)
```

### Enrollments
```bash
GET    /api/v1/enrollments       # List (filtered by role)
GET    /api/v1/enrollments/:id   # Show
POST   /api/v1/enrollments       # Request enrollment (Student)
PATCH  /api/v1/enrollments/:id/approve        # Approve (School Admin)
PATCH  /api/v1/enrollments/:id/deny           # Deny (School Admin)
PATCH  /api/v1/enrollments/:id/update_progress  # Update progress (Student)
```

### Example Requests
```bash
# List schools
curl http://localhost:3000/api/v1/schools \
  -H "X-User-Email: admin@konnector.ai"

# Request enrollment
curl -X POST http://localhost:3000/api/v1/enrollments \
  -H "Content-Type: application/json" \
  -H "X-User-Email: student1@example.com" \
  -d '{"enrollment": {"batch_id": 1}}'

# Approve enrollment
curl -X PATCH http://localhost:3000/api/v1/enrollments/1/approve \
  -H "X-User-Email: admin@techacademy.com"

# Update progress
curl -X PATCH http://localhost:3000/api/v1/enrollments/1/update_progress \
  -H "Content-Type: application/json" \
  -H "X-User-Email: student1@example.com" \
  -d '{"progress": 75}'
```

## Features

* Admin: Manage schools and users
* School Admin: Manage courses, batches, enrollments
* Student: Browse courses, request enrollment, track progress
* REST API with JSON responses