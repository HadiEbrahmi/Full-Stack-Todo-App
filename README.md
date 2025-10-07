📝 Todo App

A Full-Stack Todo Application built with Flutter for the frontend and Node.js (Express) for the backend.
This app allows users to manage their daily tasks efficiently — creating, updating, marking as completed, and deleting todos — all through a smooth, responsive interface powered by Flutter and a robust RESTful API built with Node.js.





🚀 Features

✨ Add, edit, delete todos

✅ Mark tasks as completed or pending

☁️ Sync tasks with backend (Node.js + MongoDB)

📱 Beautiful Flutter UI

⚡ Fast and responsive API

🔒 Secure backend with environment-based configuration









🧩 Tech Stack
Frontend (Client)

Flutter — Cross-platform mobile framework

Dart — Programming language for Flutter

HTTP package — For API integration

Backend (Server)

Node.js — JavaScript runtime

Express.js — Web framework for building APIs

MongoDB — Database for storing todos

Mongoose — ODM for MongoDB

dotenv — For environment variables







⚙️ Installation & Setup

1️⃣ Clone the Repository
git clone https://github.com/HadiEbrahmi/Full-Stack-Todo-App.git
cd todo-app

2️⃣ Backend Setup
cd server
npm install


Create a .env file inside the server folder:

PORT=5000
MONGO_URI=your_mongodb_connection_string


Then run:

npm start

3️⃣ Frontend Setup
cd ../client
flutter pub get
flutter run

🌐 API Endpoints
Method	Endpoint	Description
GET	/api/todos	Get all todos
POST	/api/todos	Create a new todo
PUT	/api/todos/:id	Update a todo
DELETE	/api/todos/:id	Delete a todo