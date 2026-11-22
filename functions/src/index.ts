
import { setGlobalOptions } from "firebase-functions";
import { onCall, HttpsError } from "firebase-functions/v2/https";

import { initializeApp, getApps } from "firebase-admin/app";
import { getFirestore, FieldValue } from "firebase-admin/firestore";

import { randomInt } from "node:crypto";

// ====================== FIREBASE SETUP ======================

if (getApps().length === 0) {
  initializeApp();
}

const db = getFirestore();

setGlobalOptions({
  maxInstances: 10,
});

// ====================== TYPES ======================

type ReservationResult =
  | {
      status: "created" | "existing";
      agoraUid: number;
    }
  | {
      status: "collision";
    };

// ====================== AGORA UID ======================

export const getOrCreateAgoraUid = onCall(
  async (request) => {
    // 1. Verify Firebase Authentication

    if (!request.auth) {
      throw new HttpsError(
        "unauthenticated",
        "You must be authenticated to request an Agora UID."
      );
    }

    // Never trust a Firebase UID sent by the client.
    const firebaseUid = request.auth.uid;

    const mappingRef = db
      .collection("agora_uid_mappings")
      .doc(firebaseUid);

    // 2. Try to reserve a unique numeric UID.

    for (let attempt = 0; attempt < 10; attempt++) {
      const candidateUid = randomInt(1, 2_147_483_647);

      const registryRef = db
        .collection("agora_uid_registry")
        .doc(candidateUid.toString());

      const result = await db.runTransaction<ReservationResult>(
        async (transaction) => {
          // Check whether this user already has an Agora UID.

          const mappingSnapshot = await transaction.get(mappingRef);

          if (mappingSnapshot.exists) {
            const existingUid = mappingSnapshot.data()?.agoraUid;

            if (
              typeof existingUid !== "number" ||
              !Number.isSafeInteger(existingUid) ||
              existingUid <= 0
            ) {
              throw new HttpsError(
                "internal",
                "Invalid Agora UID mapping."
              );
            }

            return {
              status: "existing",
              agoraUid: existingUid,
            };
          }

          // Check whether the candidate UID is already reserved.

          const registrySnapshot = await transaction.get(registryRef);

          if (registrySnapshot.exists) {
            return {
              status: "collision",
            };
          }

          // Reserve the UID and create the user mapping atomically.

          transaction.create(mappingRef, {
            firebaseUid,
            agoraUid: candidateUid,
            createdAt: FieldValue.serverTimestamp(),
          });

          transaction.create(registryRef, {
            firebaseUid,
            createdAt: FieldValue.serverTimestamp(),
          });

          return {
            status: "created",
            agoraUid: candidateUid,
          };
        }
      );

      if (result.status === "collision") {
        continue;
      }

      return {
        success: true,
        agoraUid: result.agoraUid,
      };
    }

    throw new HttpsError(
      "resource-exhausted",
      "Could not generate a unique Agora UID. Please try again."
    );
  }
);
