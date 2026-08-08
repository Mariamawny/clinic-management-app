import * as functions from "firebase-functions";
import * as admin from "firebase-admin";
import axios from "axios";

admin.initializeApp();
const db = admin.firestore();

// Note: Ensure WhatsApp Business API variables are set in Firebase environment config.
const WHATSAPP_API_URL = process.env.WHATSAPP_API_URL || "https://graph.facebook.com/v17.0/";
const WHATSAPP_ACCESS_TOKEN = process.env.WHATSAPP_ACCESS_TOKEN || "YOUR_ACCESS_TOKEN";
const PHONE_NUMBER_ID = process.env.PHONE_NUMBER_ID || "YOUR_PHONE_NUMBER_ID";

/**
 * Scheduled function to run every hour.
 * It checks for appointments that are 24 hours from now and haven't received a reminder.
 */
export const scheduleAppointmentReminders = functions.pubsub.schedule("0 * * * *").onRun(async (context) => {
    const now = admin.firestore.Timestamp.now();
    const tomorrow = new admin.firestore.Timestamp(now.seconds + 24 * 60 * 60, now.nanoseconds);
    const timeWindowStart = new admin.firestore.Timestamp(tomorrow.seconds - 30 * 60, 0); // -30 mins
    const timeWindowEnd = new admin.firestore.Timestamp(tomorrow.seconds + 30 * 60, 0); // +30 mins

    try {
        const appointmentsSnap = await db.collection("appointments")
            .where("appointmentDate", ">=", timeWindowStart)
            .where("appointmentDate", "<=", timeWindowEnd)
            .where("reminderSent", "==", false)
            .where("status", "==", "scheduled")
            .get();

        if (appointmentsSnap.empty) {
            console.log("No appointments need reminders at this time.");
            return null;
        }

        const promises: Promise<any>[] = [];

        appointmentsSnap.forEach((doc) => {
            const data = doc.data();
            promises.push(sendWhatsAppReminder(doc.id, data));
        });

        await Promise.all(promises);
        console.log(`Processed ${promises.length} reminders.`);
    } catch (error) {
        console.error("Error fetching appointments:", error);
    }

    return null;
});

async function sendWhatsAppReminder(appointmentId: string, data: any) {
    const patientName = data.patientName || "Patient";
    const doctorName = data.doctorName || "Doctor";
    const clinicName = data.clinicName || "ClinicOS AI";
    const appointmentDate = data.appointmentDate.toDate().toLocaleString();
    const phoneNumber = data.patientPhone; // Must include country code without '+'

    if (!phoneNumber) {
        console.error(`Skipping reminder for appointment ${appointmentId}: No phone number provided.`);
        return;
    }

    const messageTemplate = {
        messaging_product: "whatsapp",
        to: phoneNumber,
        type: "template",
        template: {
            name: "appointment_reminder",
            language: { code: "en_US" },
            components: [
                {
                    type: "body",
                    parameters: [
                        { type: "text", text: patientName },
                        { type: "text", text: clinicName },
                        { type: "text", text: doctorName },
                        { type: "text", text: appointmentDate }
                    ]
                }
            ]
        }
    };

    try {
        const response = await axios.post(`${WHATSAPP_API_URL}${PHONE_NUMBER_ID}/messages`, messageTemplate, {
            headers: {
                "Authorization": `Bearer ${WHATSAPP_ACCESS_TOKEN}`,
                "Content-Type": "application/json"
            }
        });

        if (response.status === 200) {
            // Update the document to indicate the reminder was sent
            await db.collection("appointments").doc(appointmentId).update({
                reminderSent: true,
                reminderStatus: "sent",
                reminderTimestamp: admin.firestore.FieldValue.serverTimestamp()
            });
            console.log(`Reminder sent successfully for appointment ${appointmentId}`);
        }
    } catch (error: any) {
        console.error(`Failed to send reminder for appointment ${appointmentId}:`, error.response?.data || error.message);
        
        // Log failure for retry mechanisms
        await db.collection("appointments").doc(appointmentId).update({
            reminderStatus: "failed",
            reminderError: error.message
        });
    }
}
