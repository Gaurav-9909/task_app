# 🧩 Flutter Task Manager App

A clean and lightweight **Task Management App** built with **Flutter**, **Riverpod**, and **Sqflite**.

This app demonstrates a simple yet production-ready architecture for managing tasks locally, with reactive state updates, filtering, and offline persistence.

---

## 🚀 Features

- ✅ **Create, edit, delete, and complete tasks**
- 🗓️ **Add due date, priority, status (todo/in-progress/done)**
- 🏷️ **Add tags** and search globally by tags or title
- 🔍 **Global Search** across all tasks
- 🔄 **Sort** tasks by due date or priority
- 🎯 **Filter** tasks by status
- 💾 **Offline persistence** with local SQLite database
- ⚡ **State management** with Riverpod
- 🧱 **Clean, maintainable layered architecture**

---

## 🧠 Architecture Overview

The app follows a **Clean MVVM + Repository architecture**:

lib/
├── db/ # Database access layer 
│ ├── app_database.dart
│ ├── task_dao.dart
│
├── models/ # Data models
│ ├── task.dart
│ └── task_list.dart
│
├── repository/ # Repository layer
│ └── task_repository.dart
│
├── providers/ # Riverpod providers
│ ├── task_provider.dart
│ └── search_provider.dart
│
├── ui/ # User Interface
│ ├── screens/
│ │ ├── tasks_screen.dart
│ │ ├── task_editor_screen.dart
│ │ └── search_screen.dart
│ └── widgets/
│ └── task_tile.dart
│
├── app.dart # Root app and routes
└── main.dart # Entry point



### 🧩 Architecture Layers

| Layer | Responsibility | Example |
|--------|----------------|----------|
| **DB (DAO)** | Direct SQLite access | `TaskDao` |
| **Repository** | Business logic, connects DB & models | `TaskRepository` |
| **Provider** | Reactive state management | `TasksNotifier`, `TaskFilter` |
| **UI** | Screens, inputs, widgets | `TasksScreen`, `TaskEditorScreen` |

---



## 🧩 App Flow Example

When you create a new task:

1. **TaskEditorScreen** → calls → `TasksNotifier.add()`
2. **TasksNotifier** → uses → `TaskRepository.create()`
3. **TaskRepository** → uses → `TaskDao.insert()`
4. **TaskDao** → writes data to SQLite
5. Riverpod updates → UI refreshes automatically 🎉

---

## 🧪 Run the Project

