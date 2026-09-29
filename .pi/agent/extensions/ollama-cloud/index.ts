/**
 * Ollama Cloud provider for pi — local extension, decoupled from
 * pi-ollama-cloud. Registers the "ollama-cloud" model provider (baked-in
 * fallback catalog + live refresh via pi's `refreshModels` callback) and the
 * /ollama-cloud-usage command.
 *
 * Deliberately NOT here (moved out during the decoupling):
 *   - ollama_web_search — replaced by the brave-search extension
 *   - ollama_web_fetch  — lives in ../ollama-web-fetch (pi-ui tool cards)
 *   - usage status bar  — dropped; only the on-demand command is kept
 *
 * Setup: auth.json in the agent dir needs
 *   { "ollama-cloud": { "type": "api_key", "key": "..." } }
 */
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import {
  createAssistantMessageEventStream,
  openAICompletionsApi,
  type AssistantMessageEventStream,
  type Model,
  type SimpleStreamOptions,
  type TranscriptContext,
} from "@earendil-works/pi-ai/compat";
import { GENERATED_MODELS } from "./models.generated";
import { OLLAMA_BASE, refreshOllamaCatalog } from "./models";
import { fetchUsage, formatUsage } from "./usage";
import { getCloudApiKey } from "./utils";

/**
 * Ollama's edge intermittently serves its web 404 page (HTML) for
 * /v1/chat/completions; the same request succeeds seconds later. oh-my-pi's
 * ollama provider survives this by retrying any status < 500 (2s/5s/10s).
 * pi-ai's openai-completions retry only covers 408/409/429/5xx and pi's
 * agent-level retryable-error pattern has no "404", so the flaky 404 surfaces
 * as a failed turn. Wrap the built-in OpenAI Completions stream and retry
 * those transient 404s while nothing has streamed yet.
 */
const OLLAMA_404_RETRY_DELAYS_MS = [2_000, 5_000];

function isTransientOllama404(errorMessage: string): boolean {
  return /^404\b/.test(errorMessage) && /<!doctype html|<html[\s>]/i.test(errorMessage);
}

export function streamOllamaCloud(
  model: Model<"openai-completions">,
  context: TranscriptContext,
  options?: SimpleStreamOptions,
): AssistantMessageEventStream {
  const stream = createAssistantMessageEventStream();

  void (async () => {
    for (let attempt = 0; ; attempt++) {
      // The 404 arrives as the only event (pi-ai pushes `start` only after the
      // response is OK), so "no other event" means nothing streamed yet.
      let terminalErrorEvent:
        | { type: "error"; reason: string; error: { errorMessage?: string } }
        | undefined;
      let sawOtherEvent = false;

      const inner = openAICompletionsApi().streamSimple(model, context, options);
      for await (const event of inner) {
        if (event.type === "error") {
          terminalErrorEvent = event;
        } else {
          sawOtherEvent = true;
          stream.push(event);
        }
      }

      const shouldRetry =
        terminalErrorEvent !== undefined &&
        !sawOtherEvent &&
        attempt < OLLAMA_404_RETRY_DELAYS_MS.length &&
        isTransientOllama404(terminalErrorEvent.error?.errorMessage ?? "");

      if (!shouldRetry) {
        if (terminalErrorEvent) stream.push(terminalErrorEvent);
        stream.end();
        return;
      }

      await new Promise((resolve) => setTimeout(resolve, OLLAMA_404_RETRY_DELAYS_MS[attempt]));
      if (options?.signal?.aborted) {
        stream.push(terminalErrorEvent);
        stream.end();
        return;
      }
    }
  })();

  return stream;
}

export default function (pi: ExtensionAPI) {
  pi.registerProvider("ollama-cloud", {
    name: "Ollama Cloud",
    baseUrl: `${OLLAMA_BASE}/v1`,
    apiKey: "$OLLAMA_API_KEY",
    api: "openai-completions",
    models: GENERATED_MODELS,
    refreshModels: refreshOllamaCatalog,
    streamSimple: streamOllamaCloud,
  });

  // --- Usage Command ---

  pi.registerCommand("ollama-cloud-usage", {
    description: "Show Ollama Cloud usage limits.",
    handler: async (_args, ctx) => {
      const apiKey = await getCloudApiKey(ctx);
      if (!apiKey) {
        ctx.ui.notify(
          "No Ollama Cloud API key configured. Set OLLAMA_API_KEY or add to auth.json.",
          "error",
        );
        return;
      }
      try {
        const data = await fetchUsage(apiKey);
        ctx.ui.notify(formatUsage(data), "info");
      } catch (err) {
        ctx.ui.notify(
          err instanceof Error ? err.message : String(err),
          "error",
        );
      }
    },
  });
}
