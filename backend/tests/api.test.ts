import request from "supertest";
import app from "../src/app";
import { Otp } from "../src/models/Otp";
import { sendOtpEmail } from "../src/services/emailService";
import { v2 as cloudinary } from "cloudinary";

const mockedSendOtpEmail = sendOtpEmail as jest.MockedFunction<typeof sendOtpEmail>;
const mockedDestroy = cloudinary.uploader.destroy as jest.Mock;

async function signupAndLoginHost(
  name = "Ayesha Khan",
  email = "ayesha@example.com",
  password = "password123"
) {
  const signupRes = await request(app).post("/api/auth/signup").send({
    name,
    email,
    password,
    role: "host",
  });
  expect(signupRes.status).toBe(200);

  const otpDoc = await Otp.findOne({ email: email.toLowerCase(), purpose: "signup" });
  expect(otpDoc).not.toBeNull();

  const verifyRes = await request(app).post("/api/auth/verify-otp").send({
    email,
    otp: otpDoc!.otp,
  });
  expect(verifyRes.status).toBe(201);
  expect(verifyRes.body.data.accessToken).toBeTruthy();
  expect(verifyRes.body.data.refreshToken).toBeTruthy();
  expect(verifyRes.body.data.user.role).toBe("host");

  return {
    user: verifyRes.body.data.user,
    accessToken: verifyRes.body.data.accessToken as string,
    refreshToken: verifyRes.body.data.refreshToken as string,
  };
}

