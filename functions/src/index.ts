/**
 * Import function triggers from their respective submodules:
 *
 * import {onCall} from "firebase-functions/v2/https";
 * import {onDocumentWritten} from "firebase-functions/v2/firestore";
 *
 * See a full list of supported triggers at https://firebase.google.com/docs/functions
 */
import * as logger from "firebase-functions/logger";

import {onCall, HttpsError} from "firebase-functions/v2/https";
import {defineSecret} from "firebase-functions/params";


const GROQ_API_KEY = defineSecret("GROQ_API_KEY");
const ANTHROPIC_API_KEY = defineSecret("ANTHROPIC_API_KEY");

/**
 * Transcribes audio via Groq Whisper.
 * Input: { audioBase64: string, language?: string, prompt?: string }
 * Returns: { transcript: string }
 */
export const transcribeAudio = onCall(
  {
    secrets: [GROQ_API_KEY],
    timeoutSeconds: 120,
    memory: "512MiB",
  },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign in required.");
    }

    const {audioBase64, language, prompt} = request.data as {
      audioBase64: string;
      language?: string;
      prompt?: string;
    };

    if (!audioBase64 || typeof audioBase64 !== "string") {
      throw new HttpsError("invalid-argument", "audioBase64 required.");
    }

    const audioBuffer = Buffer.from(audioBase64, "base64");

    const form = new FormData();
    form.append(
      "file",
      new Blob([audioBuffer], {type: "audio/m4a"}),
      "audio.m4a"
    );
    form.append("model", "whisper-large-v3");
    form.append("response_format", "text");
    form.append("temperature", "0");
    if (language) form.append("language", language);
    if (prompt) form.append("prompt", prompt);

    const res = await fetch(
      "https://api.groq.com/openai/v1/audio/transcriptions",
      {
        method: "POST",
        headers: {Authorization: `Bearer ${GROQ_API_KEY.value()}`},
        body: form,
      }
    );

    if (!res.ok) {
      const errText = await res.text();
      logger.error("Groq error", {status: res.status, body: errText});
      throw new HttpsError("internal", "Transcription failed.");
    }

    const transcript = (await res.text()).trim();
    return {transcript};
  }
);

/**
 * Polishes a transcript via Claude.
 * Input: { transcript: string, systemPrompt: string, model: string }
 * Returns: { text: string }  // raw text from Claude (Flutter side parses JSON)
 */
export const polishEntry = onCall(
  {
    secrets: [ANTHROPIC_API_KEY],
    timeoutSeconds: 120,
    memory: "256MiB",
  },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign in required.");
    }

    const {transcript, systemPrompt, model} = request.data as {
      transcript: string;
      systemPrompt: string;
      model: string;
    };

    if (!transcript || !systemPrompt || !model) {
      throw new HttpsError("invalid-argument", "Missing required fields.");
    }

    const res = await fetch("https://api.anthropic.com/v1/messages", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "x-api-key": ANTHROPIC_API_KEY.value(),
        "anthropic-version": "2023-06-01",
      },
      body: JSON.stringify({
        model,
        max_tokens: 2000,
        system: systemPrompt,
        messages: [{role: "user", content: `Raw transcript:\n\n${transcript}`}],
      }),
    });

    if (!res.ok) {
      const errText = await res.text();
      logger.error("Claude error", {status: res.status, body: errText});
      throw new HttpsError("internal", "Polish failed.");
    }

    const data = (await res.json()) as { content: { text: string }[] };
    const text = data.content[0]?.text ?? "";
    return {text};
  }
);

/**
 * Generates a cross-entry "Echo noticed" observation.
 * Input: { entriesText: string, systemPrompt: string, model: string }
 * Returns: { text: string }
 */
export const noticePattern = onCall(
  {
    secrets: [ANTHROPIC_API_KEY],
    timeoutSeconds: 60,
    memory: "256MiB",
  },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign in required.");
    }

    const {entriesText, systemPrompt, model} = request.data as {
      entriesText: string;
      systemPrompt: string;
      model: string;
    };

    if (!entriesText || !systemPrompt || !model) {
      throw new HttpsError("invalid-argument", "Missing required fields.");
    }

    const res = await fetch("https://api.anthropic.com/v1/messages", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "x-api-key": ANTHROPIC_API_KEY.value(),
        "anthropic-version": "2023-06-01",
      },
      body: JSON.stringify({
        model,
        max_tokens: 500,
        system: systemPrompt,
        messages: [
          {
            role: "user",
            content: `Recent entries (most recent last):\n\n${entriesText}\n\nWhat do you notice?`,
          },
        ],
      }),
    });

    if (!res.ok) {
      const errText = await res.text();
      logger.error("Claude noticed error", {status: res.status, body: errText});
      throw new HttpsError("internal", "Notice generation failed.");
    }

    const data = (await res.json()) as { content: { text: string }[] };
    const text = data.content[0]?.text ?? "";
    return {text};
  }
);
