import nodemailer from "nodemailer";
import { env } from "../config/env";
import { OtpPurpose } from "../models/Otp";

const getTransporter = () =>
  nodemailer.createTransport({
    host: env.SMTP_HOST,
    port: env.SMTP_PORT,
    secure: env.SMTP_PORT === 465,
    auth: {
      user: env.SMTP_USER,
      pass: env.SMTP_PASS,
    },
  });

export const sendOtpEmail = async (
  to: string,
  otp: string,
  purpose: OtpPurpose = "signup"
): Promise<void> => {
  const isReset = purpose === "password_reset";
  const subject = isReset
    ? "Reset Your Password — Mehfil"
    : "Your Verification Code — Mehfil";
  const heading = isReset ? "Reset Your Password" : "Verify Your Email";
  const copy = isReset
    ? "Use the following 6-digit code to reset your Mehfil password. It expires in <strong>10 minutes</strong>."
    : "Use the following 6-digit code to complete your Mehfil host sign-up. It expires in <strong>10 minutes</strong>.";

  const mailOptions = {
    from: `"Mehfil" <${env.SMTP_USER}>`,
    to,
    subject,
    html: `
      <div style="font-family: Arial, sans-serif; max-width: 480px; margin: 0 auto; padding: 32px;">
        <h2 style="color: #561A83;">${heading}</h2>
        <p style="color: #555; font-size: 16px;">${copy}</p>
        <div style="background: #f4eef9; padding: 20px; text-align: center; border-radius: 12px; margin: 24px 0;">
          <span style="font-size: 32px; font-weight: bold; letter-spacing: 8px; color: #2D0F4E;">${otp}</span>
        </div>
        <p style="color: #999; font-size: 13px;">If you didn't request this, you can safely ignore this email.</p>
      </div>
    `,
  };

  await getTransporter().sendMail(mailOptions);
};
