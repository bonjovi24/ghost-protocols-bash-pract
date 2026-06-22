// Host a local server using the port from environment.
const express = require("express");
const dotenv = require("dotenv");
dotenv.config();

const app = express();
const port = Number.parseInt(process.env.PORT, 10) || 3000;
const host = process.env.HOST || "127.0.0.1";

app.get("/", (_req, res) => {
  res.send("Server is running");
});

app.get("/healthz", (_req, res) => {
  res.status(200).json({
    status: "ok",
    message: "Health check passed",
    uptime: process.uptime(),
    timestamp: new Date().toISOString(),
  });
});

const server = app.listen(port, host, () => {
  console.log(`Server listening at http://${host}:${port}`);
});

server.on("error", (error) => {
  console.error("Server error:", error);
  process.exit(1);
});
