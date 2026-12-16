import mongoose from "mongoose";
import { MongoMemoryServer } from "mongodb-memory-server";

// Configure deterministic test environment before importing app/env
process.env.NODE_ENV = "test";
process.env.ACCESS_TOKEN_SECRET = "test-access-secret-12345";
process.env.REFRESH_TOKEN_SECRET = "test-refresh-secret-67890";
process.env.ACCESS_TOKEN_EXPIRY = "15m";
process.env.REFRESH_TOKEN_EXPIRY = "7d";
process.env.SMTP_USER = "test@mehfil.app";
process.env.SMTP_PASS = "test-app-pass";
process.env.CLOUDINARY_CLOUD_NAME = "demo-mehfil";
process.env.CLOUDINARY_API_KEY = "123456789";
process.env.CLOUDINARY_API_SECRET = "test-cloudinary-secret";

jest.mock("../src/services/emailService", () => ({
  sendOtpEmail: jest.fn().mockResolvedValue(undefined),
}));

jest.mock("cloudinary", () => ({
  v2: {
    config: jest.fn(),
    utils: {
      api_sign_request: jest.fn(() => "mocked_cloudinary_signature"),
    },
    uploader: {
      destroy: jest.fn().mockResolvedValue({ result: "ok" }),
    },
  },
}));

let mongoServer: MongoMemoryServer;

beforeAll(async () => {
  mongoServer = await MongoMemoryServer.create();
  process.env.MONGO_URI = mongoServer.getUri();
  await mongoose.connect(process.env.MONGO_URI);
});

afterEach(async () => {
  const collections = mongoose.connection.collections;
  for (const key of Object.keys(collections)) {
    await collections[key].deleteMany({});
  }
});

afterAll(async () => {
  await mongoose.disconnect();
  if (mongoServer) {
    await mongoServer.stop();
  }
});
