const express = require("express");
const todoController = require("../controller/todoController");
const authMiddleware = require("../middleware/auth");

const route = express.Router();

route.post("/", authMiddleware.protect, todoController.createTodo);
route.get("/", authMiddleware.protect, todoController.getAllTodo);
route.delete("/:id", authMiddleware.protect, todoController.deleteTodo);
route.patch("/:id", authMiddleware.protect, todoController.updateTodo);

module.exports = route;
