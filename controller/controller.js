// Host a local server using the port from environment.
const express = require("express");
const dotenv = require("dotenv");
dotenv.config();

const app = express();
const port = Number.parseInt(process.env.PORT, 10) || 3000;
const targetPort = Number.parseInt(process.env.TARGET_PORT, 10) || 8080;
const host = "127.0.0.1";

app.get("/", (_req, res) => {
  res.send("Controller Server is running");
});

app.get("/health", async (_req, res) => {
  try {
    const targetUrl = `http://${host}:${targetPort}/healthz`;
    const response = await fetch(targetUrl);

    if(!response.ok) {
      throw new Error(`Health check failed with status ${response.status}`);
    }

    const data = await response.json();
    res.status(200).json({
      status: "ok",
      message: "Health check passed",
      targetServer: targetUrl,
      targetStatus: data,
      timestamp: new Date().toISOString(),
    });
  } catch (error) {
    console.error("Health check error:", error);
    res.status(500).json({
      status: "error",
      message: "Health check failed",
      error: error.message,
      timestamp: new Date().toISOString(),
    });
  }
});

const server = app.listen(port, host, () => {
  console.log(`Server listening at http://${host}:${port}`);
});

server.on("error", (error) => {
  console.error("Server error:", error);
  process.exit(1);
});
