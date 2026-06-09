import express from "express";

const app = express();
const port = Number(process.env.PORT) || 8080;

app.get("/health", (_req, res) => {
  res.json({
    status: "ok",
    service: "deepseek-v4cody",
    timestamp: new Date().toISOString(),
  });
});

app.get("/", (_req, res) => {
  res.json({
    message: "DEEPSEEK_V4CODY — DeepSeek V4 integration (placeholder)",
    health: "/health",
  });
});

app.listen(port, () => {
  console.log(`Listening on port ${port}`);
});
