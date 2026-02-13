## Databases

1. Database is way to persist the data even if the application
closes.
2. Any kind of structured storage can be called as database.
3. When we talk about the database in backend engineering, it means disk-based (HDD, SSD) database.
4. Disk-based databases are cheap as compared to RAM and Cache.
5. RAM is very fast as compared to disk-based data storage but the problem is that RAM is very costly.
6. DBMS is software that allows us to store the data and perform the CRUD operations on it.
7. DBMS -> data organization + CRUD + integrity (Accuracy + validity + security).
8. Why not text-files -> DBMS -> helps in -> parsing the data(parsing is error prone) + structured data + concurrency
9. Relational -> (talbes,rows,columns, foreign key relationship for mutliple tables, predefined schema -> data integrity, SQL) -> postgreSql -> CRM i.e. customer rel. mang.
10. Non-Relational -> (collection -> document (diff structure)) -> mongodb -> CMS i.e. content mang. sys. -> when you don't know the type of data that you want to store -> lack of strong constraint (data integrity has to be ensured at the application level)


## PostgreSQL

1. open-source
2. sql standards -> migration is easy -> mysql,sqlite
3. Extensive -> lot of features
4. Realibility + Scalability
5. JSON support


![alt text](image.png)

6. Accuracy -> DECIMAL, otherwise FLOAT -> faster
7. Choose TEXT as compared to VARCHAR.
8. JSONB offers performance advantage as compared to JSON text-based.

## MIGRATIONS
- keeping track of database changes
- rollback

Here is a **clear, backend-focused explanation** of database migration in terms of **PostgreSQL**, written in a way that matches your development background (you’re working with Rails, Node, Kubernetes, etc.).

---

# 1. What is Database Migration?

A **database migration** is a version-controlled change to your database schema.

Instead of manually running SQL in production like:

```sql
ALTER TABLE users ADD COLUMN phone VARCHAR(15);
```

we create a **migration file** that contains this change and commit it to Git.

This ensures:

* All developers have the same schema
* Production matches development
* Changes are trackable
* Schema evolution is controlled

In PostgreSQL, migrations ultimately execute SQL statements like:

```sql
CREATE TABLE
ALTER TABLE
DROP TABLE
CREATE INDEX
ADD CONSTRAINT
```

---

# 2. Why Migration is Needed (Very Important)

Without migrations:

* Different developers will have different schemas
* Production may break due to missing columns
* No rollback mechanism
* No schema history
* Manual SQL execution errors

With migrations:

* Schema becomes version-controlled
* Easy rollback
* Easy deployment
* CI/CD compatible
* Reproducible database state

In PostgreSQL projects, especially production systems, migrations are essential.

---

# 3. How Migration Works Internally (PostgreSQL)

Every migration tool (Rails, Sequelize, Prisma, Knex, etc.) creates a table like:

```sql
schema_migrations
```

or

```sql
migrations
```

This table stores:

* Migration version
* Timestamp
* Applied status

Example:

```sql
SELECT * FROM schema_migrations;
```

Output:

```
20250212123045
20250213111520
```

This means those migrations have already been applied.

---

# 4. Up Migration

Up migration means:

Apply the changes to move the database forward.

Example migration file:

```sql
-- 20250212123045_create_users.sql

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

This is the UP direction.

In frameworks like Rails:

```ruby
def up
  create_table :users do |t|
    t.string :name
    t.string :email
    t.timestamps
  end
end
```

In Node (Knex):

```js
exports.up = function(knex) {
  return knex.schema.createTable('users', function(table) {
    table.increments('id').primary();
    table.string('name');
    table.string('email').unique();
    table.timestamps(true, true);
  });
};
```

Running:

```
rails db:migrate
```

or

```
npx knex migrate:latest
```

executes the UP migration.

---

# 5. Down Migration

Down migration means:

Rollback the changes.

It reverses what UP did.

Example:

```sql
DROP TABLE users;
```

Rails:

```ruby
def down
  drop_table :users
end
```

Knex:

```js
exports.down = function(knex) {
  return knex.schema.dropTable('users');
};
```

Running:

```
rails db:rollback
```

or

```
npx knex migrate:rollback
```

executes the DOWN migration.

---

# 6. Migration File Convention

Migration files follow strict naming conventions.

Common pattern:

```
TIMESTAMP_description.sql
```

Example:

```
20250212123045_create_users.sql
20250213111520_add_phone_to_users.sql
```

Why timestamp?

Because migrations must run in order.

PostgreSQL executes them sequentially based on filename sorting.

---

## Convention Breakdown

Format:

```
YYYYMMDDHHMMSS_action_description
```

Example:

```
20260213104530_add_index_to_users_email.sql
```

Meaning:

* 2026 Feb 13
* 10:45:30 AM
* Action: add index
* Target: users table email column

---

# 7. Types of Migrations in PostgreSQL

## 1. Create Table

```sql
CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    price NUMERIC(10,2) NOT NULL
);
```

## 2. Add Column

```sql
ALTER TABLE users
ADD COLUMN phone VARCHAR(15);
```

## 3. Remove Column

```sql
ALTER TABLE users
DROP COLUMN phone;
```

## 4. Add Index

```sql
CREATE INDEX idx_users_email ON users(email);
```

## 5. Add Foreign Key

```sql
ALTER TABLE orders
ADD CONSTRAINT fk_user
FOREIGN KEY (user_id)
REFERENCES users(id)
ON DELETE CASCADE;
```

---

# 8. Real Production Example

Imagine you deployed an app and forgot to add index on email.

Without migration:
You manually run SQL on production.
Other developers don't know.
Disaster happens later.

With migration:

Create:

```
20260213105000_add_index_to_users_email.sql
```

UP:

```sql
CREATE INDEX idx_users_email ON users(email);
```

DOWN:

```sql
DROP INDEX idx_users_email;
```

Commit.
Deploy.
Run migration.
Safe and consistent.

---

# 9. Best Practices (PostgreSQL Specific)

1. Never edit an already-run migration.
2. Always create a new migration.
3. Keep migrations atomic.
4. Use transactions if possible.
5. Avoid destructive operations in production.
6. Test rollback.
7. Add indexes for foreign keys.
8. Use NOT NULL with defaults carefully (can lock table).

---

# 10. Migration vs Schema Dump

Two approaches:

1. Migrations-based (incremental changes)
2. Schema dump (complete structure snapshot)

PostgreSQL supports:

```
pg_dump --schema-only
```

But migration-based approach is preferred in production systems.

---

# 11. What Happens During Deployment

Typical CI/CD flow:

1. Code deployed
2. App starts
3. Migration command runs
4. PostgreSQL schema updated
5. App starts using new schema

In Kubernetes (like your setup), usually:

* Migration runs in init container
* Or separate migration job
* Then main container starts

---

# 12. Summary

Database Migration in PostgreSQL means:

Controlled, versioned, reversible changes to database schema.

Up Migration:
Moves schema forward.

Down Migration:
Reverts schema backward.

Migration Files:
Timestamp-based naming.
Executed in order.
Tracked in schema_migrations table.

Need:
Consistency, rollback, version control, production safety.

---



## DATABASE DESIGN
