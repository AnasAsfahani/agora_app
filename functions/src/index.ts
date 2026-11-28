
import {initializeApp} from "firebase-admin/app";
import {
  FieldValue,
  getFirestore,
} from "firebase-admin/firestore";
import {getMessaging} from "firebase-admin/messaging";
import {onDocumentCreated} from "firebase-functions/v2/firestore";

initializeApp();

const db = getFirestore();

export const sendIncomingCallNotification = onDocumentCreated(
  "calls/{callId}",
  async (event) => {
    const snapshot = event.data;

    if (!snapshot) return;

    const call = snapshot.data();
    const callId = event.params.callId;

    // Only notify for incoming ringing calls.
    if (call.status !== "ringing") return;

    const callerId = call.callerId;
    const receiverId = call.receiverId;
    const callType = call.callType;

    if (
      typeof callerId !== "string" ||
      typeof receiverId !== "string" ||
      !["voice", "video"].includes(callType)
    ) {
      console.error("Invalid call document:", callId);
      return;
    }

    // Get receiver FCM tokens.
    const receiverRef = db
      .collection("public_users")
      .doc(receiverId);

    const receiverSnapshot = await receiverRef.get();

    if (!receiverSnapshot.exists) {
      console.log("Receiver does not exist:", receiverId);
      return;
    }

    const receiverData = receiverSnapshot.data();
    const tokens = receiverData?.fcmTokens;

    if (!Array.isArray(tokens) || tokens.length === 0) {
      console.log("No FCM tokens for receiver:", receiverId);
      return;
    }

    const validTokens = tokens.filter(
      (token): token is string =>
        typeof token === "string" && token.length > 0
    );

    if (validTokens.length === 0) return;

    // Get caller information.
    const callerSnapshot = await db
      .collection("public_users")
      .doc(callerId)
      .get();

    const callerData = callerSnapshot.data();

    const callerName = callerData?.name ?? "Unknown caller";
    const callerPhotoUrl = callerData?.photoUrl ?? "";

    // Send data-only FCM messages.
    const response = await getMessaging().sendEachForMulticast({
      tokens: validTokens,
      data: {
        type: "incoming_call",
        callId,
        callerId,
        callerName,
        callerPhotoUrl,
        receiverId,
        callType,
      },
      android: {
        priority: "high",
        ttl: 30 * 1000,
      },
    });

    console.log(
      `Incoming call ${callId}: ` +
      `${response.successCount} successful, ` +
      `${response.failureCount} failed`
    );

    // Remove expired or invalid FCM tokens.
    const invalidTokens: string[] = [];

    response.responses.forEach((result, index) => {
      const errorCode = result.error?.code;

      const isInvalidToken =
        errorCode ===
          "messaging/registration-token-not-registered" ||
        errorCode ===
          "messaging/invalid-registration-token";

      if (!result.success && isInvalidToken) {
        invalidTokens.push(validTokens[index]);
      }
    });

    if (invalidTokens.length > 0) {
      await receiverRef.update({
        fcmTokens: FieldValue.arrayRemove(...invalidTokens),
      });
    }
  }
);