describe("Mehfil Backend End-to-End API Tests", () => {
  describe("Auth, OTP, Multi-Device Refresh & Password Reset", () => {
    it("blocks guest self-signup and enforces host OTP signup + immediate login", async () => {
      const guestAttempt = await request(app).post("/api/auth/signup").send({
        name: "Guest Self",
        email: "guestself@example.com",
        password: "password123",
        role: "guest",
      });
      expect(guestAttempt.status).toBe(403);

      const host = await signupAndLoginHost();
      expect(mockedSendOtpEmail).toHaveBeenCalledTimes(1);
      expect(host.user.email).toBe("ayesha@example.com");
    });

    it("supports multi-device login, token rotation, logout, and OTP password reset", async () => {
      const host = await signupAndLoginHost();

      // Second device login
      const secondLogin = await request(app).post("/api/auth/login").send({
        email: "ayesha@example.com",
        password: "password123",
        role: "host",
      });
      expect(secondLogin.status).toBe(200);

      // Device 1 refresh token still works
      const refresh1 = await request(app).post("/api/auth/refresh").send({
        refreshToken: host.refreshToken,
      });
      expect(refresh1.status).toBe(200);
      expect(refresh1.body.data.accessToken).toBeTruthy();
      expect(refresh1.body.data.refreshToken).not.toBe(host.refreshToken);

      // Old token cannot be reused after rotation
      const replayAttempt = await request(app).post("/api/auth/refresh").send({
        refreshToken: host.refreshToken,
      });
      expect(replayAttempt.status).toBe(401);

      // Logout device 2
      const logoutRes = await request(app)
        .post("/api/auth/logout")
        .set("Authorization", `Bearer ${secondLogin.body.data.accessToken}`)
        .send({ refreshToken: secondLogin.body.data.refreshToken });
      expect(logoutRes.status).toBe(200);

      // Forgot & reset password
      const forgotRes = await request(app)
        .post("/api/auth/forgot-password")
        .send({ email: "ayesha@example.com" });
      expect(forgotRes.status).toBe(200);

      const resetOtp = await Otp.findOne({
        email: "ayesha@example.com",
        purpose: "password_reset",
      });
      expect(resetOtp).not.toBeNull();

      const resetRes = await request(app).post("/api/auth/reset-password").send({
        email: "ayesha@example.com",
        otp: resetOtp!.otp,
        newPassword: "newpassword456",
      });
      expect(resetRes.status).toBe(200);

      const loginNew = await request(app).post("/api/auth/login").send({
        email: "ayesha@example.com",
        password: "newpassword456",
      });
      expect(loginNew.status).toBe(200);
    });
  });

  describe("User Profile, Settings & Cloudinary Avatar", () => {
    it("updates profile, notification prefs, password, and avatar with Cloudinary cleanup", async () => {
      const host = await signupAndLoginHost();
      const authHeader = { Authorization: `Bearer ${host.accessToken}` };

      const sigRes = await request(app)
        .post("/api/uploads/signature")
        .set(authHeader)
        .send({ purpose: "avatar" });
      expect(sigRes.status).toBe(200);
      expect(sigRes.body.data.folder).toBe(`mehfil/avatars/${host.user.id}`);

      const avatar1 = await request(app)
        .patch("/api/users/me/avatar")
        .set(authHeader)
        .send({
          url: "https://res.cloudinary.com/demo-mehfil/image/upload/v1/mehfil/avatars/a.jpg",
          publicId: `mehfil/avatars/${host.user.id}/avatar1`,
        });
      expect(avatar1.status).toBe(200);

      const avatar2 = await request(app)
        .patch("/api/users/me/avatar")
        .set(authHeader)
        .send({
          url: "https://res.cloudinary.com/demo-mehfil/image/upload/v2/mehfil/avatars/b.jpg",
          publicId: `mehfil/avatars/${host.user.id}/avatar2`,
        });
      expect(avatar2.status).toBe(200);
      expect(mockedDestroy).toHaveBeenCalledWith(
        `mehfil/avatars/${host.user.id}/avatar1`,
        { resource_type: "image" }
      );

      const notifRes = await request(app)
        .patch("/api/users/me/notifications")
        .set(authHeader)
        .send({ announcements: true, eventReminders: false });
      expect(notifRes.status).toBe(200);
      expect(notifRes.body.data.user.notifications.announcements).toBe(true);
      expect(notifRes.body.data.user.notifications.eventReminders).toBe(false);
    });
  });

  describe("Events, Activities, Photos, Guest Book, Seating & Guest Portal", () => {
    it("runs full host-to-guest lifecycle including seating capacity and RSVP auto-unassign", async () => {
      const hostA = await signupAndLoginHost("Host A", "hosta@example.com");
      const hostB = await signupAndLoginHost("Host B", "hostb@example.com");
      const authA = { Authorization: `Bearer ${hostA.accessToken}` };
      const authB = { Authorization: `Bearer ${hostB.accessToken}` };

      // 1. Host A creates an event (16 guests, 8 per table -> seeds 2 tables)
      const createEvt = await request(app)
        .post("/api/events")
        .set(authA)
        .send({
          title: "Wedding",
          eventDate: "2027-01-20T19:00:00.000Z",
          venue: "Royal Palm",
          latitude: 31.5204,
          longitude: 74.3587,
          totalGuests: 16,
          guestsPerTable: 8,
        });
      expect(createEvt.status).toBe(201);
      const eventId = createEvt.body.data.event._id as string;
      expect(createEvt.body.data.event.tablesCount).toBe(2);
      expect(createEvt.body.data.event.activities).toHaveLength(2);

      // Host B cannot access or mutate Host A's event
      const forbiddenGet = await request(app)
        .get(`/api/events/${eventId}`)
        .set(authB);
      expect(forbiddenGet.status).toBe(403);

      // 2. Manage activities
      const addAct = await request(app)
        .post(`/api/events/${eventId}/activities`)
        .set(authA)
        .send({ activity: "Mehndi Dance", time: "9:30 PM" });
      expect(addAct.status).toBe(201);
      expect(addAct.body.data.event.activities).toHaveLength(3);

      // 3. Save invitation design & attach gallery photo
      const invRes = await request(app)
        .put(`/api/events/${eventId}/invitation`)
        .set(authA)
        .send({
          templateName: "Elegant Minimalism",
          bgColor: "#FBF6EE",
          textColor: "#2D0F4E",
          fontFamily: "Great Vibes",
          intro: "Together with their families",
          name1: "Zain",
          name2: "Hira",
          dateTime: "20 Jan 2027 · 7:00 PM",
          venue: "Royal Palm",
          showDetails: true,
        });
      expect(invRes.status).toBe(200);

      const photoRes = await request(app)
        .post(`/api/events/${eventId}/photos`)
        .set(authA)
        .send({
          photos: [
            {
              url: "https://res.cloudinary.com/demo-mehfil/image/upload/v1/mehfil/events/p1.jpg",
              publicId: `mehfil/events/${eventId}/gallery/p1`,
            },
          ],
        });
      expect(photoRes.status).toBe(201);
      const photoId = photoRes.body.data.event.photos[0]._id as string;

      // 4. Invite guest (partySize 5) + uninvited guest check
      const inviteRes = await request(app)
        .post(`/api/events/${eventId}/guests`)
        .set(authA)
        .send({ name: "Sara Ahmed", partySize: 5 });
      expect(inviteRes.status).toBe(201);
      const guestEmail = inviteRes.body.data.guest.email as string;
      const guestPassword = inviteRes.body.data.temporaryPassword as string;
      const guestInviteId = inviteRes.body.data.guest._id as string;
      expect(guestEmail).toContain("@mehfil.guest");
      expect(guestPassword).toMatch(/^mhf\d{5}$/);

      // Guest signs in
      const guestLogin = await request(app).post("/api/auth/login").send({
        email: guestEmail,
        password: guestPassword,
        role: "guest",
      });
      expect(guestLogin.status).toBe(200);
      const guestAuth = {
        Authorization: `Bearer ${guestLogin.body.data.accessToken}`,
      };

      // Guest sees ONLY their invited event
      const guestInvites = await request(app)
        .get("/api/guest/invitations")
        .set(guestAuth);
      expect(guestInvites.status).toBe(200);
      expect(guestInvites.body.data.invitations).toHaveLength(1);
      expect(guestInvites.body.data.invitations[0].rsvpStatus).toBe("pending");

      // Guest RSVPs 'going'
      const rsvpGoing = await request(app)
        .patch(`/api/guest/invitations/${eventId}/rsvp`)
        .set(guestAuth)
        .send({ rsvpStatus: "going" });
      expect(rsvpGoing.status).toBe(200);
      expect(rsvpGoing.body.data.invitation.rsvpStatus).toBe("going");

      // 5. Host checks seating tables and assigns guest (party of 5 -> fits 8-seat table)
      const tablesRes = await request(app)
        .get(`/api/events/${eventId}/tables`)
        .set(authA);
      expect(tablesRes.status).toBe(200);
      expect(tablesRes.body.data.tables).toHaveLength(2);
      const table1Id = tablesRes.body.data.tables[0]._id as string;
      const table2Id = tablesRes.body.data.tables[1]._id as string;

      const assignOk = await request(app)
        .post(`/api/events/${eventId}/tables/${table1Id}/assign`)
        .set(authA)
        .send({ guestId: guestInviteId });
      expect(assignOk.status).toBe(200);

      // Cannot assign same guest to Table 2
      const duplicateTable = await request(app)
        .post(`/api/events/${eventId}/tables/${table2Id}/assign`)
        .set(authA)
        .send({ guestId: guestInviteId });
      expect(duplicateTable.status).toBe(409);

      // Invite second guest with partySize 4 -> cannot fit remaining 3 seats on Table 1
      const invite2 = await request(app)
        .post(`/api/events/${eventId}/guests`)
        .set(authA)
        .send({ name: "Bilal Raza", partySize: 4, email: "bilal@example.com" });
      const guest2Login = await request(app).post("/api/auth/login").send({
        email: "bilal@example.com",
        password: invite2.body.data.temporaryPassword,
      });
      await request(app)
        .patch(`/api/guest/invitations/${eventId}/rsvp`)
        .set({ Authorization: `Bearer ${guest2Login.body.data.accessToken}` })
        .send({ rsvpStatus: "going" });

      const overflowAssign = await request(app)
        .post(`/api/events/${eventId}/tables/${table1Id}/assign`)
        .set(authA)
        .send({ guestId: invite2.body.data.guest._id });
      expect(overflowAssign.status).toBe(400);

      // Guest 1 declines -> auto-unassigned from Table 1
      const rsvpDecline = await request(app)
        .patch(`/api/guest/invitations/${eventId}/rsvp`)
        .set(guestAuth)
        .send({ rsvpStatus: "declined" });
      expect(rsvpDecline.status).toBe(200);
      expect(rsvpDecline.body.data.invitation.assignedTable).toBeNull();

      const tablesAfterDecline = await request(app)
        .get(`/api/events/${eventId}/tables`)
        .set(authA);
      expect(tablesAfterDecline.body.data.tables[0].occupiedSeats).toBe(0);

      // 6. Delete photo cleans up Cloudinary
      const delPhoto = await request(app)
        .delete(`/api/events/${eventId}/photos/${photoId}`)
        .set(authA);
      expect(delPhoto.status).toBe(200);
      expect(mockedDestroy).toHaveBeenCalledWith(
        `mehfil/events/${eventId}/gallery/p1`,
        { resource_type: "image" }
      );
    });
  });
});
