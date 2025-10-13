const functions = require("firebase-functions");
const nodemailer = require("nodemailer");

// Konfigurasi email kamu
const transporter = nodemailer.createTransport({
  service: "gmail",
  auth: {
    user: "argandhi23@gmail.com", // ganti dengan email kamu
    pass: "dogssyrdycsxhvik", // ganti dengan app password 16 karakter tadi
  },
});

// Fungsi kirim email
exports.sendEmail = functions.https.onRequest(async (req, res) => {
  const mailOptions = {
    from: "DKOP Coffee <emailkamu@gmail.com>",
    to: req.body.to, // penerima dari request
    subject: req.body.subject,
    text: req.body.message,
  };

  try {
    await transporter.sendMail(mailOptions);
    res.status(200).send("Email sent successfully!");
  } catch (error) {
    console.error("Error sending email:", error);
    res.status(500).send("Error sending email");
  }
});
