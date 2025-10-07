const express = require("express");
const userController = require("../controller/userController");

const route = express.Router();

route.post("/signup", userController.register);
route.post("/login", userController.login);

module.exports = route;
