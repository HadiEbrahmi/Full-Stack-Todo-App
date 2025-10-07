const server = require("./app");
const connection = require("./database/connection");

connection();

server.listen(process.env.PORT, () => {
  console.log(`server is listening on port ${process.env.PORT}`);
});
