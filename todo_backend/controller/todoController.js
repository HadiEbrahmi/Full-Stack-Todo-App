const Todo = require("../model/todoSchema");
const User = require("../model/userSchema");

exports.createTodo = async (req, res, next) => {
  try {
    const userId = req.user._id;
    const { todoText, doDate, isDone } = req.body;

    const user = await User.findOne(userId);
    if (!user) {
      return res.status(400).json({
        status: "fail",
        message: "No user found",
      });
    }

    const newTodo = await Todo.create({
      user: userId,
      todoText,
      doDate: new Date(doDate),
      isDone,
    });
    res.status(201).json({
      status: "success",
      newTodo,
    });
  } catch (err) {
    res.status(404).json({
      status: "fail",
      message: err.message,
    });
  }
};

exports.getAllTodo = async (req, res, next) => {
  try {
    const todos = await Todo.find({ user: req.user._id }).populate(
      "user",
      "username"
    );
    res.status(200).json({
      status: "success",
      todos,
    });
  } catch (err) {
    res.status(404).json({
      status: "fail",
      message: err.message,
    });
  }
};

exports.deleteTodo = async (req, res, next) => {
  try {
    const todo = await Todo.findById(req.params.id);
    if (!todo) {
      return res.status(400).json({
        status: "fail",
        message: `Not Todo with that id: ${req.params.id}`,
      });
    }
    await Todo.deleteOne({ _id: req.params.id });
    res.status(200).json({
      status: "success",
      message: "Todo deleted",
    });
  } catch (err) {
    console.error("Error deleting todo:", err); // Log the error for debugging
    res.status(500).json({
      status: "error",
      message: "Something went wrong while deleting the todo.",
      error: err.message, // Optionally send error message in development
    });
  }
};

exports.updateTodo = async (req, res, next) => {
  try {
    const { todoText, doDate } = req.body;
    const updatedTodo = await Todo.findByIdAndUpdate(
      req.params.id,
      { todoText, doDate },
      { new: true, runValidator: true }
    );
    if (!updatedTodo) {
      return res.status(404).json({ message: "Todo not found" });
    }
    res.status(200).json({
      message: "Todo updated successfully",
      todo: updatedTodo,
    });
  } catch (error) {
    console.error("Update Error:", error);
    res.status(500).json({ message: "Server Error" });
  }
};
