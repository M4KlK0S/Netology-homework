-- Типы подразделений
CREATE TABLE department_types (
    id        SERIAL PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE
);

-- Филиалы
CREATE TABLE branches (
    id      SERIAL PRIMARY KEY,
    address TEXT NOT NULL UNIQUE
);

-- Должности
CREATE TABLE positions (
    id    SERIAL PRIMARY KEY,
    title VARCHAR(150) NOT NULL UNIQUE
);

-- Проекты
CREATE TABLE projects (
    id           SERIAL PRIMARY KEY,
    project_name VARCHAR(255) NOT NULL UNIQUE
);

-- Структурные подразделения
CREATE TABLE departments (
    id              SERIAL PRIMARY KEY,
    department_name VARCHAR(255) NOT NULL UNIQUE,
    type_id         INT NOT NULL REFERENCES department_types(id)
);

-- Сотрудники
CREATE TABLE employees (
    id            SERIAL PRIMARY KEY,
    full_name     VARCHAR(255) NOT NULL,
    salary        NUMERIC(10,2) CHECK (salary >= 0),
    hire_date     DATE NOT NULL,
    position_id   INT REFERENCES positions(id),
    department_id INT REFERENCES departments(id),
    branch_id     INT REFERENCES branches(id)
);

-- Связь сотрудников и проектов (многие-ко-многим)
CREATE TABLE employee_projects (
    employee_id INT NOT NULL REFERENCES employees(id) ON DELETE CASCADE,
    project_id  INT NOT NULL REFERENCES projects(id)  ON DELETE CASCADE,
    PRIMARY KEY (employee_id, project_id)
);
```
