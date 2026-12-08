import express, { Request, Response, NextFunction } from "express";
import cors from "cors";
import helmet from "helmet";
import { env } from "./config/env";
import { connectDB } from "./config/db";
import authRoutes from "./routes/authRoutes";
import userRoutes from "./routes/userRoutes";
import eventRoutes from "./routes/eventRoutes";
import guestRoutes from "./routes/guestRoutes";
import uploadRoutes from "./routes/uploadRoutes";
import { errorHandler } from "./middlewares/errorHandler";
import { sendResponse } from "./utils/apiResponse";

const app = express();

// Trust Vercel / reverse proxy headers for accurate rate-limiting IP
app.set("trust proxy", 1);

// ─── Global Middleware ─────────────────────────────────────────────────
app.use(helmet());

const allowedOrigins = env.CORS_ORIGINS.split(",")
  .map((o) => o.trim())
  .filter(Boolean);

app.use(
  cors({
    origin: (origin, callback) => {
      // Allow non-browser clients (Android/mobile/curl) and wildcard config
      if (!origin || allowedOrigins.includes("*") || allowedOrigins.includes(origin)) {
        callback(null, true);
        return;
      }
      callback(new Error("Not allowed by CORS"));
    },
    methods: ["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"],
    allowedHeaders: ["Content-Type", "Authorization"],
  })
);

app.use(express.json({ limit: "1mb" }));
app.use(express.urlencoded({ extended: true, limit: "1mb" }));

// ─── Health Check ──────────────────────────────────────────────────────
app.get("/api/health", (_req, res) => {
  res.json({ status: "ok", timestamp: new Date().toISOString() });
});

// ─── Ensure DB Connected for Serverless Invocations ────────────────────
app.use("/api", async (_req: Request, _res: Response, next: NextFunction) => {
  try {
    await connectDB();
    next();
  } catch (error) {
    next(error);
  }
});

// ─── Routes ────────────────────────────────────────────────────────────
app.use("/api/auth", authRoutes);
app.use("/api/users", userRoutes);
app.use("/api/events", eventRoutes);
app.use("/api/guest", guestRoutes);
app.use("/api/uploads", uploadRoutes);

// ─── 404 Handler ───────────────────────────────────────────────────────
app.use((_req, res) => {
  sendResponse(res, 404, "Route not found");
});

// ─── Error Handler (must be last) ──────────────────────────────────────
app.use(errorHandler);

export default app;
