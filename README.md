# Second Task — Flutter Social Feed App

A simple social feed application built with Flutter and Dart. This project demonstrates REST API integration, state management, navigation, data passing between widgets, and local data persistence.

## Features

- **Social Feed:** Fetch and display posts from a REST API.
- **User Information:** Fetch user details and display post authors.
- **Post Details:** Navigate to a separate screen to view post details.
- **Like Posts:** Like and unlike posts.
- **Persistent Likes:** Save liked posts locally using SharedPreferences.
- **Edit Post Title:** Update a post title using the PATCH request.
- **Delete Posts:** Delete posts using the DELETE request and remember deleted post IDs locally.
- **Comments:** Fetch existing comments and submit new comments.
- **Reusable Widgets:** Use a reusable PostCard widget to display posts.

## Technologies Used

- Flutter
- Dart
- REST API
- HTTP package
- JSONPlaceholder API
- SharedPreferences
- Material Design

## API Integration

This project uses [JSONPlaceholder](https://jsonplaceholder.typicode.com/) as a sample REST API.

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/posts` | Fetch all posts |
| GET | `/users` | Fetch user information |
| GET | `/posts/{id}/comments` | Fetch comments for a post |
| POST | `/comments` | Submit a comment |
| PUT | `/posts/{id}` | Update a complete post (service method implemented; UI integration pending) |
| PATCH | `/posts/{id}` | Update a post title |
| DELETE | `/posts/{id}` | Delete a post |

**Note:** JSONPlaceholder is a testing API. POST, PUT, PATCH, and DELETE requests simulate server operations. Changes are not permanently saved on the server.

## Local Storage

SharedPreferences is used to persist liked and deleted post IDs locally.

- Liked posts remain liked after restarting the application.
- Deleted posts remain hidden after restarting the application.
- These records are stored on the device, not on the API server.
- Clearing application data can remove these locally stored records.


## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- An emulator or physical device

### Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/subodhtimalsina/second_task.git
   ```

2. Navigate to the project directory:

   ```bash
   cd second_task
   ```

3. Install dependencies:

   ```bash
   flutter pub get
   ```

4. Run the application:

   ```bash
   flutter run
   ```

## Learning Objectives

This project was developed to practice:

- Flutter widgets and application structure
- Stateful and stateless widgets
- `setState()` and `initState()`
- Passing data between widgets
- Navigation and routing
- REST API integration and JSON parsing
- GET, POST, PUT, PATCH, and DELETE requests
- Local data persistence with SharedPreferences
- Reusable widgets and state management

## Future Improvements

- Complete PUT request integration in the UI.
- Introduce a dedicated state management solution such as Provider or Riverpod.
- Improve UI design and responsiveness.
- Add authentication and more social networking features.

---

**Project:** Flutter Social Feed App  
**Status:** In Development