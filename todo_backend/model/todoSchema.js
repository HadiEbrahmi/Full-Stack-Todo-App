const mongoose = require("mongoose");

const todoSchema = new mongoose.Schema({
  todoText: {
    type: String,
    required: true,
  },
  user: {
    type: mongoose.Types.ObjectId,
    ref: "User",
  },
  isDone: {
    type: Boolean,
    default: false,
  },
  doDate: {
    type: Date,
    default: Date.now,
    required: true,
  },
  createdAt: {
    type: Date,
    default: Date.now,
  },
});

const Todo = mongoose.model("Todo", todoSchema);
module.exports = Todo;
