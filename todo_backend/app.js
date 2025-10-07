const express = require("express");
const cors = require("cors");
const { config } = require("dotenv");
const userRoutes = require("./routes/userRoutes");
const todoRoutes = require("./routes/todoRoutes");
const app = express();
config({ path: "./config.env" });

app.use(cors());

app.use(express.json());
app.use(express.urlencoded());

app.use("/api/users", userRoutes);
app.use("/api/todo", todoRoutes);

module.exports = app;
